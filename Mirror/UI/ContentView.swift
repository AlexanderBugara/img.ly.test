//
//  ContentView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI

struct ContentView: View {
    @State private var showImagePicker = false
    @State private var image: UIImage? = nil
    @State private var editimage: UIImage? = nil
    @State private var showPhotoEditor: Bool = false
    let photoEditorView: (UIImage, _ dissmiss: @escaping (Result<UIImage?, PhotoEditorError>) -> Void) -> PhotoEditorSwiftUIView
    let imageWithStageLoader: ImageWithStageLoading
    
    var body: some View {
        VStack(spacing: 20) {
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 300)
                    .cornerRadius(10)
            } else {
                Text("No image selected")
                    .foregroundColor(.gray)
            }

            Button("Pick Image") {
                showImagePicker = true
            }
            .padding()
        }
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(selectedImage: $image)
        }
        .sheet(isPresented: $showPhotoEditor) {
            if let image = image {
                photoEditorView(image) { result in
                    switch result {
                    case let .success(img):
                        self.editimage = img
                        self.image = img
                    case let .failure(error):
                        break
                    }
                    showPhotoEditor = false
                }
            }
        }
        .onChange(of: image) { newImage in
            if newImage != nil && newImage != editimage {
                showPhotoEditor = true
            }
        }
        .onAppear {
            imageWithStageLoader.loadLatest { result in
                switch result {
                case let .success(imageWithStage):
                    
                    break
                case let .failure(error): break
                }
            }
        }
    }
}
