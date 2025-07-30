//
//  AlertCachedView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/30/25.
//

import SwiftUI

struct AlertCachedView: View {
    @State private var showDialog = false
    @State private var userChoice: String?
    @State var viewModel: AlertCachedViewModel
    
    
    init(
        showDialog: Bool = false,
        userChoice: String? = nil,
        images: [StateWithImage]) {
            self.showDialog = showDialog
            self.userChoice = userChoice
            self.viewModel = AlertCachedViewModel(images: images)
    }
    
    let columns = [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ]

    
    var body: some View {
        ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(viewModel.images.indices, id: \.self) { index in
                            Image(uiImage: UIImage(data: viewModel.images[index].image.image) ?? UIImage())
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .clipped()
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                }
        VStack(spacing: 20) {
        }
        .confirmationDialog("Are you sure?", isPresented: $showDialog, titleVisibility: .visible) {
            Button("Confirm") {
                userChoice = "Confirmed"
            }
            Button("Cancel", role: .cancel) {
                userChoice = "Cancelled"
            }
        }.onAppear {
            print("count: \(viewModel.images.count)")
        }
    }
}
