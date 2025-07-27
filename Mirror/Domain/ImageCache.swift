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

struct MirrorImage {
    let image: Data
    let stage: Data?
}

protocol ImageCache {
    func save(
        image: MirrorImage,
        completion: @escaping (Result<String, ImageSavingError>) -> Void)
}


