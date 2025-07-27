//
//  SaveImageCacheStateInteractor.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct SaveImageCacheStateDecorator: ImageCache {
    private let decoratee: ImageCache
    private let imageSteteCache: ImageStateCache
    private let mapper: (Data) -> String?
    
    init(decoratee: ImageCache, imageSteteCache: ImageStateCache, mapper: @escaping (Data) -> String?) {
        self.decoratee = decoratee
        self.imageSteteCache = imageSteteCache
        self.mapper = mapper
    }
    
    func save(image: MirrorImage, completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        decoratee.save(image: image) { result in
            switch result {
            case let .success(id):
                if let data = image.serialized, let deserialized = mapper(data) {
                    save(id: id, serialized: deserialized, completion: completion)
                } else {
                    completion(.failure(.savingStateFailed))
                }
            case let .failure(error):
                completion(.failure(.savingImageFailed))
            }
        }
    }
    
    private func save(id: String, serialized state: String, completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        imageSteteCache.save(
            state: MirrorEditState(id: id, JSON: state),
            completion: { result in
                switch result {
                case .success: completion(.success(id))
                case let .failure(error): completion(.failure(.savingStateFailed))
                }
            })
    }
}
