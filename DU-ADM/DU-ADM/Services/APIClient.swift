//
//  APIClient.swift
//  DU-ADM
//
//  Created by nipa.gohel on 04/12/25.
//

import Foundation
import Alamofire
import RxSwift

final class APIClient {
    static let shared = APIClient()
    private let baseURL = "https://jsonplaceholder.typicode.com"

    private init() {}

    func fetchPosts() -> Observable<[Post]> {
        return Observable.create { observer in
            AF.request("\(self.baseURL)/posts")
                .responseDecodable(of: [Post].self) { response in
                    switch response.result {
                    case .success(let posts):
                        observer.onNext(posts)
                        observer.onCompleted()
                    case .failure(let error):
                        observer.onError(error)
                    }
                }
            return Disposables.create()
        }
    }

    func fetchComments(forPostId postId: Int) -> Observable<[Comment]> {
        return Observable.create { observer in
            AF.request("\(self.baseURL)/posts/\(postId)/comments")
                .responseDecodable(of: [Comment].self) { response in
                    switch response.result {
                    case .success(let comments):
                        observer.onNext(comments)
                        observer.onCompleted()
                    case .failure(let error):
                        observer.onError(error)
                    }
                }
            return Disposables.create()
        }
    }
}
