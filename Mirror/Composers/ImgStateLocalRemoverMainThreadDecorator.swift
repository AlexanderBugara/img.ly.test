//
//  ImgStateLocalRemoverMainThreadDecorator.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import Foundation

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
