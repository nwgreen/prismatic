@preconcurrency import SceneKit

enum GeometryCore {
    // Duplicates vertices per triangle so each face gets its own flat normal —
    // the crisp low-poly faceted look shared by every generator.
    static func buildGeometry(vertices: [SCNVector3], indices: [Int32]) -> SCNGeometry {
        var faceVerts:   [SCNVector3] = []
        var faceNormals: [SCNVector3] = []
        var faceIndices: [Int32]      = []
        var n: Int32 = 0

        for t in stride(from: 0, to: indices.count, by: 3) {
            let v0 = vertices[Int(indices[t])]
            let v1 = vertices[Int(indices[t + 1])]
            let v2 = vertices[Int(indices[t + 2])]

            let e1 = SCNVector3(v1.x - v0.x, v1.y - v0.y, v1.z - v0.z)
            let e2 = SCNVector3(v2.x - v0.x, v2.y - v0.y, v2.z - v0.z)
            let nx = e1.y * e2.z - e1.z * e2.y
            let ny = e1.z * e2.x - e1.x * e2.z
            let nz = e1.x * e2.y - e1.y * e2.x
            let len = max(sqrt(nx * nx + ny * ny + nz * nz), 1e-5)
            let normal = SCNVector3(nx / len, ny / len, nz / len)

            faceVerts   += [v0, v1, v2]
            faceNormals += [normal, normal, normal]
            faceIndices += [n, n + 1, n + 2]
            n += 3
        }

        let vSource  = SCNGeometrySource(vertices: faceVerts)
        let nSource  = SCNGeometrySource(normals: faceNormals)
        let element  = SCNGeometryElement(indices: faceIndices, primitiveType: .triangles)
        return SCNGeometry(sources: [vSource, nSource], elements: [element])
    }
}

extension SCNMaterial {
    static func glass(tint: UIColor) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel    = .physicallyBased
        m.diffuse.contents = tint
        m.metalness.contents = 0.0
        m.roughness.contents = 0.05
        m.transparency     = 0.55
        m.transparencyMode = .dualLayer
        m.fresnelExponent  = 2.5
        m.isDoubleSided    = true
        m.blendMode        = .add
        return m
    }
}
