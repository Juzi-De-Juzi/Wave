import SwiftUI

/// Wave 的品牌笔画：一条正弦波。用作启动页与设置页的标志。
struct WaveMark: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        var p = Path()
        p.move(to: CGPoint(x: 0.02 * w, y: 0.64 * h))
        p.addCurve(to: CGPoint(x: 0.26 * w, y: 0.36 * h),
                   control1: CGPoint(x: 0.09 * w, y: 0.64 * h),
                   control2: CGPoint(x: 0.17 * w, y: 0.30 * h))
        p.addCurve(to: CGPoint(x: 0.50 * w, y: 0.64 * h),
                   control1: CGPoint(x: 0.35 * w, y: 0.42 * h),
                   control2: CGPoint(x: 0.41 * w, y: 0.70 * h))
        p.addCurve(to: CGPoint(x: 0.74 * w, y: 0.36 * h),
                   control1: CGPoint(x: 0.59 * w, y: 0.58 * h),
                   control2: CGPoint(x: 0.65 * w, y: 0.30 * h))
        p.addCurve(to: CGPoint(x: 0.98 * w, y: 0.64 * h),
                   control1: CGPoint(x: 0.83 * w, y: 0.42 * h),
                   control2: CGPoint(x: 0.91 * w, y: 0.70 * h))
        return p
    }
}

/// 启动介绍：五页，可左右滑，底部主按钮跟随进度。
struct OnboardingView: View {
    let onDone: () -> Void

    @State private var page = 0
    @State private var drift = false
    @State private var appear = false

    private struct Page {
        let icon: String
        let titleZh: String
        let titleEn: String
        let subZh: String
        let subEn: String
        let rows: [(String, String, String)]
    }

    private var pages: [Page] {
        [
            Page(icon: "wave",
                 titleZh: "Wave 工具箱",
                 titleEn: "Wave Toolbox",
                 subZh: "常用的小工具，装进一个 App",
                 subEn: "All the small tools you need, in one app",
                 rows: []),
            Page(icon: "wifi.slash",
                 titleZh: "全部离线",
                 titleEn: "Fully offline",
                 subZh: "不联网、不登录、不上传",
                 subEn: "No network, no account, no uploads",
                 rows: [("cpu", "\(Registry.all.count) 个工具全在本机计算", "\(Registry.all.count) tools, all computed on-device"),
                        ("lock.shield", "没有埋点，也不收集任何数据", "No analytics, no data collection")]),
            Page(icon: "photo.on.rectangle.angled",
                 titleZh: "图片与文件，当场出结果",
                 titleEn: "Images and files, done locally",
                 subZh: "选图、选文件，处理完直接存回来",
                 subEn: "Pick images or files, get results back instantly",
                 rows: [("square.grid.3x3", "压缩、九宫格、拼接、水印、取色", "Compress, grid, stitch, watermark, pick colors"),
                        ("doc.text", "PDF 合并拆分、转图、加水印、OCR", "PDF merge, split, render, watermark, OCR")]),
            Page(icon: "circle.lefthalf.filled",
                 titleZh: "中英双语，深色浅色",
                 titleEn: "Bilingual, light and dark",
                 subZh: "界面语言与主题都能单独切换",
                 subEn: "Switch language and theme independently",
                 rows: [("character.book.closed", "中文 / English，设置里随时换", "Chinese / English, switch anytime"),
                        ("circle.righthalf.filled", "跟随系统，也能锁定深色或浅色", "Follow the system, or lock dark / light")]),
            Page(icon: "checkmark.seal",
                 titleZh: "可以开始了",
                 titleEn: "You're all set",
                 subZh: "所有数据只存在这台设备上，卸载即删除",
                 subEn: "Everything stays on this device; deleting the app deletes it",
                 rows: [])
        ]
    }

    var body: some View {
        ZStack {
            GunmuBackground()
            blobs

            VStack(spacing: 0) {
                HStack {
                    HStack(spacing: 8) {
                        WaveMark()
                            .stroke(style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
                            .foregroundStyle(Color.gunmuPrimary)
                            .frame(width: 26, height: 14)
                        Text("Wave")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.gunmuText)
                    }
                    Spacer()
                    if page < pages.count - 1 {
                        Button {
                            Haptics.tap(.light)
                            finish()
                        } label: {
                            Text(L.t("跳过", "Skip"))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.gunmuSub)
                                .padding(.vertical, 6)
                                .padding(.horizontal, 10)
                        }
                        .buttonStyle(.plain)
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 8)

                TabView(selection: $page) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, item in
                        pageView(item, index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))

                footer
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.9)) { appear = true }
            withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) { drift = true }
        }
    }

    // MARK: - 背景光斑

    private var blobs: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [Color.gunmuPrimary.opacity(0.34), .clear],
                                     center: .center, startRadius: 4, endRadius: 220))
                .frame(width: 420, height: 420)
                .offset(x: drift ? -110 : -50, y: drift ? -250 : -200)
                .blur(radius: 18)

            Circle()
                .fill(RadialGradient(colors: [Color.cyan.opacity(0.20), .clear],
                                     center: .center, startRadius: 4, endRadius: 200))
                .frame(width: 380, height: 380)
                .offset(x: drift ? 130 : 80, y: drift ? 220 : 280)
                .blur(radius: 22)
        }
        .allowsHitTesting(false)
        .ignoresSafeArea()
    }

    // MARK: - 单页

    private func pageView(_ item: Page, index: Int) -> some View {
        VStack(spacing: 0) {
            Spacer(minLength: 10)

            ZStack {
                Circle()
                    .fill(Color.gunmuPrimary.opacity(0.10))
                    .frame(width: 168, height: 168)
                    .blur(radius: 2)
                Circle()
                    .strokeBorder(Color.gunmuPrimary.opacity(0.22), lineWidth: 1)
                    .frame(width: 168, height: 168)

                if index == 0 {
                    WaveMark()
                        .stroke(style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .foregroundStyle(Color.gunmuText)
                        .frame(width: 104, height: 56)
                        .shadow(color: Color.gunmuPrimary.opacity(0.55), radius: 14)
                } else {
                    Image(systemName: item.icon)
                        .font(.system(size: 62, weight: .light))
                        .foregroundStyle(Color.gunmuText)
                }
            }
            .scaleEffect(appear ? 1 : 0.86)
            .opacity(appear ? 1 : 0)
            .animation(.spring(response: 0.7, dampingFraction: 0.8), value: appear)
            .padding(.bottom, 34)

            Text(L.t(item.titleZh, item.titleEn))
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(Color.gunmuText)
                .multilineTextAlignment(.center)

            Text(L.t(item.subZh, item.subEn))
                .font(.system(size: 14))
                .foregroundStyle(Color.gunmuSub)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .padding(.top, 10)
                .padding(.horizontal, 30)

            if !item.rows.isEmpty {
                VStack(spacing: 10) {
                    ForEach(Array(item.rows.enumerated()), id: \.offset) { _, row in
                        HStack(spacing: 12) {
                            Image(systemName: row.0)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Color.gunmuPrimary)
                                .frame(width: 22)
                            Text(L.t(row.1, row.2))
                                .font(.system(size: 13))
                                .foregroundStyle(Color.gunmuText)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .gunmuGlass(corner: 14)
                    }
                }
                .padding(.top, 26)
                .padding(.horizontal, 26)
            }

            Spacer(minLength: 10)
        }
        .padding(.bottom, 8)
    }

    // MARK: - 底部

    private var footer: some View {
        VStack(spacing: 18) {
            HStack(spacing: 7) {
                ForEach(0..<pages.count, id: \.self) { i in
                    Capsule()
                        .fill(i == page ? Color.gunmuPrimary : Color.gunmuSub.opacity(0.28))
                        .frame(width: i == page ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: page)
                }
            }

            Button {
                Haptics.tap()
                if page < pages.count - 1 {
                    withAnimation(.easeInOut(duration: 0.32)) { page += 1 }
                } else {
                    finish()
                }
            } label: {
                Text(page < pages.count - 1 ? L.t("继续", "Continue") : L.t("开始使用", "Get started"))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.gunmuPrimary)
                    )
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 26)
        }
        .padding(.bottom, 18)
    }

    private func finish() {
        withAnimation(.easeInOut(duration: 0.35)) { onDone() }
    }
}