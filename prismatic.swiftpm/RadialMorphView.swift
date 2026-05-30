import SwiftUI
@preconcurrency import SceneKit

// MARK: - Presets

private struct FlowerPreset {
    let name: String
    let petals: Int
    let petalLength: Float
    let cupAngle: Float
    let layers: Int
    let verticalOffset: Float

    static let all: [FlowerPreset] = [
        FlowerPreset(name: "Daisy",     petals: 12, petalLength: 1.3, cupAngle: 5,  layers: 1, verticalOffset: 0),
        FlowerPreset(name: "Lily",      petals: 6,  petalLength: 1.2, cupAngle: 40, layers: 1, verticalOffset: 0),
        FlowerPreset(name: "Tulip",     petals: 6,  petalLength: 1.1, cupAngle: 55, layers: 1, verticalOffset: 0),
        FlowerPreset(name: "Peony",     petals: 8,  petalLength: 0.9, cupAngle: 20, layers: 3, verticalOffset: 0.18),
        FlowerPreset(name: "Rose",      petals: 5,  petalLength: 0.8, cupAngle: 30, layers: 4, verticalOffset: 0.20),
        FlowerPreset(name: "Sunflower", petals: 16, petalLength: 1.4, cupAngle: 10, layers: 2, verticalOffset: 0.10),
    ]

    static func lerp(_ a: FlowerPreset, _ b: FlowerPreset, t: Float) -> SCNGeometry {
        func mix(_ x: Float, _ y: Float) -> Float { x + (y - x) * t }
        return FlowerGenerator.flower(
            petals:         max(3, Int(mix(Float(a.petals),        Float(b.petals)).rounded())),
            petalLength:    mix(a.petalLength,    b.petalLength),
            cupAngle:       mix(a.cupAngle,       b.cupAngle),
            layers:         max(1, Int(mix(Float(a.layers),        Float(b.layers)).rounded())),
            verticalOffset: mix(a.verticalOffset, b.verticalOffset)
        )
    }
}

// MARK: - Live scene view (geometry swapped without resetting camera/lights)

private struct LiveSceneView: UIViewRepresentable {
    let geometry: SCNGeometry
    private static let tint = UIColor(red: 0.4, green: 0.85, blue: 0.95, alpha: 1)

    func makeUIView(context: Context) -> SCNView {
        let tint = Self.tint
        let scnView = SCNView()
        scnView.allowsCameraControl = true

        let scene = CrystalSceneController.makeBaseScene(tint: tint)
        let node = SCNNode(geometry: geometry)
        node.name = "crystal"
        node.geometry?.materials = [.glass(tint: tint)]
        node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 12)))
        scene.rootNode.addChildNode(node)
        scnView.scene = scene
        return scnView
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        guard let node = scnView.scene?.rootNode.childNode(withName: "crystal", recursively: false) else { return }
        node.geometry = geometry
        node.geometry?.materials = [.glass(tint: Self.tint)]
    }
}

// MARK: - View

struct RadialMorphView: View {
    private let presets = FlowerPreset.all
    @State private var fromIdx = 0
    @State private var toIdx  = 2
    @State private var t: Double = 0.5

    private var blended: SCNGeometry {
        FlowerPreset.lerp(presets[fromIdx], presets[toIdx], t: Float(t))
    }

    var body: some View {
        VStack(spacing: 0) {
            LiveSceneView(geometry: blended)
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 10) {
                HStack {
                    Picker("From", selection: $fromIdx) {
                        ForEach(presets.indices, id: \.self) { Text(presets[$0].name).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)

                    Picker("To", selection: $toIdx) {
                        ForEach(presets.indices, id: \.self) { Text(presets[$0].name).tag($0) }
                    }
                    .pickerStyle(.menu)
                    .frame(maxWidth: .infinity)
                }

                Slider(value: $t).tint(.cyan)

                Text("\(presets[fromIdx].name)  →  \(presets[toIdx].name)  ·  \(Int(t * 100))%")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .background(Color.black)
        }
        .background(Color.black)
    }
}

#Preview { RadialMorphView() }
