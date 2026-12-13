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

    private var scheme: ColorScheme? {
        switch appearance {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }

    var body: some View {
        TabView {
            NavigationStack { HomeView() }
                .tabItem { Label(L.t("工具箱", "Tools"), systemImage: "square.grid.2x2") }
            NavigationStack { SettingsView() }
                .tabItem { Label(L.t("设置", "Settings"), systemImage: "gearshape") }
        }
        .tint(.gunmuPrimary)
        .preferredColorScheme(scheme)
        // 切语言时整体重建，保证所有文案即时刷新
        .id(lang)
    }
}