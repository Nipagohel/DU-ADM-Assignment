//
//  ViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import UIKit

class ViewController: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()

        let postsVC = PostsViewController()
        let favVC = FavoritesViewController()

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
        UserSession.shared.logout()
        let login = LoginViewController()
        login.modalPresentationStyle = .fullScreen
        self.present(login, animated: true, completion: nil)
    }
}


