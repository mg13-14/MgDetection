import SwiftUI

enum Theme {
    static let bgTop = Color(red: 0.04, green: 0.06, blue: 0.14)
    static let bgBottom = Color(red: 0.10, green: 0.05, blue: 0.20)

    static let accent = Color(red: 0.25, green: 0.60, blue: 1.00)
    static let accent2 = Color(red: 0.50, green: 0.35, blue: 0.98)

    static let safe = Color(red: 0.20, green: 0.85, blue: 0.55)
    static let warning = Color(red: 1.00, green: 0.70, blue: 0.20)
    static let danger = Color(red: 1.00, green: 0.35, blue: 0.42)

    static var background: LinearGradient {
        LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)
    }

    static var accentGradient: LinearGradient {
        LinearGradient(colors: [accent, accent2], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static func statusColor(_ status: ScanStatus) -> Color {
        switch status {
        case .safe: return safe
        case .warning: return warning
        case .danger: return danger
        }
    }
}

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 20
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.06))
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(Color.white.opacity(0.10), lineWidth: 1)
                    )
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 20) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}
