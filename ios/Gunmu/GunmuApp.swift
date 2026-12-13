import SwiftUI

@main
struct GunmuApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}

struct RootView: View {
    @AppStorage("gunmu.lang") private var lang = "system"
    @AppStorage("gunmu.appearance") private var appearance = "system"
    @AppStorage("gunmu.tab") private var tab = 0
    @AppStorage("gunmu.onboarded") private var onboarded = false

    private var scheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        ZStack {
            if onboarded {
                main
                    .transition(.opacity)
            } else {
                OnboardingView {
                    withAnimation(.easeInOut(duration: 0.4)) { onboarded = true }
                }
                .transition(.opacity)
            }
        }
    }

    private var main: some View {
        TabView(selection: $tab) {
            NavigationStack {
                HomeView()
                    // 只重建页面内容，不动 TabView 本身：切语言后仍停在当前标签页
                    .id(lang)
            }
            .tabItem { Label(L.t("工具箱", "Tools"), systemImage: "square.grid.2x2") }
            .tag(0)

            NavigationStack {
                SettingsView()
                    .id(lang)
            }
            .tabItem { Label(L.t("设置", "Settings"), systemImage: "gearshape") }
            .tag(1)
        }
        .tint(.gunmuPrimary)
        .preferredColorScheme(scheme)
    }
}