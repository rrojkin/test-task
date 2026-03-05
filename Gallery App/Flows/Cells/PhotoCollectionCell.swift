//
//  PhotoCollectionViewCell.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/19/26.
//

import UIKit
import Kingfisher

final class PhotoCollectionCell: UICollectionViewCell {
    private enum Constants {
        static let likeShadowRadius: CGFloat = 5.0
        static let likeShadowOpacity: Float = 0.2
        
        static let likeImagePadding: CGFloat = 8.0
        static let likeImageSize: CGFloat = 32.0
        
        static let loadIndicatorSize: CGFloat = 32.0
    }
    
    private enum Icons {
        static let heart = "heart"
        static let heartFill = "heart.fill"
    }
    
    private var viewModel: PhotoCollectionViewModel?
    
    private let photoImageView: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()
    
    private lazy var likeImageView: UIImageView = {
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
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupConstraint()
    }
    
    private func setupView() {
        self.addSubview(photoImageView)
        self.addSubview(likeImageView)
        self.addSubview(loadIndicator)
    }
    
    private func setupConstraint() {
        NSLayoutConstraint.activate([
            likeImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -Constants.likeImagePadding),
            likeImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor,constant: -Constants.likeImagePadding),
            likeImageView.heightAnchor.constraint(equalToConstant: Constants.likeImageSize),
            likeImageView.widthAnchor.constraint(equalToConstant: Constants.likeImageSize)
        ])
        
        NSLayoutConstraint.activate([
            photoImageView.topAnchor.constraint(equalTo: self.topAnchor),
            photoImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor),
            photoImageView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            photoImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor)
        ])
        
        NSLayoutConstraint.activate([
            loadIndicator.centerXAnchor.constraint(equalTo: self.centerXAnchor),
            loadIndicator.centerYAnchor.constraint(equalTo: self.centerYAnchor),
            loadIndicator.widthAnchor.constraint(equalToConstant: Constants.loadIndicatorSize),
            loadIndicator.heightAnchor.constraint(equalToConstant: Constants.loadIndicatorSize)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        loadIndicator.stopAnimating()
        likeImageView.isHidden = true
        photoImageView.kf.cancelDownloadTask()
        photoImageView.image = nil
    }
    
    func configure(with viewModel: PhotoCollectionViewModel) {
        self.viewModel = viewModel
        guard let vm = self.viewModel else { return }
        self.likeImageView.image = vm.isLiked ? UIImage(systemName: Icons.heartFill) : UIImage(systemName: Icons.heart)
        loadImage(with: vm.url)
    }
    
    private func loadImage(with stringURL: String) {
        loadIndicator.startAnimating()
        
        guard let url = URL(string: stringURL) else {
            photoImageView.image = nil
            return
        }
        
        photoImageView.kf.setImage(with: url) { result in
            switch result {
            case .success(let value):
                print("Loaded:", value.source.url?.absoluteString ?? "")
                self.likeImageView.isHidden = false
                self.loadIndicator.stopAnimating()
            case .failure(let error):
                print("Failed:", error)
            }
        }
    }
    
    @objc private func heartTapped(_ recognizer: UITapGestureRecognizer) {
        guard let vm = self.viewModel else { return }
        vm.toggleLike()
        likeImageView.image = vm.isLiked ? UIImage(systemName: Icons.heartFill) : UIImage(systemName: Icons.heart)
    }
}
