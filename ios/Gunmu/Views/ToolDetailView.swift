import SwiftUI
import UIKit
import CoreImage

struct ToolDetailView: View {
    let tool: Tool

    var body: some View {
        Group {
            switch tool.kind {
            case .form:
                FormToolView(tool: tool)
            case .qr:
                QRView(tool: tool)
            case .timer:
                PomodoroView()
            case .todo:
                TodoView()
            case .diary:
                DiaryView()
            case .image, .file:
                MediaToolView(tool: tool)
            }
        }
        .background(GunmuBackground())
        .navigationTitle(tool.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 普通表单工具

struct FormToolView: View {
    let tool: Tool

    @State private var values: [String] = []
    @State private var result = ""
    @State private var showCopied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(Array(tool.fields.indices), id: \.self) { index in
                    let field = tool.fields[index]
                    VStack(alignment: .leading, spacing: 6) {
                        Text(field.label)
                            .font(.system(size: 12))
                            .foregroundStyle(Color.gunmuSub)
                            .padding(.leading, 2)

                        if field.multiline {
                            TextEditor(text: binding(index))
                                .font(.system(size: 14, design: .monospaced))
                                .foregroundStyle(Color.gunmuText)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 104)
                                .padding(8)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.35))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color.gunmuPrimary.opacity(0.18), lineWidth: 1)
                                )
                        } else {
                            TextField(field.label, text: binding(index))
                                .font(.system(size: 15))
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .foregroundStyle(Color.gunmuText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.white.opacity(0.35))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color.gunmuPrimary.opacity(0.18), lineWidth: 1)
                                )
                        }
                    }
                }

                Button {
                    guard let run = tool.run else { return }
                    hideKeyboard()
                    result = run(values)
                    Haptics.tap()
                } label: {
                    Text(L.t("运行", "Run"))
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
                .padding(.top, 4)

                if !result.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(L.t("结果", "Result"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color.gunmuSub)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = result
                                showCopied = true
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                                    showCopied = false
                                }
                            } label: {
                                Label(showCopied ? L.t("已复制", "Copied") : L.t("复制", "Copy"),
                                      systemImage: showCopied ? "checkmark" : "doc.on.doc")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.gunmuPrimary)
                            }
                            .buttonStyle(.plain)
                        }
                        Text(result)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundStyle(Color.gunmuText)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(14)
                    .gunmuGlass(corner: 18)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 30)
        }
        .scrollDismissesKeyboard(.interactively)
        .onAppear {
            if values.isEmpty {
                values = tool.fields.map { $0.def }
            }
        }
    }

    private func binding(_ index: Int) -> Binding<String> {
        Binding(
            get: { index < values.count ? values[index] : "" },
            set: { newValue in
                if index < values.count {
                    values[index] = newValue
                } else {
                    values.append(newValue)
                }
            }
        )
    }
}

func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder),
                                    to: nil, from: nil, for: nil)
}

// MARK: - 二维码

struct QRView: View {
    let tool: Tool

    @State private var text = "https://github.com/Juzi-De-Juzi/Gun-Mu"
    @State private var image: UIImage?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(L.t("内容", "Content"))
                    .font(.system(size: 12))
                    .foregroundStyle(Color.gunmuSub)

                TextField(L.t("要生成二维码的文字或链接", "Text or link to encode"), text: $text)
                    .font(.system(size: 15))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white.opacity(0.35))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.gunmuPrimary.opacity(0.18), lineWidth: 1)
                    )

                Button {
                    hideKeyboard()
                    image = makeQR(text)
                } label: {
                    Text(L.t("生成", "Generate"))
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

                if let image {
                    VStack(spacing: 14) {
                        Image(uiImage: image)
                            .resizable()
                            .interpolation(.none)
                            .scaledToFit()
                            .frame(width: 220, height: 220)
                            .padding(16)
                            .background(RoundedRectangle(cornerRadius: 18).fill(.white))
                        Button {
                            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
                        } label: {
                            Label(L.t("保存到相册", "Save to Photos"), systemImage: "square.and.arrow.down")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.gunmuPrimary)
                        }
                        .buttonStyle(.plain)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(18)
                    .gunmuGlass(corner: 20)
                }
            }
            .padding(16)
        }
        .onAppear {
            if image == nil { image = makeQR(text) }
        }
    }

    private func makeQR(_ content: String) -> UIImage? {
        let data = Data(content.utf8)
        guard let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let scaled = output.transformed(by: CGAffineTransform(scaleX: 10, y: 10))
        let context = CIContext()
        guard let cg = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}