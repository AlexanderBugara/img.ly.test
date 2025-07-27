//
//  SaveImageCompositor.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/28/25.
//

import Foundation

struct SaveImageCompositor: ImageCache {
    private let gallery: ImageCache
    private let fileCache: ImageCache
    
    init(gallery: ImageCache, fileCache: ImageCache) {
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
                    serialized: image.serialized), completion: completion)
            case let .failure(error):
                completion(.failure(error))
            }
        }
    }
}
