import SwiftUI

struct PomodoroView: View {
    private enum Phase {
        case work
        case rest
    }

    @State private var phase: Phase = .work
    @State private var remain = 25 * 60
    @State private var running = false
    @State private var rounds = 0

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var total: Int { phase == .work ? 25 * 60 : 5 * 60 }

    private var progress: Double {
        total <= 0 ? 0 : 1 - Double(remain) / Double(total)
    }

    private var timeText: String {
        String(format: "%02d:%02d", remain / 60, remain % 60)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                Text(phase == .work ? L.t("专注 25 分钟", "Focus · 25 min") : L.t("休息 5 分钟", "Break · 5 min"))
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color.gunmuSub)

                ZStack {
                    Circle()
                        .stroke(Color.gunmuPrimary.opacity(0.15), lineWidth: 14)
                    Circle()
                        .trim(from: 0, to: min(1, max(0, progress)))
                        .stroke(Color.gunmuPrimary,
                                style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    VStack(spacing: 4) {
                        Text(timeText)
                            .font(.system(size: 46, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.gunmuText)
                            .monospacedDigit()
                        Text(running ? L.t("进行中", "Running") : L.t("已暂停", "Paused"))
                            .font(.system(size: 12))
                            .foregroundStyle(Color.gunmuSub)
                    }
                }
                .frame(width: 260, height: 260)
                .padding(.vertical, 8)

                HStack(spacing: 12) {
                    Button {
                        running.toggle()
                    } label: {
                        Text(running ? L.t("暂停", "Pause") : L.t("开始", "Start"))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color.gunmuPrimary)
                            )
                    }
                    .buttonStyle(.plain)

                    Button {
                        reset()
                    } label: {
                        Text(L.t("重置", "Reset"))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.gunmuPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .strokeBorder(Color.gunmuPrimary.opacity(0.4), lineWidth: 1.2)
                            )
                    }
                    .buttonStyle(.plain)
                }

                Text(L.t("已完成 \(rounds) 个番茄", "\(rounds) pomodoros done"))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.gunmuSub)
            }
            .padding(16)
        }
        .onReceive(timer) { _ in
            guard running else { return }
            if remain > 0 {
                remain -= 1
            } else {
                advance()
            }
        }
    }

    private func advance() {
        if phase == .work {
            rounds += 1
            phase = .rest
            remain = 5 * 60
        } else {
            phase = .work
            remain = 25 * 60
        }
        running = false
    }

    private func reset() {
        running = false
        phase = .work
        remain = 25 * 60
    }
}

// MARK: - 设置

struct SettingsView: View {
    @AppStorage("gunmu.haptics") private var haptics = true
    @AppStorage("gunmu.onboarded") private var onboarded = true
    @AppStorage("gunmu.appearance") private var appearance = "system"
    @AppStorage("gunmu.lang") private var lang = "system"

    private var appearanceBinding: Binding<Appearance> {
        Binding(
            get: { Appearance(rawValue: appearance) ?? .system },
            set: { appearance = $0.rawValue }
        )
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { AppLanguage(rawValue: lang) ?? .system },
            set: { lang = $0.rawValue }
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // 头部
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        WaveMark()
                            .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .foregroundStyle(Color.gunmuPrimary)
                            .frame(width: 34, height: 18)
                        Text("Wave")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.gunmuText)
                        Text(L.t("工具箱", "Toolbox"))
                            .font(.system(size: 22, weight: .bold))
                            .foregroundStyle(Color.gunmuText)
                    }
                    Text(L.t("纯本地工具箱 · iOS 2.1 正式版", "Offline toolbox · iOS 2.1"))
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gunmuSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .gunmuGlass(corner: 20)

                // 外观
                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: L.t("外观", "Appearance"))

                    Text(L.t("主题", "Theme"))
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gunmuText)

                    Picker(L.t("主题", "Theme"), selection: appearanceBinding) {
                        ForEach(Appearance.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    Divider().opacity(0.4)

                    Toggle(L.t("震动反馈", "Haptics"), isOn: $haptics)
                        .tint(.gunmuPrimary)
                        .font(.system(size: 14))

                    Text(L.t("iOS 26 及以上会自动使用系统液态玻璃材质，旧系统使用毛玻璃。",
                             "iOS 26+ uses the system Liquid Glass material; older versions fall back to frosted glass."))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                // 语言
                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: L.t("语言", "Language"))

                    Picker(L.t("语言", "Language"), selection: languageBinding) {
                        ForEach(AppLanguage.allCases) { item in
                            Text(item.title).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(L.t("工具名称、字段名和结果都会跟着切换。", "Tool names, field labels and results all switch over."))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                // 关于
                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: L.t("关于这一版", "About this build"))
                    Text(L.t("2.1 正式版：\(Registry.all.count) 个工具全部离线，覆盖换算、文本、编码、图片、PDF、文件、iOS 开发、通用开发、设计排版、数据算法与生活娱乐。界面支持中英双语与深浅色，启动页五页介绍可重看。传感器、全盘文件遍历、音视频导出这三类受 iOS 沙盒限制仍然做不了。",
                             "2.1: \(Registry.all.count) offline tools covering converters, text, encoding, images, PDF, files, iOS dev, general dev, design, algorithms and lifestyle. Bilingual UI with light/dark themes and a five-page intro you can replay. Sensors, whole-disk scanning and AV export remain impossible on iOS."))
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gunmuText)
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                // 版本信息（独立一栏）
                VStack(alignment: .leading, spacing: 10) {
                    SectionTitle(text: L.t("版本信息", "Version"))
                    infoRow(L.t("版本", "Version"), Registry.version)
                    infoRow(L.t("构建号", "Build"), "5")
                    infoRow(L.t("工具数量", "Tools"), "\(Registry.all.count)")
                    infoRow(L.t("系统要求", "Requires"), "iOS 16.0+")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                // 重看启动介绍
                Button {
                    Haptics.tap()
                    onboarded = false
                } label: {
                    HStack {
                        Image(systemName: "sparkles")
                        Text(L.t("重看启动介绍", "Replay intro"))
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12))
                            .foregroundStyle(Color.gunmuSub)
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gunmuPrimary)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .gunmuGlass(corner: 18)
                }
                .buttonStyle(.plain)

                // 仓库
                Link(destination: URL(string: "https://github.com/Juzi-De-Juzi/Gun-Mu")!) {
                    HStack {
                        Image(systemName: "link")
                        Text(L.t("GitHub 仓库", "GitHub Repository"))
                        Spacer()
                        Image(systemName: "arrow.up.right")
                    }
                    .font(.system(size: 14))
                    .foregroundStyle(Color.gunmuPrimary)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .gunmuGlass(corner: 18)
                }
                .buttonStyle(.plain)

                Text(L.t("所有数据只存在这台设备上，卸载即删除。", "All data stays on this device and is removed on uninstall."))
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gunmuSub)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
            }
            .padding(16)
        }
        .background(GunmuBackground())
        .navigationTitle(L.t("设置", "Settings"))
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(Color.gunmuSub)
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.gunmuText)
        }
    }
}