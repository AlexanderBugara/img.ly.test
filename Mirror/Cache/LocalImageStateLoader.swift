//
//  LocalImageStateLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct LocalImageStateLoader: ImageStateCache {
    private let storage: StorageImageChangingStateSaving & StorageImageSateLoading & StorageImageSateDeletion
    init(storage: StorageImageChangingStateSaving & StorageImageSateLoading & StorageImageSateDeletion) {
        self.storage = storage
    }
    func save(state: MirrorEditState,
              completion: @escaping (Result<Void, ImageStateSavingError>) -> Void) {
        storage.save(state: LocalImageState(JSON: state.JSON, id: state.id), completion: {
            completion(.success(()))
        })
    }
}

extension LocalImageStateLoader: ImageStateLoading {
    func load(completion: @escaping (Result<MirrorEditState, ImageStateLoadingError>) -> Void) {
        storage.latest { state in
            DispatchQueue.main.async {
                if let state = state {
                    completion(.success(MirrorEditState(id: state.id, JSON: state.JSON)))
                } else {
                    completion(.failure(.loadingError))
                }
            }
        }
    }
}

extension LocalImageStateLoader: ImageStateRemoving {
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void) {
        storage.remove(state: LocalImageState(JSON: state.JSON, id: state.id)) {
            completion(.success(()))
        }
    }
}
