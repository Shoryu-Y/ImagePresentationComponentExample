import SwiftUI

enum Destination: Hashable {
    case spacialImage(ImageResource)
}

struct ContentView: View {
    @State var path: [Destination] = []

    var body: some View {
        NavigationStack(path: $path) {
            List {
                NavigationLink(value: Destination.spacialImage(.katsudon)) {
                    Text("画像 1")
                }

                NavigationLink(value: Destination.spacialImage(.yudachi)) {
                    Text("画像 2")
                }
            }
            .padding()
            .navigationDestination(for: Destination.self) { destination in
                switch destination {
                case let .spacialImage(resource):
                    ImagePresentationView(resource: resource)
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
