//
//  RealmService.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import RealmSwift
import RxSwift

final class RealmService {
    static let shared = RealmService()
    private let realm: Realm

    private init() {
        realm = try! Realm()
    }

    func savePosts(_ posts: [Post]) -> Completable {
        return Completable.create { completable in
            do {
                try self.realm.write {
                    for p in posts {
                        if let existing = self.realm.object(ofType: Post.self, forPrimaryKey: p.id) {
                            existing.title = p.title
                            existing.body = p.body
                            existing.userId = p.userId
                        } else {
                            self.realm.add(p, update: .modified)
                        }
                    }
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }
            return Disposables.create()
        }
    }

    func getAllPosts() -> Results<Post> {
        realm.objects(Post.self).sorted(byKeyPath: "id", ascending: true)
    }

    func getPostsArray() -> [Post] {
        Array(getAllPosts())
    }

    func getFavorites() -> Results<Post> {
        realm.objects(Post.self).filter("isFavorite == true").sorted(byKeyPath: "id", ascending: true)
    }

    func toggleFavorite(postId: Int) -> Completable {
        Completable.create { completable in
            do {
                try self.realm.write {
                    if let p = self.realm.object(ofType: Post.self, forPrimaryKey: postId) {
                        p.isFavorite.toggle()
                    }
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }
            return Disposables.create()
        }
    }

    func removeFavorite(postId: Int) -> Completable {
        Completable.create { completable in
            do {
                try self.realm.write {
                    if let p = self.realm.object(ofType: Post.self, forPrimaryKey: postId) {
                        p.isFavorite = false
                    }
                }
                completable(.completed)
            } catch {
                completable(.error(error))
            }
            return Disposables.create()
        }
    }
}
