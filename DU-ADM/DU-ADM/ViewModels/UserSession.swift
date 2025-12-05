//
//  UserSession.swift
//  DU-ADM
//
//  Created by nipa.gohel on 05/12/25.
//

import Foundation

final class UserSession {
    static let shared = UserSession()
    private let loggedInKey = "LoggedInEmail_v1"
    private init() {}

    var currentUserEmail: String? {
        UserDefaults.standard.string(forKey: loggedInKey)
    }

    var isLoggedIn: Bool {
        currentUserEmail != nil
    }

    func login(email: String) {
        UserDefaults.standard.set(email, forKey: loggedInKey)
    }

    func logout() {
        UserDefaults.standard.removeObject(forKey: loggedInKey)
    }
}
