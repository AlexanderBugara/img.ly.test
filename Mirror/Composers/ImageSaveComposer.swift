//
//  ImageSaveComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct ImageSaveComposer {
    private init() {}
    static func compose(galery: ImageCache, storage: ImageStateCache) -> ImageCache {
        SaveImageCacheStateDecorator(
            decoratee: galery,
            imageSteteCache: storage,
            mapper: JSONMapper.map)
    }
}

struct JSONMapper {
    private init() {}
    static func map(_ serializedSettings: Data) -> String? {
        String(data: serializedSettings, encoding: .utf8)
    }
}
