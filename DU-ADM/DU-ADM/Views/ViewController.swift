//
//  ViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import UIKit

class ViewController: UITabBarController {
    private let postsViewModel = PostsViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let viewModel = PostsViewModel()

        let postsVC = PostsViewController(viewModel: viewModel)
        let favVC = FavoritesViewController(viewModel: viewModel)

        postsVC.tabBarItem = UITabBarItem(title: "Posts", image: UIImage(systemName: "list.bullet"), tag: 0)
        favVC.tabBarItem = UITabBarItem(title: "Favorites", image: UIImage(systemName: "star.fill"), tag: 1)

        viewControllers = [UINavigationController(rootViewController: postsVC),
                           UINavigationController(rootViewController: favVC)]

        if let nav = viewControllers?.first as? UINavigationController,
           let root = nav.viewControllers.first {
            root.navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Logout",
                                                                      style: .plain,
                                                                      target: self,
                                                                      action: #selector(logoutTapped))
        }
    }

    @objc private func logoutTapped() {
        postsViewModel.clearFavoritesOnLogout()
        UserSession.shared.logout()
        let login = LoginViewController()
        login.modalPresentationStyle = .fullScreen
        self.present(login, animated: true, completion: nil)
    }
}


