//
//  ImageLoaderComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/29/25.
//

import Foundation

struct ImageLoaderComposer {
    private init() {}
    static func compose(_ storage: Storage) -> CacheLocalLoaderInteractor {
        CacheLocalLoaderInteractor(
            statesLoader: ImgStateLocalLoaderMainThreadDecorator(
                decoratee: ImgStateLocalLoader(storage: storage)),
            stateRemover: ImgStateLocalRemoverMainThreadDecorator(decoratee: ImgStateLocalLoader(storage: storage)),
            fileRemover: FileImageLoader(),
            imageLoader: FileImageLoader())
    }
}
