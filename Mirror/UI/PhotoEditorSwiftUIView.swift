//
//  PhotoEditorSwiftUIView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import PhotoEditorSDK
import ImglyKit

struct PhotoEditorSwiftUIView: View {
    let image: UIImage
    let imageSaveInteractor: ImageCache
    let dismissAction: ((Result<UIImage?, Error>) -> Void)
    
    var body: some View {
        PhotoEditor(photo: Photo(image: image))
            .onDidSave { result in
                imageSaveInteractor.save(
                    image: MirrorImage(data: result.output.data)
                ) { savingResult in
                    switch savingResult {
                    case .success:
                        dismissAction(
                            .success(try? UIImage.tryMake(
                                data: result.output.data)))
                    case let .failure(error): break
                    }
                }
            }
            .onDidCancel {
                dismissAction(.success(nil))
            }
            .onDidFail { error in
                dismissAction(.failure(error))
            }
            .ignoresSafeArea()
    }
}
extension UIImage {
    struct InvalidImageData: Error {}

    static func tryMake(data: Data) throws -> UIImage {
        guard let image = UIImage(data: data) else {
            throw InvalidImageData()
        }
        return image
    }
}
