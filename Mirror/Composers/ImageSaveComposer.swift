//
//  ImageSaveComposer.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import Foundation


struct ImgStateLocalLoaderMainThreadDecorator: StatesLoading {
    private let decoratee: StatesLoading
    init(decoratee: StatesLoading) {
        self.decoratee = decoratee
    }
    func loadLocal(completion: @escaping (Result<[MirrorEditState], ImageStateLoadingError>) -> Void) {
        decoratee.loadLocal() { result in
            if Thread.isMainThread {
                completion(result)
            } else {
                DispatchQueue.main.async {
                    completion(result)
                }
            }
        }
    }
}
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
