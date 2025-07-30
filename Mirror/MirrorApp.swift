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
            Mainview(
                imagesWithStagesLoader: ImageLoaderComposer.compose(storage),
                photoEditorView: { item, dismiss  in
                    IamageEditorContainerView(
                        editorItem: item,
                        imageSaveInteractor: ImageSaveComposer.compose(storage), 
                        fileSaver: FileImageLoader()
                    ) { result in
                        dismiss(result)
                    }
                }, editView: { images, showEditor, close   in
                    EditCachedImagesView(
                        images: images,
                        imageRemover: ImageRemoverComposer.compose(storage),
                        onEdit: { image in
                        showEditor(image)
                        }, close: close)
                })
        }
    }
}
