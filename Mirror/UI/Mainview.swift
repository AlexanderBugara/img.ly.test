//
//  Mainview.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import SwiftUI

struct Mainview: View {
    @State private var image: UIImage? = nil
    @State private var editimage: UIImage? = nil
    @StateObject private var viewModel: MainViewModel
    
    
    let photoEditorView: (PhotoEditorItem?, _ dissmiss: @escaping (Result<UIImage?, ImageEditorError>) -> Void) -> IamageEditorContainerView
    let editView: ([StateWithImage], _ showEditor: @escaping (StateWithImage) -> Void,
        _ close: @escaping () -> Void) -> EditCachedImagesView
    
    init(imagesWithStagesLoader: ImagesWithStatesLoading,
        image: UIImage? = nil,
        editimage: UIImage? = nil,
        photoEditorView: @escaping (PhotoEditorItem?, _: @escaping (Result<UIImage?, ImageEditorError>) -> Void) -> IamageEditorContainerView,
         editView: @escaping ([StateWithImage], _ showEditor: @escaping (StateWithImage) -> Void, _ close: @escaping () -> Void) -> EditCachedImagesView) {
        self.image = image
        self.editimage = editimage
        self._viewModel = StateObject(
            wrappedValue: MainViewModel(
                showPhotoEditor: false,
                imagesWithStagesLoader: imagesWithStagesLoader))
        
        self.photoEditorView = photoEditorView
        self.editView = editView
    }
    
    var body: some View {
        NavigationView {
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
                    viewModel.pickImage()
                }
                .padding()
            }
            .navigationTitle("Image Mirror")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showEditedCache = true
                    } label: {
                        Image(systemName: "tray.full")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showImagePicker) {
                ImagePicker(selectedImage: $image)
            }
            .sheet(isPresented: $viewModel.showPhotoEditor) {
                
                photoEditorView(viewModel.editorItem) { result in
                    switch result {
                    case let .success(img):
                        self.editimage = img
                        self.image = img
                    case .failure:
                        break
                    }
                    viewModel.dismissPhotoEditor()
                }
            }
            .onChange(of: image) { newImage in
                if newImage != nil && newImage != editimage {
                    viewModel.presentPhotoEditor(.image(newImage))
                }
            }
            .sheet(isPresented: $viewModel.showEditedCache) {
                editView(viewModel.images ?? [], { image in
                    viewModel.showEditedCache = false
                    viewModel.presentPhotoEditor(.restore(image))
                }, {
                    viewModel.showEditedCache = false
                })
            }
            .onAppear {
                viewModel.onAppear()
            }
        }
    }
}
