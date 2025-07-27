//
//  LocalImageStateLoader.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct LocalImageStateLoader: ImageStateCache {
    let storage: StorageImageChangingStateSaving
    
    func save(state: MirrorEditState,
              completion: @escaping (Result<Void, ImageStateSavingError>) -> Void) {
        storage.save(state: LocalImageState(JSON: state.JSON, id: state.id), completion: {
            completion(.success(()))
        })
    }
}
