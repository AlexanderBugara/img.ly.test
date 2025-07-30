//
//  ImageCache.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation
import UniformTypeIdentifiers

enum ImageSavingError: Error {
    case writingPermissionError
    case savingImageFailed
    case savingStateFailed
}

struct MirrorImage {
    let fileType: UTType?
    let fileName: String?
    let image: Data
    let serialized: Data?
    let source: Data?
}

protocol ImageCache {
    func save(
        image: MirrorImage,
        completion: @escaping (Result<String, ImageSavingError>) -> Void)
}

