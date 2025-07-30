//
//  ImageStateRemoveFileRemoveDecorator.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import Foundation

struct ImageStateRemoveFileRemoveDecorator: ImageStateRemoving {
    private let decoartee: ImageStateRemoving
    private let imageFileRemover: ImageFileRemoving
    init(decoartee: ImageStateRemoving, imageFileRemover: ImageFileRemoving) {
        self.decoartee = decoartee
        self.imageFileRemover = imageFileRemover
    }
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void) {
        decoartee.remove(state: state) { result in
            switch result {
            case .success:
                removeFile(state: state, completion: completion)
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }
    
    private func removeFile(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void) {
        imageFileRemover.remove(state: state) { result in
            switch result {
            case .success:
                completion(.success(()))
            case let .failure(error):
                completion(.failure(.removeStateError))
            }
        }
    }
}
