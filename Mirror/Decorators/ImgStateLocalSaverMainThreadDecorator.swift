//
//  ImgStateLocalSaverMainThreadDecorator.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import Foundation

struct ImgStateLocalSaverMainThreadDecorator: ImageStateCache {
    private let decoratee: ImageStateCache
    init(decoratee: ImageStateCache) {
        self.decoratee = decoratee
    }
    func save(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateSavingError>) -> Void) {
        decoratee.save(state: state) { result in
            if Thread.isMainThread {
                completion(result)
            } else {
                DispatchQueue.main.async {
                    completion(result)
                }
            }
        }
    }
}
