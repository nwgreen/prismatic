import SwiftUI
@preconcurrency import SceneKit

// SCNMorpher blends between two geometries with identical vertex count and topology.
// Both targets here are StarGenerator.bipyramid(sides: 6), so they share 36 vertices
// (12 triangles × 3 face-duplicated verts). The morpher interpolates positions and
// normals, producing sheared flat facets mid-blend.

private struct MorpherSceneView: UIViewRepresentable {
    let weight: Float
    private static let tint = UIColor(red: 0.4, green: 0.85, blue: 0.95, alpha: 1)

    func makeUIView(context: Context) -> SCNView {
        let tint = Self.tint
        let scnView = SCNView()
        scnView.allowsCameraControl = true

        let scene = CrystalSceneController.makeBaseScene(tint: tint)

        // Base geometry: classic diamond proportions
        let base   = StarGenerator.bipyramid(sides: 6, radius: 1.0, topHeight: 1.6,  bottomHeight: 1.6)
        // Morph target: same topology, very different proportions → slim spire
        let target = StarGenerator.bipyramid(sides: 6, radius: 0.35, topHeight: 3.4, bottomHeight: 0.4)
        base.materials = [.glass(tint: tint)]

        let morpher = SCNMorpher()
        morpher.targets = [target]
        morpher.setWeight(CGFloat(weight), forTargetAt: 0)

        let node = SCNNode(geometry: base)
        node.name = "crystal"
        node.morpher = morpher
        node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 12)))
        scene.rootNode.addChildNode(node)
        scnView.scene = scene
        return scnView
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        guard let node = scnView.scene?.rootNode.childNode(withName: "crystal", recursively: false) else { return }
        node.morpher?.setWeight(CGFloat(weight), forTargetAt: 0)
    }
}

// MARK: - View

struct MorpherView: View {
    @State private var weight: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            MorpherSceneView(weight: Float(weight))
                .ignoresSafeArea(edges: .top)

            VStack(spacing: 8) {
                HStack {
                    Text("Diamond")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    Slider(value: $weight).tint(.cyan)
                    Text("Spire")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                Text("SCNMorpher · same vertex topology, interpolated positions")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .background(Color.black)
        }
        .background(Color.black)
    }
}

#Preview { MorpherView() }
