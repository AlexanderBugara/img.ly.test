//
//  ImageStateCache.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct MirrorEditState {
    let id: String
    let JSON: String
}

enum ImageStateSavingError: Error {
    case savingFaild
}

protocol ImageStateCache {
    func save(
        state: MirrorEditState,
        completion: @escaping (Result<Void, ImageStateSavingError>) -> Void)
}

