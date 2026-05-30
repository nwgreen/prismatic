import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            GalleryView()
                .tabItem { Label("Gallery", systemImage: "square.grid.2x2") }

            RadialMorphView()
                .tabItem { Label("Radial", systemImage: "slider.horizontal.3") }

            DissolveView()
                .tabItem { Label("Dissolve", systemImage: "sparkles") }

            MorpherView()
                .tabItem { Label("Blend", systemImage: "arrow.left.arrow.right") }

            MetaballTab()
                .tabItem { Label("SDF", systemImage: "waveform.path") }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
