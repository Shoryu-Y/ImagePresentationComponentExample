import SwiftUI
import RealityKit

struct ImagePresentationView: View {
    var resource: ImageResource

    @State var isLoading: Bool = false
    @State var imagePresentationComponent: ImagePresentationComponent?

    @State var imageFileURL: URL?

    var body: some View {
        mainView
        .task {
            isLoading = true
            
            guard let data = UIImage(resource: resource).pngData() else {
                return
            }

            let temporaryDirectory = FileManager.default.temporaryDirectory
            let imageFileName = "\(UUID().uuidString).heic"
            let temporaryImageURL = temporaryDirectory.appendingPathComponent(imageFileName)

            do {
                try data.write(to: temporaryImageURL)
                imageFileURL = temporaryImageURL
            } catch {
                print("Failed to save image to temporary directory: \(error)")
            }
        }
        .task(id: imageFileURL) {
            defer { isLoading = false }

            guard let imageFileURL,
                  let spatial3DImage = try? await ImagePresentationComponent.Spatial3DImage(contentsOf: imageFileURL) else {
                return
            }
            try? await spatial3DImage.generate()
            self.imagePresentationComponent = ImagePresentationComponent(spatial3DImage: spatial3DImage)
        }
    }

    var mainView: some View {
        ZStack {
            RealityView { content in
                // ...
            } update: { content in
                guard let imagePresentationComponent else {
                    return
                }

                if let entity = content.entities.first {
                    content.remove(entity)
                }
                content.add(Entity(components: [imagePresentationComponent]))
            }

            if isLoading {
                ProgressView()
            }
        }
        .frame(depth: 1)
        .ornament(attachmentAnchor: .scene(.bottom)) {
            Button {
                imagePresentationComponent?.desiredViewingMode = .spatial3D
            } label: {
                HStack {
                    Image(systemName: "vision.pro")
                    Text("空間写真を作成")
                }
            }
        }
    }
}

#Preview {
    ImagePresentationView(resource: .katsudon)
}
