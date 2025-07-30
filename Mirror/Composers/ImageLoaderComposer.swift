//
//  ImageLoaderComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/29/25.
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

struct ImgStateLocalRemoverMainThreadDecorator: ImageStateRemoving {
    private let decoratee: ImageStateRemoving
    init(decoratee: ImageStateRemoving) {
        self.decoratee = decoratee
    }
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void) {
        decoratee.remove(state: state) { result in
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

struct ImageLoaderComposer {
    private init() {}
    static func compose(_ storage: Storage) -> CacheLocalLoaderInteractor {
        CacheLocalLoaderInteractor(
            statesLoader: ImgStateLocalLoaderMainThreadDecorator(
                decoratee: ImgStateLocalLoader(storage: storage)),
            stateRemover: ImgStateLocalRemoverMainThreadDecorator(decoratee: ImgStateLocalLoader(storage: storage)),
            fileRemover: FileImageLoader(),
            imageLoader: FileImageLoader())
    }
}
