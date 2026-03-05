//
//  DescriptionView.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/24/26.
//

import Foundation
import UIKit
import Kingfisher

final class DescriptionView: UIViewController {
    private enum Constants {
        static let fontSize: CGFloat = 16.0
        static let descriptionPadding: CGFloat = 16.0
        static let likeButtonSize: CGFloat = 48.0
        static let indicatorSize: CGFloat = 32.0
        static let shadowRadius: CGFloat = 35.0
        static let shadowOpacity: Float = 1.0
        static let likeShadowRadius: CGFloat = 5.0
        static let likeShadowOpacity: Float = 0.2
        static let overlayAlpha: CGFloat = 0.65
    }
    
    private enum Icons {
        static let heart = "heart"
        static let heartFill = "heart.fill"
    }
    
    let viewModel: DescriptionViewModelProtocol
    
    init(viewModel: DescriptionViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private var imageHeightConstraint: NSLayoutConstraint?
    
    let imageView: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        image.contentMode = .scaleAspectFit
        image.backgroundColor = .clear
        image.layer.shadowColor = UIColor.black.cgColor
        image.layer.shadowOpacity = Constants.shadowOpacity
        image.layer.shadowRadius = Constants.shadowRadius
        return image
    }()
    
    let descrLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = UIFont.systemFont(ofSize: Constants.fontSize)
        label.numberOfLines = 0
        label.textColor = .white
        label.textAlignment = .center
        label.isHidden = true
        return label
    }()
    
    lazy var likeImageView: UIImageView = {
        let image = UIImageView()
        image.contentMode = .scaleAspectFit
        image.translatesAutoresizingMaskIntoConstraints = false
        image.image = UIImage(systemName: Icons.heart)
        image.tintColor = .white
        image.isHidden = true
        image.layer.shadowColor = UIColor.black.cgColor
        image.layer.shadowRadius = Constants.likeShadowRadius
        image.layer.shadowOffset = .zero
        image.layer.shadowOpacity = Constants.likeShadowOpacity
        
        image.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(heartTapped(_:)))
        image.addGestureRecognizer(tap)
        
        return image
    }()
    
    private var loadIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.translatesAutoresizingMaskIntoConstraints = false
        indicator.hidesWhenStopped = true
        indicator.color = .white
        return indicator
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = UIColor.black.withAlphaComponent(Constants.overlayAlpha)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        self.view.addGestureRecognizer(tap)
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(swipeLeft))
        swipeLeft.direction = .left
        self.view.addGestureRecognizer(swipeLeft)
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(swipeRight))
        swipeRight.direction = .right
        self.view.addGestureRecognizer(swipeRight)
        
        setupView()
        setupConstraints()
    }
    
    @objc func backgroundTapped() {
        dismiss(animated: false)
    }
    
    private func setupView() {
        self.view.addSubview(imageView)
        self.view.addSubview(descrLabel)
        self.view.addSubview(likeImageView)
        self.view.addSubview(loadIndicator)
        
        self.likeImageView.image = self.viewModel.isLiked ? UIImage(systemName: Icons.heartFill) : UIImage(systemName: Icons.heart)
        self.descrLabel.text = self.viewModel.currentPhoto.description ?? ""
        loadImage(with: self.viewModel.currentPhoto.urls.regular)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            imageView.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
        ])
        
        imageHeightConstraint = imageView.heightAnchor.constraint(
            equalTo: imageView.widthAnchor,
            multiplier: viewModel.ratio
        )
        imageHeightConstraint?.isActive = true

        NSLayoutConstraint.activate([
            descrLabel.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: Constants.descriptionPadding),
            descrLabel.trailingAnchor.constraint(equalTo: self.view.trailingAnchor, constant: -Constants.descriptionPadding),
            descrLabel.topAnchor.constraint(equalTo: self.imageView.bottomAnchor, constant: Constants.descriptionPadding),
            descrLabel.bottomAnchor.constraint(lessThanOrEqualTo: self.view.bottomAnchor, constant: -Constants.descriptionPadding)
        ])
        
        NSLayoutConstraint.activate([
            likeImageView.bottomAnchor.constraint(equalTo: self.imageView.bottomAnchor, constant: -Constants.descriptionPadding),
            likeImageView.trailingAnchor.constraint(equalTo: self.imageView.trailingAnchor,constant: -Constants.descriptionPadding),
            likeImageView.heightAnchor.constraint(equalToConstant: Constants.likeButtonSize),
            likeImageView.widthAnchor.constraint(equalToConstant: Constants.likeButtonSize)
        ])
        
        NSLayoutConstraint.activate([
            loadIndicator.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            loadIndicator.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            loadIndicator.widthAnchor.constraint(equalToConstant: Constants.indicatorSize),
            loadIndicator.heightAnchor.constraint(equalToConstant: Constants.indicatorSize)
        ])
    }
    
    private func loadImage(with stringURL: String) {
        self.loadIndicator.startAnimating()
        
        guard let url = URL(string: stringURL) else {
            imageView.image = nil
            return
        }
        
        imageView.kf.setImage(with: url) { result in
            switch result {
            case .success(let value):
                self.descrLabel.isHidden = false
                self.likeImageView.isHidden = false
                print("Loaded:", value.source.url?.absoluteString ?? "")
                self.loadIndicator.stopAnimating()
            case .failure(let error):
                self.showImageErrorUI(message: self.prettyKingfisherError(error))
            }
        }
    }
    
    @objc private func heartTapped(_ recognizer: UITapGestureRecognizer) {
        self.viewModel.toggleLike()
        likeImageView.image = self.viewModel.isLiked ? UIImage(systemName: Icons.heartFill) : UIImage(systemName: Icons.heart)
    }
    
    @objc private func swipeLeft() {
        if self.viewModel.goNext() { updateUI() }
    }
    
    @objc private func swipeRight() {
        if self.viewModel.goPrev() { updateUI() }
    }
    
    private func updateUI() {
        self.descrLabel.isHidden = true
        self.likeImageView.isHidden = true
        
        self.descrLabel.text = self.viewModel.currentPhoto.description ?? ""
        self.likeImageView.image = self.viewModel.isLiked ? UIImage(systemName: Icons.heartFill) : UIImage(systemName: Icons.heart)
        
        imageHeightConstraint?.isActive = false
        imageHeightConstraint = imageView.heightAnchor.constraint(equalTo: imageView.widthAnchor, multiplier: self.viewModel.ratio)
        imageHeightConstraint?.isActive = true
        
        loadImage(with: self.viewModel.currentPhoto.urls.regular)
        
        self.view.layoutIfNeeded()
    }
    
    private func showImageErrorUI(message: String) {
        let alert = UIAlertController(title: Strings.Alert.imageLoadFailedTitle, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: Strings.Common.ok, style: .default) { [weak self] _ in
            guard let self else { return }
            self.dismiss(animated: false)
        })
        alert.addAction(UIAlertAction(title: Strings.Common.retry, style: .default) { [weak self] _ in
            guard let self else { return }
            self.loadImage(with: self.viewModel.currentPhoto.urls.regular)
        })
        present(alert, animated: true)
    }
    
    private func prettyKingfisherError(_ error: KingfisherError) -> String {
        if case .requestError(let reason) = error {
            switch reason {
            case .taskCancelled:
                return Strings.Error.requestCancelled
            default:
                return Strings.Error.networkIssue
            }
        }
        if case .responseError = error {
            return Strings.Error.invalidResponse
        }
        if case .cacheError = error {
            return Strings.Error.cacheError
        }
        return Strings.Error.imageLoadGeneric
    }
}
