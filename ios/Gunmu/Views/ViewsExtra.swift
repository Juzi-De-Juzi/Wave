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


// MARK: - 关于 / 设置

struct SettingsView: View {
    @AppStorage("gunmu.haptics") private var haptics = true
    @AppStorage("gunmu.onboarded") private var onboarded = true
    @AppStorage("gunmu.appearance") private var appearance = "system"
    @AppStorage("gunmu.lang") private var lang = "system"

    @State private var showLicenses = false
    @State private var expanded: Expanded? = nil

    private enum Expanded { case theme, language }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                brandCard

                compatibilityCard
                footNote(L.t("Wave 不联网、不登录、无广告；所有数据只存在这台设备上，卸载即删除。",
                              "Wave stays offline, no account, no ads. All data lives on this device and is removed on uninstall."))

                SectionTitle(text: L.t("偏好", "Preferences"))
                preferencesCard
                footNote(L.t("主题可跟随系统；切换语言后，工具名称、字段名与结果立即更新。",
                              "Theme follows the system; switching language updates tool names, labels and results right away."))

                licenseCard

                footerVersion
            }
            .padding(16)
        }
        .background(GunmuBackground())
        .navigationTitle(L.t("关于", "About"))
        .sheet(isPresented: $showLicenses) { LicenseSheet() }
    }

    // MARK: 品牌卡
    private var brandCard: some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.gunmuPrimary.opacity(0.14))
                    WaveMark()
                        .stroke(Color.gunmuPrimary, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .frame(width: 26, height: 12)
                }
                .frame(width: 46, height: 46)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Wave")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.gunmuText)
                    Text(L.t("工具箱", "Toolbox"))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                Spacer()
            }
            .padding(18)

            Divider().opacity(0.35)

            Link(destination: URL(string: "https://github.com/Juzi-De-Juzi/Wave")!) {
                HStack(spacing: 12) {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                        .font(.system(size: 16))
                        .foregroundStyle(Color.gunmuPrimary)
                    Text("Juzi-De-Juzi/Wave")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.gunmuPrimary)
                    Spacer()
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.gunmuSub)
                }
                .padding(18)
            }
            .buttonStyle(.plain)
        }
        .gunmuGlass(corner: 20)
    }

    // MARK: 兼容性卡
    private var compatibilityCard: some View {
        VStack(spacing: 0) {
            rowLabel(L.t("兼容性", "Compatibility"),
                     value: "iOS 16.0+",
                     showChevron: true)

            Divider().opacity(0.35)

            Button {
                Haptics.tap()
                onboarded = false
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "questionmark.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(Color.gunmuPrimary)
                    Text(L.t("安装指南", "Setup Guide"))
                        .font(.system(size: 15))
                        .foregroundStyle(Color.gunmuText)
                    Spacer()
                    chevron
                }
                .padding(18)
            }
            .buttonStyle(.plain)
        }
        .gunmuGlass(corner: 18)
    }

    // MARK: 偏好卡
    private var preferencesCard: some View {
        VStack(spacing: 0) {
            rowLabel(L.t("主题", "Theme"),
                     value: (Appearance(rawValue: appearance) ?? .system).title,
                     dropArrow: true, expanded: expanded == .theme)
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tap()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        expanded = expanded == .theme ? nil : .theme
                    }
                }

            if expanded == .theme {
                optionStack {
                    ForEach(Appearance.allCases) { item in
                        optionRow(item.title, selected: appearance == item.rawValue) {
                            appearance = item.rawValue
                            withAnimation(.easeInOut(duration: 0.18)) { expanded = nil }
                        }
                    }
                }
            }

            Divider().opacity(0.35)

            HStack {
                Text(L.t("震动反馈", "Haptics"))
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gunmuText)
                Spacer()
                Toggle("", isOn: $haptics)
                    .tint(.gunmuPrimary)
                    .labelsHidden()
            }
            .padding(18)

            Divider().opacity(0.35)

            rowLabel(L.t("语言", "Language"),
                     value: (AppLanguage(rawValue: lang) ?? .system).title,
                     dropArrow: true, expanded: expanded == .language)
                .contentShape(Rectangle())
                .onTapGesture {
                    Haptics.tap()
                    withAnimation(.easeInOut(duration: 0.22)) {
                        expanded = expanded == .language ? nil : .language
                    }
                }

            if expanded == .language {
                optionStack {
                    ForEach(AppLanguage.allCases) { item in
                        optionRow(item.title, selected: lang == item.rawValue) {
                            lang = item.rawValue
                            withAnimation(.easeInOut(duration: 0.18)) { expanded = nil }
                        }
                    }
                }
            }
        }
        .gunmuGlass(corner: 18)
    }

    // MARK: 鸣谢与许可
    private var licenseCard: some View {
        Button {
            Haptics.tap()
            showLicenses = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "book.closed")
                    .font(.system(size: 18))
                    .foregroundStyle(Color.gunmuPrimary)
                Text(L.t("鸣谢与许可", "Credits & Licenses"))
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gunmuText)
                Spacer()
                chevron
            }
            .padding(18)
        }
        .buttonStyle(.plain)
        .gunmuGlass(corner: 18)
    }

    // MARK: 底部版本信息
    private var footerVersion: some View {
        VStack(spacing: 4) {
            Text("Version \(Registry.version) (\(Registry.build))")
                .font(.system(size: 12, weight: .medium))
            Text("Developed by JZH")
            Text("© 2026 Juzi-De-Juzi")
        }
        .font(.system(size: 12))
        .foregroundStyle(Color.gunmuSub)
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 13))
            .foregroundStyle(Color.gunmuSub)
    }

    private func rowLabel(_ title: String, value: String,
                          showChevron: Bool = false,
                          dropArrow: Bool = false,
                          expanded: Bool = false) -> some View {
        HStack(spacing: 12) {
            Text(title)
                .font(.system(size: 15))
                .foregroundStyle(Color.gunmuText)
            Spacer()
            Text(value)
                .font(.system(size: 14))
                .foregroundStyle(Color.gunmuSub)
            if dropArrow {
                Image(systemName: "chevron.down")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.gunmuSub)
                    .rotationEffect(.degrees(expanded ? 180 : 0))
            }
            if showChevron { chevron }
        }
        .padding(18)
    }

    /// 行内展开的选项列表：内嵌在偏好卡内部，不弹系统浮层。
    private func optionStack<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        VStack(spacing: 0) { content() }
            .padding(.vertical, 6)
            .padding(.horizontal, 6)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.gunmuPrimary.opacity(0.07))
            )
            .padding(.horizontal, 18)
            .padding(.bottom, 12)
    }

    private func optionRow(_ title: String, selected: Bool,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "checkmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.gunmuPrimary)
                    .opacity(selected ? 1 : 0)
                Text(title)
                    .font(.system(size: 15))
                    .foregroundStyle(Color.gunmuText)
                Spacer()
            }
            .padding(.vertical, 11)
            .padding(.horizontal, 10)
        }
        .buttonStyle(.plain)
    }

    private func footNote(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(Color.gunmuSub)
            .lineSpacing(3)
            .padding(.horizontal, 6)
    }
}

// MARK: - 鸣谢与许可（弹层）

struct LicenseSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    section(L.t("应用自有内容", "First-party"),
                            L.t("应用代码、工具图标、界面配色与布局均为作者自绘，随本项目以 MIT 许可证发布。",
                                "App code, tool icons, colors and layouts are original work, released under the MIT license."))
                    section(L.t("系统框架", "System frameworks"),
                            L.t("二维码生成使用 Apple CoreImage；图片处理与滤镜使用 CoreImage、UIKit 与 AVFoundation，均为 Apple 提供的系统框架。",
                                "QR generation uses Apple CoreImage; image processing and filters use CoreImage, UIKit and AVFoundation, all Apple system frameworks."))
                    section(L.t("致谢", "Acknowledgments"),
                            L.t("感谢所有试用与反馈的用户。",
                                "Thanks to everyone who tried the build and gave feedback."))
                }
                .padding(16)
            }
            .navigationTitle(L.t("鸣谢与许可", "Credits & Licenses"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(L.t("关闭", "Close")) { dismiss() }
                }
            }
        }
    }

    private func section(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.gunmuText)
            Text(body)
                .font(.system(size: 13))
                .foregroundStyle(Color.gunmuSub)
                .lineSpacing(3)
        }
    }
}
