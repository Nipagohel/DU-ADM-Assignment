//
//  FavoritesViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import UIKit
import RxSwift
import RxCocoa
import RealmSwift

class FavoritesViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    private let tableView = UITableView()
    private let viewModel: PostsViewModel
    private let disposeBag = DisposeBag()
    private let realmService = RealmService.shared
    private var token: NotificationToken?
    private var favorites: [Post] = []
    init(viewModel: PostsViewModel) {
        self.viewModel = viewModel
           super.init(nibName: nil, bundle: nil)
       }

       required init?(coder: NSCoder) { fatalError() }
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Favorites"
        view.backgroundColor = .systemBackground
        setupTable()
        loadFavorites()
    }

    private func setupTable() {
        view.addSubview(tableView)
        tableView.frame = view.bounds
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.register(PostCell.self, forCellReuseIdentifier: PostCell.identifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        tableView.delegate = self
        tableView.dataSource = self
    }

    private func loadFavorites() {
        let results = realmService.getFavorites()
        favorites = Array(results)
        tableView.reloadData()

        token?.invalidate()
        token = results.observe { [weak self] changes in
            guard let self = self else { return }
            switch changes {
            case .initial(let collection), .update(let collection, _, _, _):
                self.favorites = Array(collection)
                self.tableView.reloadData()
                NotificationCenter.default.post(name: .favoriteChanged, object: nil)
            case .error(let error):
                print("Realm observe error:", error)
            }
        }
    }

    deinit { token?.invalidate() }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favorites.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: PostCell.identifier, for: indexPath) as? PostCell else {
            return UITableViewCell()
        }

        let post = favorites[indexPath.row]
        cell.configure(with: post)

        cell.onFavTapped = { [weak self] in
            guard let self = self else { return }
            self.realmService.removeFavorite(postId: post.id)
                .subscribe(onCompleted: {
                    NotificationCenter.default.post(name: .favoriteChanged, object: nil)
                })
                .disposed(by: self.disposeBag)
        }

        return cell
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {

        let delete = UIContextualAction(style: .destructive, title: "Remove") { [weak self] _, _, completion in
            guard let self = self else { return completion(false) }
            let post = self.favorites[indexPath.row]

            self.realmService.removeFavorite(postId: post.id)
                .subscribe(onCompleted: {
                    NotificationCenter.default.post(name: .favoriteChanged, object: nil)
                    completion(true)
                }, onError: { _ in completion(false) })
                .disposed(by: self.disposeBag)
        }

        return UISwipeActionsConfiguration(actions: [delete])
    }
}
