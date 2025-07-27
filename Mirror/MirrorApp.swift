//
//  MirrorApp.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI

@main
struct MirrorApp: App {
    let imageSaver = ImageToLocalGalerySaver()
    lazy var imageStateCacher = LocalImageLoader(storage: storage)
    let storage = Storage()
    
    var body: some Scene {
        WindowGroup {
            ContentView(photoEditorView: { image, dismiss  in
                PhotoEditorSwiftUIView(image: image, imageSaveInteractor: self.imageSaver) { result in
                    dismiss(result)
                }
            })
        }
    }
}
