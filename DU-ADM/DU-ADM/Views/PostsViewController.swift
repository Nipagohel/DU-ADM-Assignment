//
//  PostsViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import UIKit
import RxSwift
import RxCocoa

class PostsViewController: UIViewController {

    private let viewModel: PostsViewModel
    private let disposeBag = DisposeBag()
    private let tableView = UITableView()

    init(viewModel: PostsViewModel) {
        self.viewModel = viewModel 
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Posts"
        view.backgroundColor = .systemBackground

        setupTable()
        bind()

        // 🚀 FIX: Now it loads data immediately on first login
        viewModel.refresh()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleFavoriteChange),
            name: .favoriteChanged,
            object: nil
        )
    }

    private func setupTable() {
        tableView.frame = view.bounds
        tableView.register(PostCell.self, forCellReuseIdentifier: PostCell.identifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 120
        view.addSubview(tableView)
    }

    private func bind() {
        viewModel.posts
            .observe(on: MainScheduler.instance)
            .bind(to: tableView.rx.items(cellIdentifier: PostCell.identifier, cellType: PostCell.self)) { [weak self] index, post, cell in
                cell.configure(with: post)
                cell.onFavTapped = { [weak self] in
                    self?.viewModel.toggleFavorite(post: post)
                    NotificationCenter.default.post(name: .favoriteChanged, object: nil)
                }
            }
            .disposed(by: disposeBag)

        tableView.rx.modelSelected(Post.self)
            .subscribe(onNext: { [weak self] post in
                guard let self = self else { return }
                if let idx = self.tableView.indexPathForSelectedRow {
                    self.tableView.deselectRow(at: idx, animated: true)
                }
                let vc = CommentsViewController(post: post, viewModel: self.viewModel)
                self.navigationController?.pushViewController(vc, animated: true)
            })
            .disposed(by: disposeBag)

        let refreshControl = UIRefreshControl()
        tableView.refreshControl = refreshControl
        refreshControl.rx.controlEvent(.valueChanged)
            .subscribe(onNext: { [weak self] in
                self?.viewModel.refresh()
            })
            .disposed(by: disposeBag)

        viewModel.isLoading
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] loading in
                if !loading {
                    self?.tableView.refreshControl?.endRefreshing()
                }
            })
            .disposed(by: disposeBag)

        viewModel.error
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] err in
                let alert = UIAlertController(title: "Error", message: err.localizedDescription, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "OK", style: .default))
                self?.present(alert, animated: true)
            })
            .disposed(by: disposeBag)
    }

    @objc private func handleFavoriteChange() {
        tableView.reloadData()
    }
}

