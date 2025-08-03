//
//  LastImageLocalLoaderInteractor.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 8/3/25.
//

import Foundation

struct LastImageLocalLoaderInteractor: ImageWithStageLoading {
    private let stateLoader: StateLoading
    private let stateRemover: ImageStateRemoving
    private let imageLoader: ImageLoading
    
    init(stateLoader: StateLoading, stateRemover: ImageStateRemoving, imageLoader: ImageLoading) {
        self.stateLoader = stateLoader
        self.stateRemover = stateRemover
        self.imageLoader = imageLoader
    }
    
    func loadLatest(completion: @escaping (Result<StateWithImage, ImageStateLoadingError>) -> Void) {
        stateLoader.loadLocal { result in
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
            case .failure:
                completion(.failure(.empty))
            }
        }
    }
    
    private func loadImage(state: MirrorEditState, completion: @escaping (MirrorImage?) -> Void) {
        imageLoader.load(state: state) { result in
            switch result {
            case let .success(image): completion(image)
            case .failure: completion(nil)
            }
        }
    }
}
