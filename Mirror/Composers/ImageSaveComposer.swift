//
//  ImageSaveComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation
//
//  ImgStateLocalLoaderMainThreadDecorator.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

struct ImageSaveComposer {
    private init() {}
    static func compose(_ storage: Storage) -> ImageCache {
        SaveImageCompositor(gallery: SaveImageCacheStateDecorator(
            decoratee: ImageToLocalGalerySaver(),
            imageSteteCache: ImgStateLocalSaverMainThreadDecorator(decoratee: ImgStateLocalLoader(
                storage: storage
            )),
            mapper: JSONMapper.map), fileCache: FileImageLoader())
        
    }
}

struct JSONMapper {
    private init() {}
    static func map(_ serializedSettings: Data) -> String? {
        String(data: serializedSettings, encoding: .utf8)
    }
}
