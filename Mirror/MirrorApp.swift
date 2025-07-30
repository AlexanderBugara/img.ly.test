//
//  MirrorApp.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI

@main
struct MirrorApp: App {
    let storage = Storage()
    
    var body: some Scene {
        WindowGroup {
            ContentView(
                imagesWithStagesLoader: ImageLoaderComposer.compose(storage),
                photoEditorView: { item, dismiss  in
                    IamageEditorContainerView(
                        editorItem: item,
                        imageSaveInteractor: ImageSaveComposer.compose(storage)
                    ) { result in
                        dismiss(result)
                    }
                }, editView: { images in
                    EditCachedImagesView(images: images)
                })
        }
    }
}
