//
//  PhotoEditorSwiftUIView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import PhotoEditorSDK
import ImglyKit

enum ImageEditorError: Error {
    case unknownImageFormatError
    case didFail
}
struct IamageEditorContainerView: View {
    let editorItem: PhotoEditorItem?
    let imageSaveInteractor: ImageCache
    let fileSaver: FileImageCach
    
    let dismissAction: ((Result<UIImage?, ImageEditorError>) -> Void)
    
    var body: some View {
        if let editorItem = editorItem {
            switch editorItem {
            case let .image(image):
                if let image = image {
                    EditorView(
                        editModel: nil,
                        image: image,
                        imageSaveInteractor: imageSaveInteractor, 
                        fileCache: fileSaver,
                        dismissAction: dismissAction)
                } else {
                    ErrorView()
                }
            case let .restore(compoundState):
                if let image = UIImage(data: compoundState.image.image),
                    let data = compoundState.state.JSON.data(using: .utf8) {
                    EditorView(
                        editModel: ImglyKit.PhotoEditModel(
                            serializedData: data,
                            referenceSize: nil,
                            assetCatalog: AssetCatalog()),
                        image: image,
                        imageSaveInteractor: imageSaveInteractor, 
                        fileCache: fileSaver,
                        dismissAction: dismissAction)
                } else {
                    ErrorView()
                }
            }
        } else {
            ErrorView()
        }
    }
}

struct ErrorView: View {
    var body: some View {
        Text("Edit is not available for selected or restored item.")
    }
}

struct EditorView: View {
    let editModel: ImglyKit.PhotoEditModel?
    let image: UIImage
    let imageSaveInteractor: ImageCache
    let fileCache: FileImageCach
    
    let dismissAction: ((Result<UIImage?, ImageEditorError>) -> Void)
    
    var body: some View {
        PhotoEditor(photo: Photo(image: image), photoEditModel: editModel)
            .onDidSave { result in
                guard let uti = result.output.uti, let type = UTType(uti as String) else {
                    dismissAction(.failure(.unknownImageFormatError))
                    return
                }
                let serialized = result.task.model.serialized(
                    with: result.task.photo,
                    includeImageData: false,
                    assetCatalog: AssetCatalog())
                
                
                imageSaveInteractor.save(
                    image: MirrorImage(
                        fileType: type,
                        fileName: nil,
                        image: result.output.data,
                        serialized: serialized
                    )
                ) { savingResult in
                    switch savingResult {
                    case let .success(id):
                        guard let imageData = image.jpegData(compressionQuality: 1.0) else {
                            return
                        }
                        fileCache.save(
                            image: MirrorImage(
                                fileType: type,
                                fileName: id,
                                image: imageData,
                                serialized: serialized
                            ), completion: { saveFileResult in
                                switch saveFileResult {
                                case .success:
                                    dismissAction(
                                        .success(UIImage(
                                            data: result.output.data)))
                                case .failure: break
                                }
                            })
                    case .failure: break
                    }
                }
            }
            .onDidCancel {
                dismissAction(.success(nil))
            }
            .onDidFail { error in
                dismissAction(.failure(.didFail))
            }
            .ignoresSafeArea()
    }
}
