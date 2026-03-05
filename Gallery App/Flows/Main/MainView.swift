//
//  ViewController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/17/26.
//

import UIKit

class MainView: UIViewController {
    var viewModel: MainViewModel
    
    init(vm: MainViewModel) {
        self.viewModel = vm
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupView()
        setupConstraints()
        setupViewModel()
    
        viewModel.loadInitial()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        let visible = self.photoCollection.indexPathsForVisibleItems
        self.photoCollection.reloadItems(at: visible)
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
        
        viewModel.onError = { [weak self] message, retry in
            guard let self else { return }
            let alert = UIAlertController(title: Strings.Alert.oopsTitle, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: Strings.Common.ok, style: .default))
            
            if let retry {
                alert.addAction(UIAlertAction(title: Strings.Common.retry, style: .default) { _ in retry() })
            }
            
            self.present(alert, animated: true)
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
