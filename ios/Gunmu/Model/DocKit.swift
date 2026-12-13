import UIKit
import PDFKit
import Vision
import CryptoKit

/// PDF / 文件类工具。全部在沙盒内处理用户主动挑选的文件。
enum DocKit {

    static func tempURL(_ name: String) -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("gunmu", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.appendingPathComponent(name)
    }

    static func fileSize(_ url: URL) -> Int {
        guard let attrs = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = attrs[.size] as? NSNumber else { return 0 }
        return size.intValue
    }

    static func sizeText(_ bytes: Int) -> String {
        if bytes > 1024 * 1024 { return String(format: "%.1f MB", Double(bytes) / 1048576) }
        return "\(bytes / 1024) KB"
    }

    // MARK: - PDF

    static func imagesToPDF(_ images: [UIImage], _ p: [String]) -> MediaResult {
        guard !images.isEmpty else { return MediaResult(text: L.t("先选图片", "Pick images first")) }
        let doc = PDFDocument()
        for (i, img) in images.enumerated() {
            guard let page = PDFPage(image: img) else { continue }
            doc.insert(page, at: i)
        }
        let url = tempURL("images-\(Int(Date().timeIntervalSince1970)).pdf")
        guard doc.write(to: url) else { return MediaResult(text: L.t("生成 PDF 失败", "PDF creation failed")) }
        let size = fileSize(url)
        return MediaResult(text: L.t("已生成 \(doc.pageCount) 页 PDF，\(sizeText(size))", "\(doc.pageCount)-page PDF, \(sizeText(size))"),
                           files: [url])
    }

    static func mergePDF(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard urls.count >= 1 else { return MediaResult(text: L.t("选至少一个 PDF", "Pick at least one PDF")) }
        let out = PDFDocument()
        var index = 0
        for url in urls {
            guard let doc = PDFDocument(url: url) else { continue }
            for i in 0..<doc.pageCount {
                if let page = doc.page(at: i) {
                    out.insert(page, at: index)
                    index += 1
                }
            }
        }
        guard index > 0 else { return MediaResult(text: L.t("这些文件打不开", "Can't open these files")) }
        let target = tempURL("merged-\(Int(Date().timeIntervalSince1970)).pdf")
        guard out.write(to: target) else { return MediaResult(text: L.t("写入失败", "Write failed")) }
        return MediaResult(text: L.t("合并 \(urls.count) 个文件，共 \(index) 页", "Merged \(urls.count) files, \(index) pages"),
                           files: [target])
    }

    static func splitPDF(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let doc = PDFDocument(url: url) else { return MediaResult(text: L.t("先选一个 PDF", "Pick a PDF first")) }
        let rangeText = (p.first ?? "").replacingOccurrences(of: "－", with: "-")
        let parts = rangeText.split(separator: "-").compactMap { Int($0) }
        let start = max(1, parts.first ?? 1)
        let end = min(doc.pageCount, parts.count > 1 ? parts[1] : doc.pageCount)
        guard start <= end else { return MediaResult(text: L.t("页码范围不对，总页数 \(doc.pageCount)", "Bad range — document has \(doc.pageCount) pages")) }
        let out = PDFDocument()
        var idx = 0
        for i in (start - 1)...(end - 1) {
            if let page = doc.page(at: i) {
                out.insert(page, at: idx)
                idx += 1
            }
        }
        let target = tempURL("split-\(start)-\(end).pdf")
        guard out.write(to: target) else { return MediaResult(text: L.t("写入失败", "Write failed")) }
        return MediaResult(text: L.t("取出第 \(start)–\(end) 页，共 \(idx) 页", "Pages \(start)–\(end), \(idx) total"), files: [target])
    }

    static func organizePDF(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let doc = PDFDocument(url: url) else { return MediaResult(text: L.t("先选一个 PDF", "Pick a PDF first")) }
        let rotate = Int(Double(p.first ?? "") ?? 0)
        let drop = (p.count > 1 ? p[1] : "").split(separator: ",").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        var kept = 0
        for i in stride(from: doc.pageCount - 1, through: 0, by: -1) {
            if drop.contains(i + 1) {
                doc.removePage(at: i)
                continue
            }
            if let page = doc.page(at: i), rotate != 0 {
                page.rotation = (page.rotation + rotate) % 360
            }
            kept += 1
        }
        let target = tempURL("organized.pdf")
        guard doc.write(to: target) else { return MediaResult(text: L.t("写入失败", "Write failed")) }
        return MediaResult(text: L.t("保留 \(kept) 页，旋转 \(rotate)°", "\(kept) pages, rotated \(rotate)°"), files: [target])
    }

    static func renderPage(_ page: PDFPage, scale: CGFloat) -> UIImage {
        let bounds = page.bounds(for: .mediaBox)
        let size = CGSize(width: bounds.width * scale, height: bounds.height * scale)
        return UIGraphicsImageRenderer(size: size).image { c in
            UIColor.white.setFill()
            c.fill(CGRect(origin: .zero, size: size))
            c.cgContext.translateBy(x: 0, y: size.height)
            c.cgContext.scaleBy(x: scale, y: -scale)
            page.draw(with: .mediaBox, to: c.cgContext)
        }
    }

    static func compressPDF(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let doc = PDFDocument(url: url) else { return MediaResult(text: L.t("先选一个 PDF", "Pick a PDF first")) }
        let scale = max(0.6, min(2, Double(p.first ?? "") ?? 1.2))
        let out = PDFDocument()
        for i in 0..<doc.pageCount {
            guard let page = doc.page(at: i) else { continue }
            let image = renderPage(page, scale: CGFloat(scale))
            guard let data = image.jpegData(compressionQuality: 0.6), let small = UIImage(data: data),
                  let newPage = PDFPage(image: small) else { continue }
            out.insert(newPage, at: i)
        }
        let target = tempURL("compressed.pdf")
        guard out.write(to: target) else { return MediaResult(text: L.t("写入失败", "Write failed")) }
        let before = fileSize(url)
        let after = fileSize(target)
        return MediaResult(text: L.t("\(sizeText(before)) → \(sizeText(after))\n\(doc.pageCount) 页，渲染倍率 \(String(format: "%.1f", scale))",
                                     "\(sizeText(before)) → \(sizeText(after))\n\(doc.pageCount) pages"),
                           files: [target])
    }

    static func pdfToImages(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let doc = PDFDocument(url: url) else { return MediaResult(text: L.t("先选一个 PDF", "Pick a PDF first")) }
        let scale = max(1, min(3, Double(p.first ?? "") ?? 2))
        var files: [URL] = []
        for i in 0..<min(doc.pageCount, 20) {
            guard let page = doc.page(at: i) else { continue }
            let image = renderPage(page, scale: CGFloat(scale))
            guard let data = image.pngData() else { continue }
            let target = tempURL("page-\(i + 1).png")
            try? data.write(to: target)
            files.append(target)
        }
        return MediaResult(text: L.t("导出 \(files.count) 张 PNG，\(Int(scale))× 倍率", "Exported \(files.count) PNGs at \(Int(scale))×"), files: files)
    }

    static func watermarkPDF(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let doc = PDFDocument(url: url) else { return MediaResult(text: L.t("先选一个 PDF", "Pick a PDF first")) }
        let text = p.first?.isEmpty == false ? p[0] : "Gunmu"
        let out = PDFDocument()
        for i in 0..<doc.pageCount {
            guard let page = doc.page(at: i) else { continue }
            let image = renderPage(page, scale: 1.5)
            let stamped = UIGraphicsImageRenderer(size: image.size).image { c in
                image.draw(at: .zero)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: UIFont.systemFont(ofSize: max(24, image.size.width / 14), weight: .bold),
                    .foregroundColor: UIColor.systemRed.withAlphaComponent(0.28)
                ]
                let str = NSAttributedString(string: text, attributes: attrs)
                let size = str.size()
                c.cgContext.translateBy(x: image.size.width / 2, y: image.size.height / 2)
                c.cgContext.rotate(by: -CGFloat.pi / 6)
                str.draw(at: CGPoint(x: -size.width / 2, y: -size.height / 2))
            }
            if let data = stamped.jpegData(compressionQuality: 0.8), let img = UIImage(data: data), let newPage = PDFPage(image: img) {
                out.insert(newPage, at: i)
            }
        }
        let target = tempURL("watermarked.pdf")
        guard out.write(to: target) else { return MediaResult(text: L.t("写入失败", "Write failed")) }
        return MediaResult(text: L.t("已给 \(out.pageCount) 页加水印「\(text)」", "Watermarked \(out.pageCount) pages"), files: [target])
    }

    static func ocr(_ images: [UIImage], _ urls: [URL], _ p: [String]) -> MediaResult {
        var pages: [UIImage] = images
        if let url = urls.first {
            if url.pathExtension.lowercased() == "pdf", let doc = PDFDocument(url: url) {
                for i in 0..<min(doc.pageCount, 10) {
                    if let page = doc.page(at: i) { pages.append(renderPage(page, scale: 2)) }
                }
            } else if let data = try? Data(contentsOf: url), let img = UIImage(data: data) {
                pages.append(img)
            }
        }
        guard !pages.isEmpty else { return MediaResult(text: L.t("先选图片或 PDF", "Pick an image or PDF")) }
        var text = ""
        for page in pages {
            guard let cg = page.cgImage else { continue }
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["zh-Hans", "en-US"]
            let handler = VNImageRequestHandler(cgImage: cg, options: [:])
            try? handler.perform([request])
            let lines = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
            text += lines.joined(separator: "\n") + "\n\n"
        }
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return MediaResult(text: trimmed.isEmpty ? L.t("没识别出文字", "No text found") : trimmed)
    }

    static func scanClean(_ images: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = images.first else { return MediaResult(text: L.t("先选图片", "Pick an image")) }
        guard let ci = CIImage(image: img) else { return MediaResult(text: L.t("处理失败", "Failed")) }
        let mono = CIFilter.colorControls()
        mono.inputImage = ci
        mono.saturation = 0
        mono.contrast = 1.35
        mono.brightness = 0.06
        guard let out = mono.outputImage, let cg = ImageKit.ctx.createCGImage(out, from: out.extent) else {
            return MediaResult(text: L.t("处理失败", "Failed"))
        }
        return MediaResult(text: L.t("已去灰底、增强对比，适合扫描件", "Deskewed contrast for scans"), images: [UIImage(cgImage: cg)])
    }

    // MARK: - 文件

    static func hashFile(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first else { return MediaResult(text: L.t("先选一个文件", "Pick a file")) }
        guard let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("读取失败", "Read failed")) }
        let sha = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
        let md5 = Insecure.MD5.hash(data: data).map { String(format: "%02x", $0) }.joined()
        return MediaResult(text: L.t("\(url.lastPathComponent)\n\(sizeText(data.count))\nSHA256：\(sha)\nMD5：\(md5)",
                                     "\(url.lastPathComponent)\n\(sizeText(data.count))\nSHA256 \(sha)\nMD5 \(md5)"))
    }

    struct ZipEntry {
        var name: String
        var size: Int
        var compressed: Int
    }

    static func zipEntries(_ data: Data) -> [ZipEntry] {
        let bytes = [UInt8](data)
        guard bytes.count > 22 else { return [] }
        var eocd = -1
        var i = bytes.count - 22
        while i >= 0 {
            if bytes[i] == 0x50, bytes[i + 1] == 0x4B, bytes[i + 2] == 0x05, bytes[i + 3] == 0x06 {
                eocd = i
                break
            }
            i -= 1
        }
        guard eocd >= 0 else { return [] }
        func u16(_ o: Int) -> Int { Int(bytes[o]) | Int(bytes[o + 1]) << 8 }
        func u32(_ o: Int) -> Int { Int(bytes[o]) | Int(bytes[o + 1]) << 8 | Int(bytes[o + 2]) << 16 | Int(bytes[o + 3]) << 24 }
        let count = u16(eocd + 10)
        var offset = u32(eocd + 16)
        var out: [ZipEntry] = []
        for _ in 0..<count {
            guard offset + 46 < bytes.count,
                  bytes[offset] == 0x50, bytes[offset + 1] == 0x4B, bytes[offset + 2] == 0x01, bytes[offset + 3] == 0x02 else { break }
            let nameLen = u16(offset + 28)
            let extraLen = u16(offset + 30)
            let commentLen = u16(offset + 32)
            let compressed = u32(offset + 20)
            let size = u32(offset + 24)
            let nameStart = offset + 46
            if nameStart + nameLen <= bytes.count {
                let name = String(bytes: bytes[nameStart..<(nameStart + nameLen)], encoding: .utf8) ?? "?"
                out.append(ZipEntry(name: name, size: size, compressed: compressed))
            }
            offset = nameStart + nameLen + extraLen + commentLen
        }
        return out
    }

    static func zipPeek(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("先选一个 zip/ipa/apk", "Pick a zip/ipa/apk")) }
        let entries = zipEntries(data)
        guard !entries.isEmpty else { return MediaResult(text: L.t("不是可识别的 zip 结构", "Not a recognizable zip")) }
        let total = entries.reduce(0) { $0 + $1.size }
        var lines = [L.t("\(entries.count) 个文件，解压后约 \(sizeText(total))", "\(entries.count) files, ~\(sizeText(total)) unpacked")]
        for e in entries.prefix(60) { lines.append("\(sizeText(e.size))  \(e.name)") }
        if entries.count > 60 { lines.append(L.t("…还有 \(entries.count - 60) 个", "…\(entries.count - 60) more")) }
        return MediaResult(text: lines.joined(separator: "\n"))
    }

    static func crc32(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 { crc = (crc & 1) == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1 }
        }
        return crc ^ 0xFFFFFFFF
    }

    static func zipPack(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard !urls.isEmpty else { return MediaResult(text: L.t("先选几个文件", "Pick some files")) }
        var body = Data()
        var central = Data()
        var offset = 0
        func le16(_ v: Int) -> Data { Data([UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF)]) }
        func le32(_ v: Int) -> Data { Data([UInt8(v & 0xFF), UInt8((v >> 8) & 0xFF), UInt8((v >> 16) & 0xFF), UInt8((v >> 24) & 0xFF)]) }
        for url in urls {
            guard let data = try? Data(contentsOf: url) else { continue }
            let nameData = Data(url.lastPathComponent.utf8)
            let crc = crc32(data)
            var local = Data()
            local.append(contentsOf: [0x50, 0x4B, 0x03, 0x04])
            local.append(le16(10)); local.append(le16(0)); local.append(le16(0))
            local.append(le16(0)); local.append(le16(0))
            local.append(le32(Int(crc))); local.append(le32(data.count)); local.append(le32(data.count))
            local.append(le16(nameData.count)); local.append(le16(0))
            local.append(nameData)
            local.append(data)
            body.append(local)

            var entry = Data()
            entry.append(contentsOf: [0x50, 0x4B, 0x01, 0x02])
            entry.append(le16(10)); entry.append(le16(0)); entry.append(le16(0)); entry.append(le16(0)); entry.append(le16(0))
            entry.append(le32(Int(crc))); entry.append(le32(data.count)); entry.append(le32(data.count))
            entry.append(le16(nameData.count)); entry.append(le16(0)); entry.append(le16(0))
            entry.append(le16(0)); entry.append(le16(0)); entry.append(le32(0))
            entry.append(le32(offset))
            entry.append(nameData)
            central.append(entry)
            offset += local.count
        }
        var end = Data()
        end.append(contentsOf: [0x50, 0x4B, 0x05, 0x06])
        end.append(le16(0)); end.append(le16(0))
        end.append(le16(urls.count)); end.append(le16(urls.count))
        end.append(le32(central.count)); end.append(le32(body.count))
        end.append(le16(0))
        let zip = body + central + end
        let target = tempURL("pack-\(Int(Date().timeIntervalSince1970)).zip")
        do { try zip.write(to: target) } catch { return MediaResult(text: L.t("打包失败", "Pack failed")) }
        return MediaResult(text: L.t("已打包 \(urls.count) 个文件，\(sizeText(zip.count))\n（store 模式，不压缩，iPhone 上省电最快）",
                                     "Packed \(urls.count) files, \(sizeText(zip.count))"), files: [target])
    }

    static func decoding(_ data: Data, gbk: Bool = false) -> String? {
        if !gbk, let s = String(data: data, encoding: .utf8) { return s }
        let enc = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
        return String(data: data, encoding: String.Encoding(rawValue: enc))
    }

    static func encodingDetect(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("先选一个文本文件", "Pick a text file")) }
        let head = data.prefix(2048)
        var lines: [String] = []
        if head.starts(with: [0xEF, 0xBB, 0xBF]) { lines.append(L.t("检测到 UTF-8 BOM", "UTF-8 BOM found")) }
        if head.starts(with: [0xFF, 0xFE]) { lines.append(L.t("检测到 UTF-16 LE BOM", "UTF-16 LE BOM")) }
        if String(data: head, encoding: .utf8) != nil { lines.append(L.t("UTF-8 解码 ✓", "UTF-8 ✓")) } else { lines.append(L.t("不是合法 UTF-8", "Not valid UTF-8")) }
        if let gbk = decoding(data, gbk: true) { lines.append(L.t("GB18030 可解码，前 40 字：\(String(gbk.prefix(40)))", "GB18030 decodes: \(String(gbk.prefix(40)))")) }
        lines.append(L.t("大小 \(sizeText(data.count))", "Size \(sizeText(data.count))"))
        return MediaResult(text: lines.joined(separator: "\n"))
    }

    static func encodingConvert(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("先选一个文本文件", "Pick a text file")) }
        guard let text = decoding(data) ?? decoding(data, gbk: true) else { return MediaResult(text: L.t("两种编码都解不开", "Can't decode")) }
        let target = (p.first ?? "utf8").lowercased()
        let out = tempURL("converted.\(target.contains("gb") ? "gbk" : "txt")")
        if target.contains("gb") {
            let enc = CFStringConvertEncodingToNSStringEncoding(CFStringEncoding(CFStringEncodings.GB_18030_2000.rawValue))
            guard let data = text.data(using: String.Encoding(rawValue: enc)) else { return MediaResult(text: L.t("转 GBK 失败", "GBK conversion failed")) }
            try? data.write(to: out)
        } else {
            try? Data(text.utf8).write(to: out)
        }
        return MediaResult(text: L.t("已转 \(target.contains("gb") ? "GB18030" : "UTF-8")，\(text.count) 字", "Converted, \(text.count) chars"), files: [out])
    }

    static func csvView(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url), let text = decoding(data, gbk: true) else {
            return MediaResult(text: L.t("先选一个 CSV", "Pick a CSV"))
        }
        let rows = text.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard let head = rows.first else { return MediaResult(text: L.t("空文件", "Empty file")) }
        let cols = head.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        var out = [L.t("\(rows.count - 1) 行 × \(cols.count) 列", "\(rows.count - 1) rows × \(cols.count) columns"),
                   L.t("列：\(cols.joined(separator: " | "))", "Columns: \(cols.joined(separator: " | "))")]
        for (i, col) in cols.enumerated() {
            var numbers: [Double] = []
            var empties = 0
            for row in rows.dropFirst() {
                let cells = row.split(separator: ",", omittingEmptySubsequences: false)
                guard i < cells.count else { empties += 1; continue }
                let v = cells[i].trimmingCharacters(in: .whitespaces)
                if v.isEmpty { empties += 1 }
                else if let d = Double(v) { numbers.append(d) }
            }
            if numbers.isEmpty {
                out.append(L.t("\(col)：文本列，空 \(empties)", "\(col): text, \(empties) empty"))
            } else {
                let sum = numbers.reduce(0, +)
                out.append(L.t("\(col)：数值 \(numbers.count) 个，合计 \(Engines.fmt(sum))，均 \(Engines.fmt(sum / Double(numbers.count)))，空 \(empties)",
                               "\(col): \(numbers.count) numbers, sum \(Engines.fmt(sum))"))
            }
        }
        return MediaResult(text: out.joined(separator: "\n"))
    }

    static func plistView(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("先选一个 plist", "Pick a plist")) }
        guard let obj = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil) else {
            return MediaResult(text: L.t("不是合法 plist", "Not a valid plist"))
        }
        guard let json = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
              let text = String(data: json, encoding: .utf8) else {
            return MediaResult(text: L.t("转 JSON 失败", "JSON conversion failed"))
        }
        return MediaResult(text: String(text.prefix(4000)))
    }

    static func packageInfo(_ urls: [URL], _ p: [String]) -> MediaResult {
        guard let url = urls.first, let data = try? Data(contentsOf: url) else { return MediaResult(text: L.t("先选一个 ipa / apk", "Pick an ipa / apk")) }
        let entries = zipEntries(data)
        guard !entries.isEmpty else { return MediaResult(text: L.t("不是可识别的包", "Not a recognizable package")) }
        let isIPA = entries.contains { $0.name.hasPrefix("Payload/") }
        let isAPK = entries.contains { $0.name == "AndroidManifest.xml" }
        var lines = [L.t("类型：\(isIPA ? "IPA（iOS）" : isAPK ? "APK（Android）" : "ZIP")", "Type: \(isIPA ? "IPA" : isAPK ? "APK" : "ZIP")"),
                     L.t("文件数 \(entries.count)，总大小 \(sizeText(data.count))", "\(entries.count) files, \(sizeText(data.count))")]
        let info = entries.filter { $0.name.hasSuffix("Info.plist") && $0.name.contains(".app/") }
        for i in info.prefix(3) {
            lines.append(L.t("Info.plist：\(i.name)（\(sizeText(i.size))）", "Info.plist: \(i.name)"))
        }
        let assets = entries.filter { $0.name.contains("Assets.car") || $0.name.contains(".storyboardc") }
        if !assets.isEmpty { lines.append(L.t("资源：\(assets.count) 个（Assets.car / storyboard）", "Assets: \(assets.count)")) }
        lines.append(L.t("提示：只读了目录结构，没有解压内容", "Directory listing only — nothing extracted"))
        return MediaResult(text: lines.joined(separator: "\n"))
    }
}