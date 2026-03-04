//
//  PhotoCollectionViewCell.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/19/26.
//

import UIKit
import Kingfisher

class PhotoCollectionCell: UICollectionViewCell {
    
    private var viewModel: PhotoCollectionViewModel?
    
    let photoImageView: UIImageView = {
        let image = UIImageView()
        image.translatesAutoresizingMaskIntoConstraints = false
        return image
    }()
    
    lazy var likeImageView: UIImageView = {
        let image = UIImageView()
        image.contentMode = .scaleAspectFit
        image.translatesAutoresizingMaskIntoConstraints = false
        image.image = UIImage(systemName: "heart")
        image.tintColor = .white
        image.isHidden = true
        image.layer.shadowColor = UIColor.black.cgColor
        image.layer.shadowRadius = 5
        image.layer.shadowOffset = .init(width: 0, height: 0)
        image.layer.shadowOpacity = 0.2
        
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
            likeImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor, constant: -8.0),
            likeImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor,constant: -8.0),
            likeImageView.heightAnchor.constraint(equalToConstant: 32.0),
            likeImageView.widthAnchor.constraint(equalToConstant: 32.0)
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
            loadIndicator.widthAnchor.constraint(equalToConstant: 32.0),
            loadIndicator.heightAnchor.constraint(equalToConstant: 32.0)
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
        self.likeImageView.image = vm.isLiked ? UIImage(systemName: "heart.fill") : UIImage(systemName: "heart")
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
        let heartFilled = UIImage(systemName: "heart.fill")
        let heartEmpty = UIImage(systemName: "heart")
        self.viewModel?.onLikeTapped?()
        likeImageView.image = (likeImageView.image == heartEmpty) ? heartFilled : heartEmpty
    }
}
