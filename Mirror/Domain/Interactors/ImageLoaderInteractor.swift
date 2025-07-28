//
//  ImageLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation

struct StateWithImage {
    let state: MirrorEditState
    let image: MirrorImage
}

protocol ImageWithStageLoading {
    func loadLatest(completion: @escaping (Result<StateWithImage, ImageStateLoadingError>) -> Void)
}

struct ImageLoaderInteractor: ImageWithStageLoading {
    private let stateLoader: ImageStateLoading
    private let stateRemover: ImageStateRemoving
    private let imageLoader: ImageLoading
    
    init(stateLoader: ImageStateLoading, stateRemover: ImageStateRemoving, imageLoader: ImageLoading) {
        self.stateLoader = stateLoader
        self.stateRemover = stateRemover
        self.imageLoader = imageLoader
    }
    
    func loadLatest(completion: @escaping (Result<StateWithImage, ImageStateLoadingError>) -> Void) {
        stateLoader.load { result in
            switch result {
            case let .success(state): 
                loadImage(state: state) { image in
                    if let image = image {
                        completion(.success(StateWithImage(state: state, image: image)))
                    } else {
                        stateRemover.remove(state: state, completion: {_ in })
                        loadLatest(completion: completion)
                    }
                }
            case let .failure(error):
                completion(.failure(.empty))
            }
        }
    }
    
    private func loadImage(state: MirrorEditState, completion: @escaping (MirrorImage?) -> Void) {
        imageLoader.load(state: state) { result in
            switch result {
            case let .success(image): completion(image)
            case let .failure(error): completion(nil)
            }
        }
    }
}
