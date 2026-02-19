//
//  ViewController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 2/17/26.
//

import UIKit

class ViewController: UIViewController {
    
    lazy var photoCollection: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        
        let collection = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collection.collectionViewLayout = createLayout()
        collection.translatesAutoresizingMaskIntoConstraints = false
        collection.dataSource = self
        collection.register(PhotoCollectionViewCell.self, forCellWithReuseIdentifier: String(describing: PhotoCollectionViewCell.self))
        collection.backgroundColor = .blue
        return collection
    }()
    var photos: [Photo] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let networkManager = NetworkManager()
        
        networkManager.loadNext { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let newPhotos):
                    self.photos.append(contentsOf: newPhotos)
                case .failure(let error):
                    print(error)
                }
            }
        }

        
        
        view.addSubview(photoCollection)
        
        NSLayoutConstraint.activate([
            photoCollection.topAnchor.constraint(equalTo: self.view.topAnchor),
            photoCollection.bottomAnchor.constraint(equalTo: self.view.bottomAnchor),
            photoCollection.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            photoCollection.trailingAnchor.constraint(equalTo: self.view.trailingAnchor)
        ])
        
    }


}

extension ViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 20
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = self.photoCollection.dequeueReusableCell(withReuseIdentifier: String(describing: PhotoCollectionViewCell.self), for: indexPath) as! PhotoCollectionViewCell
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        1
    }
}

extension ViewController {
    private func createLayout(_ leftFractions: [CGFloat] = [0.21, 0.27, 0.17, 0.21, 0.14],
                              _ rightFractions: [CGFloat] = [0.27, 0.14, 0.21, 0.17, 0.21],
                              _ gap: CGFloat = 1.0) -> UICollectionViewCompositionalLayout {
        
        func createVerGrp(_ withFractions: [CGFloat]) -> NSCollectionLayoutGroup {
            let items: [NSCollectionLayoutItem] = withFractions.map { fraction in
                let itemSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(fraction))
                let item = NSCollectionLayoutItem(layoutSize: itemSize)
                return item
            }
            
            let groupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(0.5), heightDimension: .fractionalHeight(1.0))
            let group = NSCollectionLayoutGroup.vertical(layoutSize: groupSize, subitems: items)
            group.interItemSpacing = NSCollectionLayoutSpacing.fixed(gap)
            return group
        }
        
        let leftGroup = createVerGrp(leftFractions)
        let rightGroup = createVerGrp(rightFractions)
        
        let horGroupSize = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1.0), heightDimension: .fractionalHeight(1.0))
        let horGroup = NSCollectionLayoutGroup.horizontal(layoutSize: horGroupSize, subitems: [leftGroup, rightGroup])
        horGroup.interItemSpacing = NSCollectionLayoutSpacing .fixed(gap)
        
        let section = NSCollectionLayoutSection(group: horGroup)
        return UICollectionViewCompositionalLayout(section: section)
    }
}

