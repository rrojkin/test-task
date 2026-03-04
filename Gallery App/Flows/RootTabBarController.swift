//
//  RootTabBarController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

final class RootTabBarController: UITabBarController {
    
    private let layout: MasonryLayout = MasonryLayout()
    private let likedStore: CoreDataFavoritesStore = CoreDataFavoritesStore()
    private let photosStore = PhotosStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }
    
    private func setupTabs() {
        let vm = MainViewModel(photosStore: photosStore, likedStore: likedStore)
        let mainVC = MainView(vm: vm)
        mainVC.title = "All"
        let mainNav = UINavigationController(rootViewController: mainVC)
        mainNav.tabBarItem = UITabBarItem(
            title: "All",
            image: UIImage(systemName: "photo.on.rectangle"),
            tag: 0
        )
        
        let favoritesVC = FavoritesView(viewModel: FavoritesViewModel(photosStore: photosStore, likedStore: likedStore))
        favoritesVC.title = "Favorites"
        let favoritesNav = UINavigationController(rootViewController: favoritesVC)
        favoritesNav.tabBarItem = UITabBarItem(
            title: "Favorites",
            image: UIImage(systemName: "heart"),
            tag: 1
        )
        
        viewControllers = [mainNav, favoritesNav]
    }
}
