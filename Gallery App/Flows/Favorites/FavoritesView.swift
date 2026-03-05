//
//  FavoritesView.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

final class FavoritesView: UIViewController {
    let viewModel: FavoritesViewModel
    
    lazy var photoCollection: UICollectionView = {
        let layout = MasonryLayout()
        layout.delegate = self
        
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(PhotoCollectionCell.self, forCellWithReuseIdentifier: String(describing: PhotoCollectionCell.self))
        return collection
    }()
    
    init(viewModel: FavoritesViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupViewModel()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.viewModel.reloadAll()
    }
    
    private func setupViewModel() {
        viewModel.onError = { [weak self] message, retry in
            guard let self else { return }
            let alert = UIAlertController(title: Strings.Alert.oopsTitle, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: Strings.Common.ok, style: .default))
            
            if let retry {
                alert.addAction(UIAlertAction(title: Strings.Common.retry, style: .default) { _ in retry() })
            }
            
            self.present(alert, animated: true)
        }
        
        viewModel.onReloadCollection = { [weak self] in
            guard let self else { return }
            self.photoCollection.reloadData()
            self.photoCollection.collectionViewLayout.invalidateLayout()
        }
    }
    
    private func setupView() {
        view.addSubview(photoCollection)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            photoCollection.topAnchor.constraint(equalTo: self.view.topAnchor),
            photoCollection.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            photoCollection.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            photoCollection.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
        ])
    }
}


