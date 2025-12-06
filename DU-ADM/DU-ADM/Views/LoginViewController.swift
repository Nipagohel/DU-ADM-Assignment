//
//  LoginViewController.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import UIKit
import RxSwift
import RxCocoa

class LoginViewController: UIViewController {
    private let disposeBag = DisposeBag()
    private let viewModel = LoginViewModel()

    private let emailField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Email"
        tf.autocapitalizationType = .none
        tf.borderStyle = .roundedRect
        tf.keyboardType = .emailAddress
        return tf
    }()

    private let passwordField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Password"
        tf.isSecureTextEntry = true
        tf.borderStyle = .roundedRect
        return tf
    }()

    private let submitButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Submit", for: .normal)
        b.isEnabled = false
        b.layer.cornerRadius = 8
        b.backgroundColor = .systemBlue
        b.setTitleColor(.white, for: .normal)
        return b
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Login"
        view.backgroundColor = .systemBackground
        setupLayout()
        bindViewModel()
    }

    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [emailField, passwordField, submitButton])
        stack.axis = .vertical
        stack.spacing = 12
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        submitButton.heightAnchor.constraint(equalToConstant: 48).isActive = true
    }

    private func bindViewModel() {
        emailField.rx.text.orEmpty
            .bind(to: viewModel.email)
            .disposed(by: disposeBag)

        passwordField.rx.text.orEmpty
            .bind(to: viewModel.password)
            .disposed(by: disposeBag)

        viewModel.isValid
            .observe(on: MainScheduler.instance)
            .bind(to: submitButton.rx.isEnabled)
            .disposed(by: disposeBag)

        viewModel.isValid
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] valid in
                self?.submitButton.alpha = valid ? 1.0 : 0.5
            }).disposed(by: disposeBag)

        submitButton.rx.tap
            .subscribe(onNext: { [weak self] in
                self?.viewModel.submit()
            }).disposed(by: disposeBag)

        viewModel.loginSuccess
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                self?.goToMainScreen()
            }).disposed(by: disposeBag)
    }

    private func goToMainScreen() {
        let main = ViewController()
        main.modalPresentationStyle = .fullScreen
        self.present(main, animated: true, completion: nil)
    }
}
