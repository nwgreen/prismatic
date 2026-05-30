import simd

enum CrystalShape: Sendable {
    // Pointed / radial
    case diamond
    case obelisk
    case star(points: Int, outerRadius: Float, innerRadius: Float, depth: Float)

    // Flowers
    case tulip
    case peony
    case daisy
    case sunflower
    case lily
    case rose
    case lilypad
    case flower(petals: Int, petalLength: Float, cupAngle: Float, layers: Int, verticalOffset: Float)

    // Platonic solids
    case icosahedron
    case octahedron
    case dodecahedron
    case cube

    // Extruded silhouette
    case heart
    case extrude(outline: [SIMD2<Float>], depth: Float)

    // All shapes shown in the gallery, in order.
    static let gallery: [CrystalShape] = [
        .diamond,
        .obelisk,
        .star(points: 5, outerRadius: 1.3, innerRadius: 0.5, depth: 0.45),
        .tulip,
        .peony,
        .daisy,
        .sunflower,
        .lily,
        .rose,
        .lilypad,
        .icosahedron,
        .octahedron,
        .dodecahedron,
        .cube,
        .heart,
    ]

    var label: String {
        switch self {
        case .diamond:     return "Diamond"
        case .obelisk:     return "Obelisk"
        case .star:        return "Star"
        case .tulip:       return "Tulip"
        case .peony:       return "Peony"
        case .daisy:       return "Daisy"
        case .sunflower:   return "Sunflower"
        case .lily:        return "Lily"
        case .rose:        return "Rose"
        case .lilypad:     return "Lily Pad"
        case .flower:      return "Flower"
        case .icosahedron: return "Icosahedron"
        case .octahedron:  return "Octahedron"
        case .dodecahedron:return "Dodecahedron"
        case .cube:        return "Cube"
        case .heart:       return "Heart"
        case .extrude:     return "Custom"
        }
    }
}
