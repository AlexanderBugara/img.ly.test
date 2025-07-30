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

enum ImageStateLoadingError: Error {
    case loadingError
    case empty
}

protocol StateLoading {
    func loadLocal(completion: @escaping (Result<MirrorEditState, ImageStateLoadingError>) -> Void)
}

protocol StatesLoading {
    func loadLocal(completion: @escaping (Result<[MirrorEditState], ImageStateLoadingError>) -> Void)
}

enum ImageStateRemovingError: Error {
    case removeStateError
}
protocol ImageStateRemoving {
    func remove(state: MirrorEditState, completion: @escaping (Result<Void, ImageStateRemovingError>) -> Void)
}

protocol ImageLoading {
    func load(state: MirrorEditState, completion: @escaping (Result<MirrorImage, ImageStateLoadingError>) -> Void)
}


