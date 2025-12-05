//
//  Comment.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import RealmSwift

class Comment: Object, Codable {
    @Persisted var id: Int = 0
    @Persisted var postId: Int = 0
    @Persisted var name: String = ""
    @Persisted var email: String = ""
    @Persisted var body: String = ""

    override class func primaryKey() -> String? { "id" }
}


