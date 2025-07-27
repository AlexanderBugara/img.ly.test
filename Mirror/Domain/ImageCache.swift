//
//  ImageCache.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

enum ImageSavingError: Error {
    case writingPermissionError
    case savingFaild
}

struct MirrorEditState {
    let id: UUID
    let JSON: String
}

struct MirrorImage {
    let data: Data
}

protocol ImageCache {
    func save(
        image: MirrorImage,
        completion: @escaping (Result<String, ImageSavingError>) -> Void)
}


