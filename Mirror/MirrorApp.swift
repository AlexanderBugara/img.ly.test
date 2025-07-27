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
    let storage = Storage()
    
    var body: some Scene {
        WindowGroup {
            ContentView(photoEditorView: { image, dismiss  in
                PhotoEditorSwiftUIView(
                    image: image,
                    imageSaveInteractor: ImageSaveComposer.compose(
                        galery: imageSaver,
                        storage: LocalImageStateLoader(
                            storage: storage
                        ))
                ) { result in
                    dismiss(result)
                }
            })
        }
    }
}
