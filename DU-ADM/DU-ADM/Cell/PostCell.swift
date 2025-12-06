//
//  PostCell.swift
//  DU-ADM
//
//  Created by nipa.gohel on 05/12/25.
//

import UIKit

final class PostCell: UITableViewCell {

    static let identifier = "PostCell"

    var onFavTapped: (() -> Void)?

    private let card: UIView = {
        let v = UIView()
        v.layer.cornerRadius = 14
        v.backgroundColor = UIColor.systemGray6
        v.layer.shadowColor = UIColor.black.cgColor
        v.layer.shadowOpacity = 0.08
        v.layer.shadowRadius = 4
        v.layer.shadowOffset = CGSize(width: 0, height: 2)
        return v
    }()

    private let titleLabel: UILabel = {
        let lbl = UILabel()
        lbl.numberOfLines = 2
        lbl.font = .systemFont(ofSize: 16, weight: .semibold)
        lbl.textColor = .label
        return lbl
    }()

    private let bodyLabel: UILabel = {
        let lbl = UILabel()
        lbl.numberOfLines = 3
        lbl.font = .systemFont(ofSize: 14)
        lbl.textColor = .secondaryLabel
        return lbl
    }()

    let favButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.tintColor = .systemGray
        btn.setImage(UIImage(systemName: "star"), for: .normal)
        btn.contentVerticalAlignment = .fill
        btn.contentHorizontalAlignment = .fill
        return btn
    }()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        favButton.addTarget(self, action: #selector(favTapped), for: .touchUpInside)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func prepareForReuse() {
        super.prepareForReuse()
        onFavTapped = nil
    }

    private func setupUI() {
        selectionStyle = .none
        contentView.backgroundColor = .clear

        contentView.addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [titleLabel, bodyLabel])
        textStack.axis = .vertical
        textStack.spacing = 6

        card.addSubview(textStack)
        card.addSubview(favButton)

        textStack.translatesAutoresizingMaskIntoConstraints = false
        favButton.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),

            textStack.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: favButton.leadingAnchor, constant: -12),
            textStack.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            textStack.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14),

            favButton.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            favButton.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            favButton.widthAnchor.constraint(equalToConstant: 30),
            favButton.heightAnchor.constraint(equalToConstant: 30)
        ])
    }

    func configure(with post: Post) {
        titleLabel.text = "\(post.id). \(post.title.capitalized)"
        bodyLabel.text = post.body

        let icon = post.isFavorite ? "star.fill" : "star"
        favButton.setImage(UIImage(systemName: icon), for: .normal)
        favButton.tintColor = post.isFavorite ? .systemYellow : .systemGray
    }

    @objc private func favTapped() {
        onFavTapped?()
    }
}
