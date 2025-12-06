//
//  Post.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import RealmSwift

class Post: Object, Codable {
    @Persisted var id: Int = 0
    @Persisted var userId: Int = 0
    @Persisted var title: String = ""
    @Persisted var body: String = ""
    @Persisted var isFavorite: Bool = false

    override class func primaryKey() -> String? { "id" }

    enum CodingKeys: String, CodingKey {
        case id, userId, title, body, isFavorite
    }

    required convenience init(from decoder: Decoder) throws {
        self.init()
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        userId = try container.decode(Int.self, forKey: .userId)
        title = try container.decode(String.self, forKey: .title)
        body = try container.decode(String.self, forKey: .body)
        isFavorite = try container.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
    }
}


