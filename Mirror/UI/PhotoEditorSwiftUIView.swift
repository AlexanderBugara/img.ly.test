//
//  PhotoEditorSwiftUIView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import PhotoEditorSDK
import ImglyKit

enum PhotoEditorError: Error {
    case unknownImageFormatError
    case didFail
}
struct PhotoEditorSwiftUIView: View {
    let image: UIImage
    let imageSaveInteractor: ImageCache
    let dismissAction: ((Result<UIImage?, PhotoEditorError>) -> Void)
    
    var body: some View {
        PhotoEditor(photo: Photo(image: image))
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
                    case .success:
                        dismissAction(
                            .success(UIImage(
                                data: result.output.data)))
                    case let .failure(error): break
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
