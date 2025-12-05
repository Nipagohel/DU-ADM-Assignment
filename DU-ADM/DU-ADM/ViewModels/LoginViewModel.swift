//
//  LoginViewModel.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import RxSwift
import RxCocoa

final class LoginViewModel {
    // Inputs
    let email = BehaviorRelay<String>(value: "")
    let password = BehaviorRelay<String>(value: "")

    // Outputs
    let isValid: Observable<Bool>
    private let disposeBag = DisposeBag()
    private let _loginSuccess = PublishSubject<Void>()
    var loginSuccess: Observable<Void> { _loginSuccess.asObservable() }

    init() {
        let emailValid = email.map { Self.isValidEmail($0) }
        let passwordValid = password.map { $0.count >= 8 && $0.count <= 15 }
        isValid = Observable.combineLatest(emailValid, passwordValid) { $0 && $1 }
    }

    func submit() {
        let emailValue = email.value.trimmingCharacters(in: .whitespacesAndNewlines)
        UserSession.shared.login(email: emailValue)
        _loginSuccess.onNext(())
    }

    static func isValidEmail(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        return NSPredicate(format: "SELF MATCHES %@", pattern).evaluate(with: trimmed)
    }

    func logout() {
        UserSession.shared.logout()
    }
}
