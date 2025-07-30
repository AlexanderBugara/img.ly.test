//
//  SaveImageCompositor.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation

struct SaveImageCompositor: ImageCache {
    private let gallery: ImageCache
    private let fileCache: FileImageCach
    
    init(gallery: ImageCache, fileCache: FileImageCach) {
        self.gallery = gallery
        self.fileCache = fileCache
    }
    
    func save(image: MirrorImage, completion: @escaping (Result<String, ImageSavingError>) -> Void) {
        gallery.save(image: image) { result in
            switch result {
            case let .success(id):
                fileCache.save(
                    image: MirrorImage(
                    fileType: image.fileType,
                    fileName: id,
                    image: image.image,
                    serialized: image.serialized, 
                    source: image.source), completion: { result in
                        switch result {
                        case .success: completion(.success(id))
                        case let .failure(error): completion(.failure(error))
                        }
                    })
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }
}
