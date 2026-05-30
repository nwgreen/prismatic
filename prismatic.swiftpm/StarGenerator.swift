@preconcurrency import SceneKit

enum StarGenerator {

    // Bipyramid — two pyramid bases joined at the equator; produces the diamond preset.
    static func bipyramid(
        sides: Int = 6,
        radius: Float = 1.0,
        topHeight: Float = 1.6,
        bottomHeight: Float = 1.6
    ) -> SCNGeometry {
        var verts:   [SCNVector3] = []
        var indices: [Int32]      = []

        for i in 0..<sides {
            let a = 2 * Float.pi * Float(i) / Float(sides)
            verts.append(SCNVector3(radius * cos(a), 0, radius * sin(a)))
        }
        let top = Int32(sides), bot = Int32(sides + 1)
        verts.append(SCNVector3(0,  topHeight, 0))
        verts.append(SCNVector3(0, -bottomHeight, 0))

        for i in 0..<sides {
            let a = Int32(i), b = Int32((i + 1) % sides)
            indices += [a, b, top]
            indices += [b, a, bot]
        }
        return GeometryCore.buildGeometry(vertices: verts, indices: indices)
    }

    // Obelisk — tall 4-sided spire with a short pyramidal foot.
    static func obelisk(
        sides: Int = 4,
        radius: Float = 0.55,
        height: Float = 2.6,
        footHeight: Float = 0.5
    ) -> SCNGeometry {
        var verts:   [SCNVector3] = []
        var indices: [Int32]      = []

        for i in 0..<sides {
            let a = 2 * Float.pi * Float(i) / Float(sides) + Float.pi / 4
            verts.append(SCNVector3(radius * cos(a), 0, radius * sin(a)))
        }
        let apex = Int32(sides), foot = Int32(sides + 1)
        verts.append(SCNVector3(0,  height,      0))
        verts.append(SCNVector3(0, -footHeight,  0))

        for i in 0..<sides {
            let a = Int32(i), b = Int32((i + 1) % sides)
            indices += [a, b, apex]
            indices += [b, a, foot]
        }
        return GeometryCore.buildGeometry(vertices: verts, indices: indices)
    }

    // Star — alternating long/short points extruded to front/back apices.
    static func star(
        points: Int = 5,
        outerRadius: Float = 1.3,
        innerRadius: Float = 0.5,
        depth: Float = 0.45
    ) -> SCNGeometry {
        var verts:   [SCNVector3] = []
        var indices: [Int32]      = []
        let count = points * 2

        for i in 0..<count {
            let a = 2 * Float.pi * Float(i) / Float(count) + Float.pi / 2
            let r = (i % 2 == 0) ? outerRadius : innerRadius
            verts.append(SCNVector3(r * cos(a), r * sin(a), 0))
        }
        let front = Int32(count), back = Int32(count + 1)
        verts.append(SCNVector3(0, 0,  depth))
        verts.append(SCNVector3(0, 0, -depth))

        for i in 0..<count {
            let a = Int32(i), b = Int32((i + 1) % count)
            indices += [a, b, front]
            indices += [b, a, back]
        }
        return GeometryCore.buildGeometry(vertices: verts, indices: indices)
    }
}
