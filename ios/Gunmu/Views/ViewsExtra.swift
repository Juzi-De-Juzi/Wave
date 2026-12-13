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
                Text(phase == .work ? "专注 25 分钟" : "休息 5 分钟")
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
                        Text(running ? "进行中" : "已暂停")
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
                        Text(running ? "暂停" : "开始")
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
                        Text("重置")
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

                Text("已完成 \(rounds) 个番茄")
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

struct SettingsView: View {
    @AppStorage("gunmu.haptics") private var haptics = true

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("滚木 Gunmu")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(Color.gunmuText)
                    Text("纯本地工具箱 · iOS 版")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gunmuSub)
                    Text("版本 \(Registry.version)")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .gunmuGlass(corner: 20)

                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: "关于这一版")
                    Text("这是 iOS 的第一个测试版，先搬了 30 个纯计算与文本类工具。缓存清理、传感器、设备验机这类依赖安卓系统接口的工具没有搬过来，iOS 沙盒不允许。")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gunmuText)
                        .lineSpacing(3)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                VStack(alignment: .leading, spacing: 12) {
                    SectionTitle(text: "外观")
                    Toggle("震动反馈", isOn: $haptics)
                        .tint(.gunmuPrimary)
                        .font(.system(size: 14))
                    Text("iOS 26 及以上会自动使用系统液态玻璃材质，旧系统使用毛玻璃。")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .gunmuGlass(corner: 18)

                Link(destination: URL(string: "https://github.com/Juzi-De-Juzi/Gun-Mu")!) {
                    HStack {
                        Image(systemName: "link")
                        Text("进👗了解 / GitHub 仓库")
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

                Text("所有数据只存在这台设备上，卸载即删除。")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gunmuSub)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
            }
            .padding(16)
        }
        .background(GunmuBackground())
        .navigationTitle("设置")
    }
}