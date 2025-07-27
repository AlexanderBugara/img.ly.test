//
//  ContentView.swift
//  Mirror
//
//  Created by Oleksandr Buhara on 7/27/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @State private var showImagePicker = false
    @State private var image: UIImage?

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
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
