//
//  ImageCache.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

enum ImageSavingError: Error {
    case writingPermissionError
    case savingImageFailed
    case savingStateFailed
}

struct MirrorImage {
    let image: Data
    let serialized: Data?
}

protocol ImageCache {
    func save(
        image: MirrorImage,
        completion: @escaping (Result<String, ImageSavingError>) -> Void)
}


