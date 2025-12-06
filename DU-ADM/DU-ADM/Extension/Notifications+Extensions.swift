//
//  Notifications+Extensions.swift
//  DU-ADM
//
//  Created by nipa.gohel on 05/12/25.
//

import Foundation

extension Notification.Name {
    static let favoriteChanged = Notification.Name("favoriteChanged")
}

extension Post {
    func detached() -> Post {
        let copy = Post()
        copy.id = self.id
        copy.title = self.title
        copy.body = self.body
        copy.isFavorite = self.isFavorite
        return copy
    }
}
