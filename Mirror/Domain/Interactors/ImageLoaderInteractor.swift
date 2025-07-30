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

protocol ImagesWithStatesLoading {
    func loadAll(completion: @escaping (Result<[StateWithImage], ImageStateLoadingError>) -> Void)
}

struct CacheLocalLoaderInteractor: ImagesWithStatesLoading {
    private let statesLoader: StatesLoading
    private let stateRemover: ImageStateRemoving
    private let fileRemover: ImageFileRemoving
    private let imageLoader: ImageLoading
    
    init(
        statesLoader: StatesLoading,
        stateRemover: ImageStateRemoving,
        fileRemover: ImageFileRemoving,
        imageLoader: ImageLoading) {
        self.statesLoader = statesLoader
        self.stateRemover = stateRemover
        self.fileRemover = fileRemover
        self.imageLoader = imageLoader
    }
    
    func loadAll(completion: @escaping (Result<[StateWithImage], ImageStateLoadingError>) -> Void) {
        statesLoader.loadLocal { result in
            switch result {
            case let .success(states):
                var acc: [StateWithImage] = []
                for state in states {
                    loadImage(state: state) { image in
                        if let image = image {
                            acc.append(StateWithImage(state: state, image: image))
                        } else {
                            stateRemover.remove(state: state, completion: {_ in })
                            fileRemover.remove(state: state, completion: {_ in })
                        }
                    }
                }
                completion(.success(acc))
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
