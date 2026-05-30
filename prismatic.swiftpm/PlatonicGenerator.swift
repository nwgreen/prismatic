@preconcurrency import SceneKit

enum PlatonicGenerator {

    // Icosahedron — 12 vertices, 20 equilateral-triangle faces (d20).
    static func icosahedron(radius: Float = 1.0) -> SCNGeometry {
        let phi = Float((1.0 + 5.0.squareRoot()) / 2.0)
        let len = (1 + phi * phi).squareRoot()
        let s   = radius / len

        var v: [SCNVector3] = [
            SCNVector3(-1,  phi, 0), SCNVector3( 1,  phi, 0),
            SCNVector3(-1, -phi, 0), SCNVector3( 1, -phi, 0),
            SCNVector3( 0, -1,  phi), SCNVector3( 0,  1,  phi),
            SCNVector3( 0, -1, -phi), SCNVector3( 0,  1, -phi),
            SCNVector3( phi, 0, -1), SCNVector3( phi, 0,  1),
            SCNVector3(-phi, 0, -1), SCNVector3(-phi, 0,  1),
        ]
        v = v.map { SCNVector3($0.x * s, $0.y * s, $0.z * s) }

        let f: [Int32] = [
            0,11,5,  0,5,1,   0,1,7,   0,7,10,  0,10,11,
            1,5,9,   5,11,4,  11,10,2, 10,7,6,  7,1,8,
            3,9,4,   3,4,2,   3,2,6,   3,6,8,   3,8,9,
            4,9,5,   2,4,11,  6,2,10,  8,6,7,   9,8,1,
        ]
        return GeometryCore.buildGeometry(vertices: v, indices: f)
    }

    // Octahedron — 6 vertices, 8 equilateral-triangle faces (d8).
    static func octahedron(radius: Float = 1.0) -> SCNGeometry {
        let r = radius
        let v: [SCNVector3] = [
            SCNVector3( 0,  r,  0),  // 0 top
            SCNVector3( 0, -r,  0),  // 1 bottom
            SCNVector3( r,  0,  0),  // 2 right
            SCNVector3(-r,  0,  0),  // 3 left
            SCNVector3( 0,  0,  r),  // 4 front
            SCNVector3( 0,  0, -r),  // 5 back
        ]
        let f: [Int32] = [
            0,4,2,  0,2,5,  0,5,3,  0,3,4,
            1,2,4,  1,5,2,  1,3,5,  1,4,3,
        ]
        return GeometryCore.buildGeometry(vertices: v, indices: f)
    }

    // Cube — 8 vertices, 12 triangles / 6 square faces (d6).
    static func cube(radius: Float = 1.0) -> SCNGeometry {
        let s = radius / Float(3).squareRoot()
        let v: [SCNVector3] = [
            SCNVector3(-s,-s,-s), SCNVector3(-s,-s, s),  // 0 1
            SCNVector3(-s, s,-s), SCNVector3(-s, s, s),  // 2 3
            SCNVector3( s,-s,-s), SCNVector3( s,-s, s),  // 4 5
            SCNVector3( s, s,-s), SCNVector3( s, s, s),  // 6 7
        ]
        let f: [Int32] = [
            0,2,1, 1,2,3,   // -x face
            4,5,6, 5,7,6,   // +x face
            0,1,4, 1,5,4,   // -y face
            2,6,3, 3,6,7,   // +y face
            0,4,2, 2,4,6,   // -z face
            1,3,5, 3,7,5,   // +z face
        ]
        return GeometryCore.buildGeometry(vertices: v, indices: f)
    }

    // Dodecahedron — 20 vertices, 12 pentagonal faces (d12).
    // Vertex set: cube corners (±1,±1,±1) plus three rectangles (0,±1/φ,±φ), etc.
    static func dodecahedron(radius: Float = 1.0) -> SCNGeometry {
        let phi = Float((1.0 + 5.0.squareRoot()) / 2.0)
        let b   = Float(1.0) / phi
        // All 20 vertices sit on a sphere of radius √3; normalise to requested radius.
        let s   = radius / Float(3).squareRoot()

        let v: [SCNVector3] = [
            // cube corners
            SCNVector3(-1,-1,-1)*s, SCNVector3(-1,-1, 1)*s,  //  0  1
            SCNVector3(-1, 1,-1)*s, SCNVector3(-1, 1, 1)*s,  //  2  3
            SCNVector3( 1,-1,-1)*s, SCNVector3( 1,-1, 1)*s,  //  4  5
            SCNVector3( 1, 1,-1)*s, SCNVector3( 1, 1, 1)*s,  //  6  7
            // (0, ±b, ±phi)
            SCNVector3( 0,-b,-phi)*s, SCNVector3( 0,-b, phi)*s,  //  8  9
            SCNVector3( 0, b,-phi)*s, SCNVector3( 0, b, phi)*s,  // 10 11
            // (±phi, 0, ±b)
            SCNVector3(-phi, 0,-b)*s, SCNVector3(-phi, 0, b)*s,  // 12 13
            SCNVector3( phi, 0,-b)*s, SCNVector3( phi, 0, b)*s,  // 14 15
            // (±b, ±phi, 0)
            SCNVector3(-b,-phi, 0)*s, SCNVector3(-b, phi, 0)*s,  // 16 17
            SCNVector3( b,-phi, 0)*s, SCNVector3( b, phi, 0)*s,  // 18 19
        ]

        // 12 pentagonal faces, each fan-triangulated from the first vertex.
        let f: [Int32] = [
            0,8,4,   0,4,18,  0,18,16,
            0,16,1,  0,1,13,  0,13,12,
            0,12,2,  0,2,10,  0,10,8,
            8,10,6,  8,6,14,  8,14,4,
            4,14,15, 4,15,5,  4,5,18,
            18,5,9,  18,9,1,  18,1,16,
            1,9,11,  1,11,3,  1,3,13,
            13,3,17, 13,17,2, 13,2,12,
            2,17,19, 2,19,6,  2,6,10,
            6,19,7,  6,7,15,  6,15,14,
            5,15,7,  5,7,11,  5,11,9,
            3,11,7,  3,7,19,  3,19,17,
        ]
        return GeometryCore.buildGeometry(vertices: v, indices: f)
    }
}

// Allow SCNVector3 * scalar for the dodecahedron vertex table above.
private func * (v: SCNVector3, s: Float) -> SCNVector3 {
    SCNVector3(v.x * s, v.y * s, v.z * s)
}
