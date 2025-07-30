//
//  ImgStateLocalLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct ImgStateLocalLoader: ImageStateCache {
    private let storage: StorageImageChangingStateSaving & StorageImageSateLoading & StorageImageSateDeletion & StorageImageSatesLoading
    init(storage: StorageImageChangingStateSaving & StorageImageSateLoading & StorageImageSateDeletion & StorageImageSatesLoading) {
        self.storage = storage
    }
    func save(state: MirrorEditState,
              completion: @escaping (Result<Void, ImageStateSavingError>) -> Void) {
        storage.save(state: LocalImageState(JSON: state.JSON, id: state.id), completion: {
            completion(.success(()))
        })
    }
}

extension ImgStateLocalLoader: StateLoading {
    func loadLocal(completion: @escaping (Result<MirrorEditState, ImageStateLoadingError>) -> Void) {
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

extension ImgStateLocalLoader: StatesLoading {
    func loadLocal(completion: @escaping (Result<[MirrorEditState], ImageStateLoadingError>) -> Void) {
        storage.all {
            completion(.success($0.map { MirrorEditState(id: $0.id, JSON: $0.JSON) }))
        }
    }
}

extension ImgStateLocalLoader: ImageStateRemoving {
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void) {
        storage.remove(state: LocalImageState(JSON: state.JSON, id: state.id)) {
            completion(.success(()))
        }
    }
}
