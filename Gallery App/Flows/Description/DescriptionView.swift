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
        static let fontSize: CGFloat = 16
        static let padding: CGFloat = 16
        static let likeSize: CGFloat = 48
        static let indicatorSize: CGFloat = 32
        static let overlayAlpha: CGFloat = 0.65
    }
    
    private enum Icons {
        static let heart = "heart"
        static let heartFill = "heart.fill"
    }
    
    private let viewModel: DescriptionViewModelProtocol
    private var state: DescriptionViewState?
    private var lastLoadedURL: String?
    
    init(viewModel: DescriptionViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError()
    }
    
    private var imageHeightConstraint: NSLayoutConstraint?
    
    private let imageView: UIImageView = {
        let v = UIImageView()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.contentMode = .scaleAspectFit
        return v
    }()
    
    private let descrLabel: UILabel = {
        let v = UILabel()
        v.translatesAutoresizingMaskIntoConstraints = false
        v.font = .systemFont(ofSize: Constants.fontSize)
        v.textColor = .white
        v.numberOfLines = 0
        v.textAlignment = .center
        return v
    }()
    
    private lazy var likeView: UIImageView = {
        let v = UIImageView()
        v.contentMode = .scaleAspectFit
        v.translatesAutoresizingMaskIntoConstraints = false
        v.tintColor = .white
        v.isUserInteractionEnabled = true
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(didTapLike))
        v.addGestureRecognizer(tap)
        
        return v
    }()
    
    private let indicator: UIActivityIndicatorView = {
        let v = UIActivityIndicatorView(style: .large)
        v.translatesAutoresizingMaskIntoConstraints = false
        v.color = .white
        return v
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = UIColor.black.withAlphaComponent(Constants.overlayAlpha)
        
        setupView()
        setupConstraints()
        setupGestures()
        bindViewModel()
        
        viewModel.onAppear()
    }
    
    private func bindViewModel() {
        viewModel.onStateChanged = { [weak self] state in
            self?.render(state)
        }
        
        viewModel.onError = { [weak self] message, retry in
            self?.showError(message: message, retry: retry)
        }
        
        viewModel.onClose = { [weak self] in
            self?.dismiss(animated: false)
        }
    }
    
    private func render(_ state: DescriptionViewState) {
        self.state = state
        
        descrLabel.text = state.descriptionText
        likeView.image = UIImage(systemName: state.isLiked ? Icons.heartFill : Icons.heart)
        
        imageHeightConstraint?.isActive = false
        imageHeightConstraint = imageView.heightAnchor.constraint(
            equalTo: imageView.widthAnchor,
            multiplier: state.ratio
        )
        imageHeightConstraint?.isActive = true
        
        state.isLoading ? indicator.startAnimating() : indicator.stopAnimating()
        
        if lastLoadedURL != state.imageURL {
            lastLoadedURL = state.imageURL
            loadImage(state.imageURL)
        }
    }
    
    private func loadImage(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        
        imageView.kf.setImage(with: url) { [weak self] result in
            guard let self else { return }
            
            guard self.lastLoadedURL == urlString else { return }
            
            switch result {
            case .success:
                self.viewModel.imageDidLoad()
            case .failure(let error):
                self.viewModel.imageFailed(error)
            }
        }
    }
    
    private func setupView() {
        view.addSubview(imageView)
        view.addSubview(descrLabel)
        view.addSubview(likeView)
        view.addSubview(indicator)
    }
    
    private func setupConstraints() {
        
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        NSLayoutConstraint.activate([
            descrLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Constants.padding),
            descrLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Constants.padding),
            descrLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: Constants.padding),
            descrLabel.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -Constants.padding)
        ])
        
        NSLayoutConstraint.activate([
            likeView.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -Constants.padding),
            likeView.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -Constants.padding),
            likeView.widthAnchor.constraint(equalToConstant: Constants.likeSize),
            likeView.heightAnchor.constraint(equalToConstant: Constants.likeSize)
        ])
        
        NSLayoutConstraint.activate([
            indicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            indicator.widthAnchor.constraint(equalToConstant: Constants.indicatorSize),
            indicator.heightAnchor.constraint(equalToConstant: Constants.indicatorSize)
        ])
    }
    
    private func setupGestures() {
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(backgroundTapped))
        view.addGestureRecognizer(tap)
        
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(didSwipeLeft))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
        
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(didSwipeRight))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)
    }
    
    private func showError(message: String, retry: (() -> Void)?) {
        
        let alert = UIAlertController(
            title: Strings.Alert.imageLoadFailedTitle,
            message: message,
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: Strings.Common.ok, style: .default))
        
        if let retry {
            alert.addAction(UIAlertAction(title: Strings.Common.retry, style: .default) { _ in
                self.lastLoadedURL = nil
                retry()
            })
        }
        
        present(alert, animated: true)
    }
    
    @objc private func didTapLike() {
        viewModel.didTapLike()
    }
    
    @objc private func didSwipeLeft() {
        viewModel.didSwipeLeft()
    }
    
    @objc private func didSwipeRight() {
        viewModel.didSwipeRight()
    }
    
    @objc private func backgroundTapped() {
        dismiss(animated: false)
    }
}
