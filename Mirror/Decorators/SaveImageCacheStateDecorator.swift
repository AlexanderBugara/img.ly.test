//
//  SaveImageCacheStateDecorator.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct SaveImageCacheStateInteractor {
    private let imageCache: ImageCache
    private let imageSteteCache: ImageStateCache
    
    init(imageCache: ImageCache, imageSteteCache: ImageStateCache) {
        self.imageCache = imageCache
        self.imageSteteCache = imageSteteCache
    }
    
    func save(image: MirrorImage, JSON: String, completion: @escaping (Result<Void, Error>) -> Void) {
        imageCache.save(image: image) { result in
            switch result {
            case let .success(id):
                imageSteteCache.save(
                    state: MirrorEditState(id: id, JSON: JSON),
                    completion: { result in
                        switch result {
                        case .success: completion(.success(()))
                        case let .failure(error): completion(.failure(error))
                        }
                    })
            case let .failure(error): break
            }
        }
    }
}
