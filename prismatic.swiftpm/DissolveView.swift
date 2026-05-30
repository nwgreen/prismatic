import SwiftUI
@preconcurrency import SceneKit

// MARK: - Underlying SCNView with coordinator-driven dissolve animation

private struct DissolveSceneView: UIViewRepresentable {
    let shapes: [CrystalShape]
    let dissolveCount: Int   // increment from outside to fire next transition

    private static let tint = UIColor(red: 0.4, green: 0.85, blue: 0.95, alpha: 1)

    final class Coordinator: NSObject {
        var crystalNode: SCNNode?
        var shapes: [CrystalShape] = []
        var currentIndex = 0
        var lastDissolveCount = 0
        var busy = false

        func dissolveToNext() {
            guard !busy, let node = crystalNode else { return }
            busy = true
            currentIndex = (currentIndex + 1) % shapes.count
            let nextShape = shapes[currentIndex]
            let tint = DissolveSceneView.tint

            // Spin out + shrink + fade
            let out = SCNAction.group([
                SCNAction.rotateBy(x: 0.4, y: .pi * 2, z: 0.3, duration: 0.45),
                SCNAction.scale(to: 0.01, duration: 0.45),
                SCNAction.fadeOpacity(to: 0, duration: 0.4),
            ])

            node.runAction(out) {
                node.geometry = CrystalSceneController.geometry(for: nextShape)
                node.geometry?.materials = [.glass(tint: tint)]
                node.scale = SCNVector3(0.01, 0.01, 0.01)
                node.opacity = 0

                let scaleIn = SCNAction.scale(to: 1.0, duration: 0.55)
                scaleIn.timingMode = .easeOut
                let inAction = SCNAction.group([
                    scaleIn,
                    SCNAction.fadeOpacity(to: 1, duration: 0.45),
                    SCNAction.rotateBy(x: 0, y: .pi, z: 0, duration: 0.55),
                ])
                node.runAction(inAction) { [weak self] in self?.busy = false }
            }
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> SCNView {
        let tint = Self.tint
        context.coordinator.shapes = shapes

        let scnView = SCNView()
        scnView.allowsCameraControl = true

        let scene = CrystalSceneController.makeBaseScene(tint: tint)
        let geo = CrystalSceneController.geometry(for: shapes[0])
        geo.materials = [.glass(tint: tint)]
        let node = SCNNode(geometry: geo)
        node.name = "crystal"
        node.runAction(.repeatForever(.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 10)))
        scene.rootNode.addChildNode(node)
        context.coordinator.crystalNode = node
        scnView.scene = scene
        return scnView
    }

    func updateUIView(_ scnView: SCNView, context: Context) {
        context.coordinator.shapes = shapes
        if dissolveCount != context.coordinator.lastDissolveCount {
            context.coordinator.lastDissolveCount = dissolveCount
            context.coordinator.dissolveToNext()
        }
    }
}

// MARK: - View

struct DissolveView: View {
    private let shapes: [CrystalShape] = [
        .diamond, .tulip, .icosahedron, .heart, .rose, .dodecahedron, .star(points: 5, outerRadius: 1.3, innerRadius: 0.5, depth: 0.45)
    ]
    @State private var dissolveCount = 0
    @State private var currentIndex  = 0

    private var currentLabel: String {
        shapes[currentIndex % shapes.count].label
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            DissolveSceneView(shapes: shapes, dissolveCount: dissolveCount)
                .ignoresSafeArea()

            VStack(spacing: 10) {
                Text(shapes[currentIndex % shapes.count].label)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))

                Button {
                    dissolveCount += 1
                    currentIndex  += 1
                } label: {
                    Label("Next shape", systemImage: "sparkles")
                }
                .buttonStyle(.borderedProminent)
                .tint(Color(uiColor: UIColor(red: 0.3, green: 0.7, blue: 0.9, alpha: 0.85)))
            }
            .padding(.bottom, 40)
        }
        .background(Color.black)
    }
}

#Preview { DissolveView() }
