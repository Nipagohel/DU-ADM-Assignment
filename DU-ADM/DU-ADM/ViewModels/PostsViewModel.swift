//
//  PostsViewModel.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import RxSwift
import RealmSwift
import RxCocoa

class PostsViewModel {

    let posts = BehaviorRelay<[Post]>(value: [])
    let isLoading = BehaviorRelay<Bool>(value: false)
    let error = PublishRelay<Error>()
    let favorites = BehaviorRelay<[Post]>(value: [])

    private let commentsRelay = BehaviorRelay<[Int: [Comment]]>(value: [:])
    private let disposeBag = DisposeBag()
    private let realmSvc = RealmService.shared

    init() {
        let cached = realmSvc.getPostsArray()
        refresh()
        if !cached.isEmpty {
            posts.accept(cached)
            updateFavorites()
        }
    }

    func refresh() {
        isLoading.accept(true)

        APIClient.shared.fetchPosts()
            .flatMap { posts -> Observable<[Post]> in
                return RealmService.shared.savePosts(posts)
                    .andThen(Observable.just(RealmService.shared.getPostsArray()))
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] loadedFromRealm in
                self?.posts.accept(loadedFromRealm)
                self?.updateFavorites()
                self?.isLoading.accept(false)
            }, onError: { [weak self] err in
                // fallback: use cached data from realm
                let cached = self?.realmSvc.getPostsArray() ?? []
                self?.posts.accept(cached)
                self?.updateFavorites()
                self?.error.accept(err)
                self?.isLoading.accept(false)
            })
            .disposed(by: disposeBag)
    }

    func toggleFavorite(post: Post) {
        realmSvc.toggleFavorite(postId: post.id)
            .observe(on: MainScheduler.instance)
            .subscribe(onCompleted: { [weak self] in
                // reload from realm to reflect persisted change
                let updated = RealmService.shared.getPostsArray()
                self?.posts.accept(updated)
                self?.updateFavorites()
            }, onError: { [weak self] err in
                self?.error.accept(err)
            })
            .disposed(by: disposeBag)
    }

    func removeFavorite(postId: Int) {
        realmSvc.removeFavorite(postId: postId)
            .observe(on: MainScheduler.instance)
            .subscribe(onCompleted: { [weak self] in
                let updated = RealmService.shared.getPostsArray()
                self?.posts.accept(updated)
                self?.updateFavorites()
            }, onError: { [weak self] err in
                self?.error.accept(err)
            })
            .disposed(by: disposeBag)
    }

    private func updateFavorites() {
        let favs = RealmService.shared.getFavorites()
        favorites.accept(Array(favs))
    }

    func fetchComments(forPost postId: Int) {
        APIClient.shared.fetchComments(forPostId: postId)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] comments in
                var stored = self?.commentsRelay.value ?? [:]
                stored[postId] = comments
                self?.commentsRelay.accept(stored)
            }, onError: { [weak self] err in
                self?.error.accept(err)
            })
            .disposed(by: disposeBag)
    }

    func comments(forPostId postId: Int) -> Observable<[Comment]> {
        commentsRelay
            .map { $0[postId] ?? [] }
            .distinctUntilChanged()
            .asObservable()
    }
    
    func clearFavoritesOnLogout() {
        do {
            let realm = try Realm()
            let allPosts = realm.objects(Post.self)
            try realm.write {
                allPosts.setValue(false, forKey: "isFavorite")
            }
            let detachedPosts = allPosts.map { $0.detached() }
            posts.accept(Array(detachedPosts))

        } catch {
            print("Error clearing favorites: \(error)")
        }
    }

}

