//
//  ImageLoaderComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/29/25.
//

import Foundation

struct ImageLoaderComposer {
    private init() {}
    static func compose(_ storage: Storage) -> ImageLoaderInteractor {
        ImageLoaderInteractor(
            stateLoader: LocalImageStateLoader(storage: storage),
            stateRemover: LocalImageStateLoader(storage: storage),
            imageLoader: FileImageLoader())
    }
}
