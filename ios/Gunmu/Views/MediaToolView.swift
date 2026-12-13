import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

/// 图片 / 文件类工具的通用界面：选素材 → 填参数 → 运行 → 预览 + 保存 + 分享。
struct MediaToolView: View {
    let tool: Tool

    @State private var values: [String] = []
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var images: [UIImage] = []
    @State private var files: [URL] = []
    @State private var showFilePicker = false
    @State private var result = MediaResult()
    @State private var running = false
    @State private var copied = false

    private var isImageTool: Bool { tool.kind == .image }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                pickerCard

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
                                .frame(minHeight: 88)
                                .padding(8)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.35)))
                        } else {
                            TextField(field.label, text: binding(index))
                                .font(.system(size: 15))
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .foregroundStyle(Color.gunmuText)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                                .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.35)))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .strokeBorder(Color.gunmuPrimary.opacity(0.18), lineWidth: 1)
                                )
                        }
                    }
                }

                Button {
                    run()
                } label: {
                    HStack(spacing: 8) {
                        if running { ProgressView().tint(.white) }
                        Text(running ? L.t("处理中…", "Working…") : L.t("运行", "Run"))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.gunmuPrimary))
                }
                .buttonStyle(.plain)
                .disabled(running)

                if !result.images.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Array(result.images.enumerated()), id: \.offset) { _, img in
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 240)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    Button {
                        for img in result.images {
                            UIImageWriteToSavedPhotosAlbum(img, nil, nil, nil)
                        }
                        Haptics.tap()
                    } label: {
                        Label(L.t("保存到相册", "Save to Photos"), systemImage: "square.and.arrow.down")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(Color.gunmuPrimary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .gunmuGlass(corner: 14)
                    }
                    .buttonStyle(.plain)
                }

                if !result.files.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(result.files, id: \.self) { url in
                            ShareLink(item: url) {
                                HStack {
                                    Image(systemName: "doc.badge.arrow.up")
                                    Text(url.lastPathComponent)
                                        .lineLimit(1)
                                    Spacer()
                                    Image(systemName: "square.and.arrow.up")
                                }
                                .font(.system(size: 13))
                                .foregroundStyle(Color.gunmuPrimary)
                                .padding(12)
                                .gunmuGlass(corner: 12)
                            }
                        }
                    }
                }

                if !result.text.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(L.t("结果", "Result"))
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color.gunmuSub)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = result.text
                                copied = true
                                Haptics.tap()
                            } label: {
                                Label(copied ? L.t("已复制", "Copied") : L.t("复制", "Copy"), systemImage: copied ? "checkmark" : "doc.on.doc")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color.gunmuPrimary)
                            }
                            .buttonStyle(.plain)
                        }

                        Text(result.text)
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundStyle(Color.gunmuText)
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(14)
                    .gunmuGlass(corner: 18)
                }
            }
            .padding(16)
        }
        .background(GunmuBackground())
        .onAppear {
            if values.isEmpty { values = tool.fields.map { $0.def } }
        }
        .fileImporter(isPresented: $showFilePicker, allowedContentTypes: allowedTypes, allowsMultipleSelection: tool.maxPick > 1) { res in
            switch res {
            case .success(let urls):
                files = urls
                Haptics.tap(.light)
            case .failure:
                break
            }
        }
    }

    private var allowedTypes: [UTType] {
        if isImageTool { return [.image] }
        let id = tool.id
        if id.contains("pdf") || id.contains("ocr") { return [.pdf, .image] }
        if id == "zippeek" || id == "packageinfo" { return [.zip, .archive, UTType(filenameExtension: "ipa") ?? .data, UTType(filenameExtension: "apk") ?? .data] }
        return [.item]
    }

    private var pickerCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isImageTool ? L.t("素材（图片）", "Source images") : L.t("素材（文件）", "Source files"))
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.gunmuSub)

            if isImageTool {
                PhotosPicker(selection: $pickerItems, maxSelectionCount: max(1, tool.maxPick), matching: .images) {
                    Label(L.t("从相册选择", "Pick from Photos"), systemImage: "photo.on.rectangle")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.gunmuPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .gunmuGlass(corner: 14)
                }
                .onChange(of: pickerItems) { items in
                    loadImages(items)
                }
            } else {
                Button {
                    showFilePicker = true
                } label: {
                    Label(L.t("选择文件", "Choose files"), systemImage: "folder")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.gunmuPrimary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .gunmuGlass(corner: 14)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 14) {
                if !images.isEmpty {
                    Text(L.t("已选 \(images.count) 张", "\(images.count) images"))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(images.prefix(6).enumerated()), id: \.offset) { _, img in
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 46, height: 46)
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                            }
                        }
                    }
                }
                if !files.isEmpty {
                    Text(files.map { $0.lastPathComponent }.joined(separator: "、"))
                        .font(.system(size: 12))
                        .foregroundStyle(Color.gunmuSub)
                        .lineLimit(2)
                }
            }
        }
        .padding(14)
        .gunmuGlass(corner: 18)
    }

    private func binding(_ index: Int) -> Binding<String> {
        Binding(
            get: { index < values.count ? values[index] : "" },
            set: { newValue in
                while values.count <= index { values.append("") }
                values[index] = newValue
            }
        )
    }

    private func loadImages(_ items: [PhotosPickerItem]) {
        guard !items.isEmpty else { return }
        Task {
            var loaded: [UIImage] = []
            for item in items {
                if let data = try? await item.loadTransferable(type: Data.self), let img = UIImage(data: data) {
                    loaded.append(img)
                }
            }
            await MainActor.run {
                images = loaded
                Haptics.tap(.light)
            }
        }
    }

    private func run() {
        guard let handler = tool.mediaRun else { return }
        hideKeyboard()
        running = true
        let params = tool.fields.indices.map { i in i < values.count ? values[i] : "" }
        let pickedImages = images
        let pickedFiles = files
        DispatchQueue.global(qos: .userInitiated).async {
            var accessed: [URL] = []
            for url in pickedFiles {
                if url.startAccessingSecurityScopedResource() { accessed.append(url) }
            }
            let output = handler(params, pickedImages, pickedFiles)
            for url in accessed { url.stopAccessingSecurityScopedResource() }
            DispatchQueue.main.async {
                result = output
                running = false
                Haptics.tap()
            }
        }
    }
}