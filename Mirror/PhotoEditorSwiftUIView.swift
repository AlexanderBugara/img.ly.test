//
//  PhotoEditorSwiftUIView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import PhotoEditorSDK
import ImglyKit
import AVFoundation

struct PhotoEditorSwiftUIView: View {
    let image: UIImage
    let dismissAction: ((Result<UIImage?, PhotoEditorError>) -> Void)
    
    var body: some View {
        PhotoEditor(photo: Photo(image: image))
            .onDidSave { result in
                let image = UIImage(data: result.output.data)
                dismissAction(.success(image))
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
