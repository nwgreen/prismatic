@preconcurrency import SceneKit
import simd

enum ExtrudeGenerator {

    // Extrudes a closed 2-D outline into a faceted solid.
    // Front cap at +depth/2, back cap at -depth/2, walls connecting them.
    static func extrude(outline: [SIMD2<Float>], depth: Float = 0.3) -> SCNGeometry {
        let n = outline.count
        guard n >= 3 else { return SCNGeometry() }

        var verts:   [SCNVector3] = []
        var indices: [Int32]      = []

        // Front (z = +half) then back (z = -half) vertices
        let half = depth / 2
        for p in outline { verts.append(SCNVector3(p.x, p.y,  half)) }
        for p in outline { verts.append(SCNVector3(p.x, p.y, -half)) }

        // Front cap — fan from vertex 0
        for i in 1..<(n - 1) {
            indices += [0, Int32(i), Int32(i + 1)]
        }
        // Back cap — reversed winding
        let B = Int32(n)
        for i in 1..<(n - 1) {
            indices += [B, B + Int32(i + 1), B + Int32(i)]
        }
        // Side walls
        for i in 0..<n {
            let j  = (i + 1) % n
            let f0 = Int32(i),     f1 = Int32(j)
            let b0 = Int32(n + i), b1 = Int32(n + j)
            indices += [f0, b0, f1]
            indices += [f1, b0, b1]
        }

        return GeometryCore.buildGeometry(vertices: verts, indices: indices)
    }

    // Heart outline via the classic parametric curve.
    static func heartOutline(steps: Int = 32, scale: Float = 0.065) -> [SIMD2<Float>] {
        (0..<steps).map { i in
            let t = 2 * Float.pi * Float(i) / Float(steps)
            let x =  16 * sin(t) * sin(t) * sin(t)
            let y =  13 * cos(t) - 5 * cos(2*t) - 2 * cos(3*t) - cos(4*t)
            return SIMD2<Float>(x * scale, y * scale)
        }
    }

    static func heart(depth: Float = 0.35, steps: Int = 32) -> SCNGeometry {
        extrude(outline: heartOutline(steps: steps), depth: depth)
    }
}
