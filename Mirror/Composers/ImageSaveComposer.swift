//
//  ImageSaveComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct ImageSaveComposer {
    private init() {}
    static func compose(galery: ImageCache, fileCache: ImageCache, storage: ImageStateCache) -> ImageCache {
        SaveImageCompositor(gallery: SaveImageCacheStateDecorator(
            decoratee: galery,
            imageSteteCache: storage,
            mapper: JSONMapper.map), fileCache: fileCache)
        
    }
}

struct JSONMapper {
    private init() {}
    static func map(_ serializedSettings: Data) -> String? {
        String(data: serializedSettings, encoding: .utf8)
    }
}
