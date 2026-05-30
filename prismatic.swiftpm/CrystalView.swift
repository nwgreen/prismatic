import SwiftUI
@preconcurrency import SceneKit

// MARK: - Scene Builder

enum CrystalSceneController {

    // Full scene with a rotating crystal node.
    static func makeScene(shape: CrystalShape, tint: UIColor) -> SCNScene {
        let scene = makeBaseScene(tint: tint)
        let geo = geometry(for: shape)
        geo.materials = [.glass(tint: tint)]
        let node = SCNNode(geometry: geo)
        node.name = "crystal"
        node.runAction(.repeatForever(.rotateBy(x: 0, y: CGFloat.pi * 2, z: 0, duration: 12)))
        scene.rootNode.addChildNode(node)
        return scene
    }

    // Bare scene with lights, camera, and env map — no crystal node.
    // New crystal nodes added by callers should be named "crystal".
    static func makeBaseScene(tint: UIColor) -> SCNScene {
        let scene = SCNScene()
        scene.background.contents = UIColor.black
        scene.lightingEnvironment.contents = gradientEnvironment()
        scene.lightingEnvironment.intensity = 1.4
        addLight(to: scene, type: .omni, intensity: 800, position: SCNVector3(3, 4, 5))
        addLight(to: scene, type: .omni, intensity: 500, position: SCNVector3(-4, -2, -3), color: tint)
        let cam = SCNNode()
        cam.camera = SCNCamera()
        cam.camera?.fieldOfView = 38
        cam.position = SCNVector3(0, 0, 6)
        scene.rootNode.addChildNode(cam)
        return scene
    }

    // MARK: Geometry dispatch — internal so morph views can call it directly.

    static func geometry(for shape: CrystalShape) -> SCNGeometry {
        switch shape {
        case .diamond:
            return StarGenerator.bipyramid()
        case .obelisk:
            return StarGenerator.obelisk()
        case .star(let pts, let outer, let inner, let depth):
            return StarGenerator.star(points: pts, outerRadius: outer, innerRadius: inner, depth: depth)

        case .tulip:     return FlowerGenerator.tulip()
        case .peony:     return FlowerGenerator.peony()
        case .daisy:     return FlowerGenerator.daisy()
        case .sunflower: return FlowerGenerator.sunflower()
        case .lily:      return FlowerGenerator.lily()
        case .rose:      return FlowerGenerator.rose()
        case .lilypad:   return FlowerGenerator.lilypad()
        case .flower(let p, let l, let c, let n, let v):
            return FlowerGenerator.flower(petals: p, petalLength: l, cupAngle: c, layers: n, verticalOffset: v)

        case .icosahedron:  return PlatonicGenerator.icosahedron()
        case .octahedron:   return PlatonicGenerator.octahedron()
        case .dodecahedron: return PlatonicGenerator.dodecahedron()
        case .cube:         return PlatonicGenerator.cube()

        case .heart:
            return ExtrudeGenerator.heart()
        case .extrude(let outline, let depth):
            return ExtrudeGenerator.extrude(outline: outline, depth: depth)
        }
    }

    // MARK: Private helpers

    private static func addLight(
        to scene: SCNScene,
        type: SCNLight.LightType,
        intensity: CGFloat,
        position: SCNVector3,
        color: UIColor = .white
    ) {
        let node = SCNNode()
        node.light = SCNLight()
        node.light?.type = type
        node.light?.intensity = intensity
        node.light?.color = color
        node.position = position
        scene.rootNode.addChildNode(node)
    }

    private static func gradientEnvironment() -> UIImage {
        let size = CGSize(width: 256, height: 256)
        return UIGraphicsImageRenderer(size: size).image { ctx in
            let colors = [
                UIColor(white: 0.9, alpha: 1).cgColor,
                UIColor(red: 0.5, green: 0.7, blue: 0.95, alpha: 1).cgColor,
                UIColor(white: 0.05, alpha: 1).cgColor,
            ]
            let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors as CFArray,
                locations: [0, 0.5, 1]
            )!
            ctx.cgContext.drawLinearGradient(
                gradient, start: .zero,
                end: CGPoint(x: 0, y: size.height), options: []
            )
        }
    }
}

// MARK: - SwiftUI View (gallery use)

struct CrystalView: View {
    let shape: CrystalShape
    var tint: UIColor = UIColor(red: 0.4, green: 0.85, blue: 0.95, alpha: 1)

    var body: some View {
        SceneView(
            scene: CrystalSceneController.makeScene(shape: shape, tint: tint),
            options: [.allowsCameraControl]
        )
        .background(Color.black)
    }
}

#Preview {
    CrystalView(shape: .diamond)
        .ignoresSafeArea()
}
