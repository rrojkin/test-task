//
//  ViewController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/17/26.
//

import UIKit

class MainView: UIViewController {
    let viewModel = MainViewModel()
    
    lazy var photoCollection: UICollectionView = {
        let layout = MasonryLayout()
        layout.delegate = self
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.dataSource = self
        collection.delegate = self
        collection.register(PhotoCollectionCell.self, forCellWithReuseIdentifier: String(describing: PhotoCollectionCell.self))
        collection.backgroundColor = .blue
        return collection
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupViewModel()
    
        viewModel.loadInitial()
    }
    
    private func setupViewModel() {
        viewModel.onInitialReload = { [weak self] in
            guard let self else { return }
            self.photoCollection.collectionViewLayout.invalidateLayout()
            self.photoCollection.reloadData()
        }
        
        viewModel.onInsertItems = { [weak self] indexPaths in
            guard let self else { return }
            self.photoCollection.performBatchUpdates {
                self.photoCollection.collectionViewLayout.invalidateLayout()
                self.photoCollection.insertItems(at: indexPaths)
            }
        }
        
        viewModel.onError = { message in
            print("VM error:", message)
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
