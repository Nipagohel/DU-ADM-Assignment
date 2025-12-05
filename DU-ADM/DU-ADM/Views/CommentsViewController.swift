//
//  CommentsViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 05/12/25.
//

import UIKit
import RxSwift
import RxCocoa

class CommentsViewController: UIViewController {

    private let disposeBag = DisposeBag()
    private let tableView = UITableView()
    private let post: Post
    private let viewModel: PostsViewModel?

    init(post: Post, viewModel: PostsViewModel?) {
        self.post = post
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        title = "Comments"
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupTable()
        bind()
        viewModel?.fetchComments(forPost: post.id)
    }

    private func setupTable() {
        view.addSubview(tableView)
        tableView.frame = view.bounds
        tableView.separatorStyle = .none
        tableView.backgroundColor = .systemBackground
        tableView.register(CommentCell.self, forCellReuseIdentifier: CommentCell.identifier)
    }

    private func bind() {
        viewModel?.comments(forPostId: post.id)
            .observe(on: MainScheduler.instance)
            .bind(to: tableView.rx.items(
                cellIdentifier: CommentCell.identifier,
                cellType: CommentCell.self
            )) { index, comment, cell in
                cell.configure(comment)
            }
            .disposed(by: disposeBag)
    }
}

