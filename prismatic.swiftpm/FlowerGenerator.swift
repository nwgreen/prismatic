@preconcurrency import SceneKit

enum FlowerGenerator {

    // Parametric radial flower.
    // petals      – number of petals per layer
    // petalLength – tip radius
    // cupAngle    – degrees the petal tips are tilted upward (0 = flat, 90 = tube)
    // layers      – concentric rings of petals stacked vertically
    // verticalOffset – Y gap between layers
    static func flower(
        petals: Int   = 6,
        petalLength: Float = 1.2,
        cupAngle: Float    = 30,
        layers: Int        = 1,
        verticalOffset: Float = 0.15
    ) -> SCNGeometry {
        var verts:   [SCNVector3] = []
        var indices: [Int32]      = []

        let cup       = cupAngle * Float.pi / 180
        let innerR: Float = 0.15
        let midR          = petalLength * 0.55
        let halfW         = Float.pi / Float(petals) * 0.65
        let layerRotStep  = Float.pi / Float(petals)   // interleave successive layers

        for layer in 0..<layers {
            let yBase   = Float(layer) * verticalOffset
            let rotOff  = Float(layer) * layerRotStep
            let scale   = 1.0 - Float(layer) * 0.14

            let centerIdx = Int32(verts.count)
            verts.append(SCNVector3(0, yBase, 0))

            for p in 0..<petals {
                let base = Float.pi * 2 * Float(p) / Float(petals) + rotOff
                let vi   = Int32(verts.count)

                verts.append(radialVert(r: innerR,                angle: base - halfW * 0.4, cup: 0,        y: yBase))  // +0 innerL
                verts.append(radialVert(r: innerR,                angle: base + halfW * 0.4, cup: 0,        y: yBase))  // +1 innerR
                verts.append(radialVert(r: midR   * scale,        angle: base - halfW,        cup: cup*0.6, y: yBase))  // +2 midL
                verts.append(radialVert(r: midR   * scale,        angle: base + halfW,        cup: cup*0.6, y: yBase))  // +3 midR
                verts.append(radialVert(r: petalLength * scale,   angle: base,                cup: cup,     y: yBase))  // +4 tip

                indices += [centerIdx, vi,   vi+1]          // root
                indices += [vi,        vi+2, vi+1]          // body left
                indices += [vi+1,      vi+2, vi+3]          // body right
                indices += [vi+2,      vi+4, vi+3]          // tip
            }
        }

        return GeometryCore.buildGeometry(vertices: verts, indices: indices)
    }

    // Presets
    static func tulip()     -> SCNGeometry { flower(petals: 6,  petalLength: 1.1, cupAngle: 55, layers: 1, verticalOffset: 0) }
    static func peony()     -> SCNGeometry { flower(petals: 8,  petalLength: 0.9, cupAngle: 20, layers: 3, verticalOffset: 0.18) }
    static func daisy()     -> SCNGeometry { flower(petals: 12, petalLength: 1.3, cupAngle: 5,  layers: 1, verticalOffset: 0) }
    static func sunflower() -> SCNGeometry { flower(petals: 16, petalLength: 1.4, cupAngle: 10, layers: 2, verticalOffset: 0.1) }
    static func lily()      -> SCNGeometry { flower(petals: 6,  petalLength: 1.2, cupAngle: 40, layers: 1, verticalOffset: 0) }
    static func rose()      -> SCNGeometry { flower(petals: 5,  petalLength: 0.8, cupAngle: 30, layers: 4, verticalOffset: 0.2) }
    static func lilypad()   -> SCNGeometry { flower(petals: 20, petalLength: 1.5, cupAngle: 2,  layers: 1, verticalOffset: 0) }

    // Cup angle lifts the tip: radial distance shrinks as y grows, keeping
    // the vertex on a cone surface rather than projecting flat.
    private static func radialVert(r: Float, angle: Float, cup: Float, y: Float) -> SCNVector3 {
        SCNVector3(
            r * cos(cup) * cos(angle),
            r * sin(cup) + y,
            r * cos(cup) * sin(angle)
        )
    }
}
