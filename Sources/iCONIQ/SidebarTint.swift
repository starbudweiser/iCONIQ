import SwiftUI
import AppKit

/// Couleurs des pictogrammes de la barre latérale : palette pastel de Socle (sombre : pastel ; sable : encre de la même couleur,
/// le pastel se distinguerait mal du fond clair).
enum SideTint {
    case blue, orange, indigo, cyan, violet, green

    var color: Color {
        let p: (CGFloat, CGFloat, CGFloat), i: (CGFloat, CGFloat, CGFloat)
        switch self {
        case .blue:   p = (0x84, 0xc2, 0xff); i = (0x04, 0x3b, 0x73)
        case .orange: p = (0xff, 0xcf, 0x84); i = (0x73, 0x48, 0x04)
        case .indigo: p = (0xae, 0xae, 0xf2); i = (0x2a, 0x29, 0x67)
        case .cyan:   p = (0x98, 0xd8, 0xe3); i = (0x16, 0x4f, 0x5a)
        case .violet: p = (0xdf, 0xac, 0xf8); i = (0x56, 0x28, 0x6d)
        case .green:  p = (0x98, 0xe8, 0xac); i = (0x16, 0x5e, 0x28)
        }
        return Color(nsColor: NSColor(name: nil) { appearance in
            let c = appearance.bestMatch(from: [.darkAqua, .aqua]) == .aqua ? i : p
            return NSColor(srgbRed: c.0 / 255, green: c.1 / 255, blue: c.2 / 255, alpha: 1)
        })
    }

    static func of(_ item: SidebarItem, micone: Bool = false) -> SideTint {
        switch item {
        case .all: return .blue
        case .starred: return .orange
        case .recent: return .indigo
        case .group: return .cyan
        case .collection: return micone ? .violet : .green
        case .portal: return .orange
        }
    }
}
