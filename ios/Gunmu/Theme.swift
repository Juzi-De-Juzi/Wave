import SwiftUI
import UIKit

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: alpha)
    }

    init(light: Color, dark: Color) {
        self.init(UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    static let gunmuPrimary = Color(light: Color(hex: 0x14367C), dark: Color(hex: 0x6E9BEA))
    static let gunmuText = Color(light: Color(hex: 0x14181F), dark: Color(hex: 0xF2F4F8))
    static let gunmuSub = Color(light: Color(hex: 0x6B7280), dark: Color(hex: 0x9BA3B0))
    static let gunmuBgTop = Color(light: Color(hex: 0xF4F7FF), dark: Color(hex: 0x0C0E13))
    static let gunmuBgBottom = Color(light: Color(hex: 0xE8EFFC), dark: Color(hex: 0x141924))
}

struct GunmuBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            LinearGradient(colors: [.gunmuBgTop, .gunmuBgBottom],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
            Circle()
                .fill(Color.gunmuPrimary.opacity(scheme == .dark ? 0.20 : 0.10))
                .frame(width: 380, height: 380)
                .blur(radius: 90)
                .offset(x: 120, y: -240)
            Circle()
                .fill(Color(hex: 0x7FB2FF).opacity(scheme == .dark ? 0.14 : 0.12))
                .frame(width: 320, height: 320)
                .blur(radius: 100)
                .offset(x: -140, y: 320)
        }
        .ignoresSafeArea()
    }
}

/// 普通形态：半透明材质 + 高光描边。
struct GlassCardModifier: ViewModifier {
    var corner: CGFloat = 22

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial,
                        in: RoundedRectangle(cornerRadius: corner, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .strokeBorder(
                        LinearGradient(colors: [.white.opacity(0.55), .white.opacity(0.06)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing),
                        lineWidth: 0.9)
            )
            .shadow(color: Color.black.opacity(0.10), radius: 16, x: 0, y: 8)
    }
}

extension View {
    /// iOS 26+ 用系统液态玻璃（Liquid Glass），更早的系统退回毛玻璃材质。
    @ViewBuilder
    func gunmuGlass(corner: CGFloat = 22) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self
                .glassEffect(.regular, in: RoundedRectangle(cornerRadius: corner, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .strokeBorder(.white.opacity(0.20), lineWidth: 0.8)
                )
        } else {
            self.modifier(GlassCardModifier(corner: corner))
        }
        #else
        self.modifier(GlassCardModifier(corner: corner))
        #endif
    }
}

struct SectionTitle: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Color.gunmuSub)
            .padding(.leading, 4)
    }
}

/// 震动反馈：跟着设置里的开关走，iOS 17 之前也能用。
enum Haptics {
    static func tap(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let on = UserDefaults.standard.object(forKey: "gunmu.haptics") as? Bool ?? true
        guard on else { return }
        let gen = UIImpactFeedbackGenerator(style: style)
        gen.prepare()
        gen.impactOccurred()
    }
}
