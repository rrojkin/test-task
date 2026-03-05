//
//  RootTabBarController.swift
//  Gallery App
//
//  Created by Antony Razhnou on 3/3/26.
//

import Foundation
import UIKit

final class RootTabBarController: UITabBarController {
    private enum Icons {
        static let photoRect = "photo.on.rectangle"
        static let heart = "heart"
    }
    
    private let layout: MasonryLayout = MasonryLayout()
    private let likedStore: FavoritesStore = CoreDataFavoritesStore()
    private let photosStore = PhotosStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTabs()
    }
    
    private func setupTabs() {
        let vm = MainViewModel(photosStore: photosStore, likedStore: likedStore)
        let mainVC = MainView(vm: vm)
        mainVC.title = Strings.Tab.all
        let mainNav = UINavigationController(rootViewController: mainVC)
        mainNav.tabBarItem = UITabBarItem(
            title: Strings.Tab.all,
            image: UIImage(systemName: Icons.photoRect),
            tag: 0
        )
        
        let favoritesVC = FavoritesView(viewModel: FavoritesViewModel(photosStore: photosStore, likedStore: likedStore))
        favoritesVC.title = Strings.Tab.favorites
        let favoritesNav = UINavigationController(rootViewController: favoritesVC)
        favoritesNav.tabBarItem = UITabBarItem(
            title: Strings.Tab.favorites,
            image: UIImage(systemName: Icons.heart),
            tag: 1
        )
        
        viewControllers = [mainNav, favoritesNav]
    }
}
