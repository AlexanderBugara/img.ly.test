//
//  CESDKCropView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import PhotoEditorSDK
import ImglyKit
import AVFoundation

struct PhotoEditorSwiftUIView: View {
  internal var dismissAction: (() -> Void)?

  let photo: Photo

  var body: some View {
    PhotoEditor(photo: photo)
      .onDidSave { result in
        dismissAction?()
      }
      .onDidCancel {
        dismissAction?()
      }
      .onDidFail { error in
        dismissAction?()
      }
      .ignoresSafeArea()
  }
}
