//
//  ImageSaveComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation

struct ImageRemoverComposer {
    private init() {}
    static func compose(_ storage: Storage) -> ImageStateRemoveFileRemoveDecorator {
        ImageStateRemoveFileRemoveDecorator(
            decoartee: ImgStateLocalRemoverMainThreadDecorator(
                decoratee: ImgStateLocalLoader(storage: storage)),
            imageFileRemover: FileImageLoader())
        
    }
}
