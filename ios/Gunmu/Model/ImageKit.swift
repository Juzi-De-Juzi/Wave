import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import ImageIO

/// 图片类工具的统一处理管线：UIImage 进，图片 / 文字出。
struct MediaResult {
    var text: String = ""
    var images: [UIImage] = []
    var files: [URL] = []
}

enum ImageKit {

    static let ctx = CIContext()

    // MARK: - 基础

    static func ci(_ image: UIImage) -> CIImage? { CIImage(image: image) }

    static func ui(_ ci: CIImage) -> UIImage? {
        guard let cg = ctx.createCGImage(ci, from: ci.extent) else { return nil }
        return UIImage(cgImage: cg, scale: 1, orientation: .up)
    }

    static func draw(_ size: CGSize, _ body: (CGContext) -> Void) -> UIImage? {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { c in body(c.cgContext) }
    }

    static func hex(_ c: UIColor) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }

    static func color(_ hex: String) -> UIColor {
        let s = hex.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        guard s.count >= 6, let v = UInt32(s.prefix(6), radix: 16) else { return .systemBlue }
        return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255,
                       green: CGFloat((v >> 8) & 0xFF) / 255,
                       blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }


    static func pixel(_ img: UIImage, _ x: Double, _ y: Double) -> (UInt8, UInt8, UInt8)? {
        guard let cg = img.cgImage else { return nil }
        var pixel = [UInt8](repeating: 0, count: 4)
        let ok: Bool = pixel.withUnsafeMutableBytes { buf -> Bool in
            guard let ctx = CGContext(data: buf.baseAddress, width: 1, height: 1, bitsPerComponent: 8,
                                      bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            let px = CGFloat(cg.width) * CGFloat(min(max(x, 0), 0.999))
            let py = CGFloat(cg.height) * CGFloat(min(max(y, 0), 0.999))
            ctx.draw(cg, in: CGRect(x: -px, y: -(CGFloat(cg.height) - 1 - py),
                                    width: CGFloat(cg.width), height: CGFloat(cg.height)))
            return true
        }
        guard ok else { return nil }
        return (pixel[0], pixel[1], pixel[2])
    }

    static func sizeText(_ image: UIImage) -> String {
        "\(Int(image.size.width * image.scale))×\(Int(image.size.height * image.scale))"
    }

    static func one(_ image: UIImage?) -> [UIImage] { one(image) }

    static func jpegSize(_ image: UIImage, _ quality: CGFloat) -> Int {
        (image.jpegData(compressionQuality: quality) ?? Data()).count
    }

    // MARK: - 20 个图片工具

    static func compress(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let targetKB = Double(p.first ?? "") ?? 300
        var quality: CGFloat = 0.8
        var data = img.jpegData(compressionQuality: quality) ?? Data()
        var guardCount = 0
        while Double(data.count) / 1024 > targetKB && quality > 0.05 && guardCount < 12 {
            quality -= 0.08
            data = img.jpegData(compressionQuality: quality) ?? Data()
            guardCount += 1
        }
        let original = img.jpegData(compressionQuality: 1)?.count ?? 1
        let out = UIImage(data: data) ?? img
        let text = L.t("原图 \(sizeText(img))，约 \(original / 1024) KB\n压缩后 \(data.count / 1024) KB，质量 \(Int(quality * 100))%\n体积降到 \(Int(Double(data.count) / Double(original) * 100))%",
                       "Original \(sizeText(img)) ~\(original / 1024) KB\nCompressed \(data.count / 1024) KB at q\(Int(quality * 100))%\n\(Int(Double(data.count) / Double(original) * 100))% of original")
        return MediaResult(text: text, images: [out])
    }

    static func resize(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let longEdge = max(32, Double(p.first ?? "") ?? 1280)
        let w = img.size.width, h = img.size.height
        let scale = min(1, longEdge / max(w, h))
        let newSize = CGSize(width: max(1, w * scale), height: max(1, h * scale))
        let out = draw(newSize) { _ in img.draw(in: CGRect(origin: .zero, size: newSize)) } ?? img
        return MediaResult(text: L.t("\(sizeText(img)) → \(sizeText(out))\n长边 \(Int(longEdge)) px",
                                     "\(sizeText(img)) → \(sizeText(out))\nLong edge \(Int(longEdge)) px"),
                           images: [out])
    }

    static func slice(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let count = Int(Double(p.first ?? "") ?? 3) == 2 ? 2 : 3
        let cell = CGSize(width: img.size.width / CGFloat(count), height: img.size.height / CGFloat(count))
        var out: [UIImage] = []
        for row in 0..<count {
            for col in 0..<count {
                let rect = CGRect(x: CGFloat(col) * cell.width, y: CGFloat(row) * cell.height, width: cell.width, height: cell.height)
                guard let cg = img.cgImage?.cropping(to: rect.applying(CGAffineTransform(scaleX: img.scale, y: img.scale))) else { continue }
                out.append(UIImage(cgImage: cg, scale: img.scale, orientation: .up))
            }
        }
        return MediaResult(text: L.t("按 \(count)×\(count) 切成 \(out.count) 张，每张 \(Int(cell.width))×\(Int(cell.height))",
                                     "Sliced \(count)×\(count) → \(out.count) tiles"), images: out)
    }

    static func stitch(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard input.count >= 2 else { return MediaResult(text: L.t("选两张以上图片", "Pick two or more images")) }
        let gap = CGFloat(Double(p.first ?? "") ?? 0)
        let width = input.map { $0.size.width }.max() ?? 0
        let heights = input.map { $0.size.height * (width / max($0.size.width, 1)) }
        let total = heights.reduce(0, +) + gap * CGFloat(input.count - 1)
        let out = draw(CGSize(width: width, height: total)) { _ in
            var y: CGFloat = 0
            for (i, img) in input.enumerated() {
                let h = heights[i]
                UIColor.white.setFill()
                UIRectFill(CGRect(x: 0, y: y, width: width, height: h))
                img.draw(in: CGRect(x: 0, y: y, width: width, height: h))
                y += h + gap
            }
        }
        return MediaResult(text: L.t("拼接 \(input.count) 张，输出 \(Int(width))×\(Int(total))", "Stitched \(input.count) images → \(Int(width))×\(Int(total))"),
                           images: one(out))
    }

    static func watermark(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let text = p.first?.isEmpty == false ? p[0] : "Gunmu"
        let opacity = max(0.05, min(1, Double(p.count > 1 ? p[1] : "") ?? 0.5))
        let position = (p.count > 2 ? p[2] : "右下")
        let fontSize = max(14, img.size.width / 18)
        let out = draw(img.size) { _ in
            img.draw(in: CGRect(origin: .zero, size: img.size))
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: fontSize, weight: .semibold),
                .foregroundColor: UIColor.white.withAlphaComponent(opacity)
            ]
            let str = NSAttributedString(string: text, attributes: attrs)
            let size = str.size()
            var point = CGPoint(x: img.size.width - size.width - 24, y: img.size.height - size.height - 24)
            if position.contains("左") { point.x = 24 }
            if position.contains("上") { point.y = 24 }
            if position.contains("中") { point = CGPoint(x: (img.size.width - size.width) / 2, y: (img.size.height - size.height) / 2) }
            str.draw(at: point)
        }
        return MediaResult(text: L.t("水印「\(text)」，透明度 \(Int(opacity * 100))%", "Watermark \"\(text)\" at \(Int(opacity * 100))%"),
                           images: one(out))
    }

    static func crop(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let ratioText = p.first?.isEmpty == false ? p[0] : "1:1"
        let parts = ratioText.split(separator: ":").compactMap { Double($0) }
        let r = parts.count == 2 ? parts[0] / max(parts[1], 0.01) : 1
        let w = img.size.width, h = img.size.height
        var rect: CGRect
        if w / h > r {
            let newW = h * r
            rect = CGRect(x: (w - newW) / 2, y: 0, width: newW, height: h)
        } else {
            let newH = w / r
            rect = CGRect(x: 0, y: (h - newH) / 2, width: w, height: newH)
        }
        rect = rect.applying(CGAffineTransform(scaleX: img.scale, y: img.scale))
        guard let cg = img.cgImage?.cropping(to: rect) else { return MediaResult(text: L.t("裁剪失败", "Crop failed")) }
        let out = UIImage(cgImage: cg, scale: img.scale, orientation: .up)
        return MediaResult(text: L.t("按 \(ratioText) 居中裁剪\n\(sizeText(img)) → \(sizeText(out))", "Cropped to \(ratioText)\n\(sizeText(img)) → \(sizeText(out))"),
                           images: [out])
    }

    static func rotate(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let deg = Int(Double(p.first ?? "") ?? 90)
        let flip = p.count > 1 ? p[1] : "无"
        let radians = CGFloat(deg) * .pi / 180
        let w = img.size.width, h = img.size.height
        let newSize = (deg % 180 == 0) ? CGSize(width: w, height: h) : CGSize(width: h, height: w)
        let out = draw(newSize) { c in
            let context = c
            context.translateBy(x: newSize.width / 2, y: newSize.height / 2)
            context.rotate(by: radians)
            if flip.contains("水平") || flip.lowercased().contains("h") { context.scaleBy(x: -1, y: 1) }
            if flip.contains("垂直") || flip.lowercased().contains("v") { context.scaleBy(x: 1, y: -1) }
            img.draw(in: CGRect(x: -w / 2, y: -h / 2, width: w, height: h))
        }
        return MediaResult(text: L.t("旋转 \(deg)°\(flip == "无" ? "" : "，翻转：\(flip)")", "Rotated \(deg)°"),
                           images: one(out))
    }

    static func format(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let target = (p.first?.lowercased() ?? "png")
        if target.contains("png") {
            guard let data = img.pngData(), let out = UIImage(data: data) else { return MediaResult(text: L.t("转 PNG 失败", "PNG conversion failed")) }
            return MediaResult(text: L.t("已转 PNG，\(data.count / 1024) KB\n\(sizeText(img))", "Converted to PNG, \(data.count / 1024) KB"), images: [out])
        }
        let q = CGFloat(min(1, max(0.1, Double(p.count > 1 ? p[1] : "") ?? 0.9)))
        guard let data = img.jpegData(compressionQuality: q), let out = UIImage(data: data) else {
            return MediaResult(text: L.t("转 JPEG 失败", "JPEG conversion failed"))
        }
        return MediaResult(text: L.t("已转 JPEG（\(Int(q * 100))%），\(data.count / 1024) KB", "Converted to JPEG q\(Int(q * 100)), \(data.count / 1024) KB"), images: [out])
    }

    static func exif(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first, let data = img.jpegData(compressionQuality: 1),
              let src = CGImageSourceCreateWithData(data as CFData, nil),
              let props = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [CFString: Any] else {
            return MediaResult(text: L.t("读不到元数据", "No metadata"))
        }
        var lines = [L.t("尺寸 \(sizeText(img))", "Size \(sizeText(img))")]
        if let tiff = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any] {
            if let make = tiff[kCGImagePropertyTIFFMake] { lines.append(L.t("设备 \(make)", "Device \(make)")) }
            if let model = tiff[kCGImagePropertyTIFFModel] { lines.append(L.t("机型 \(model)", "Model \(model)")) }
        }
        if let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any] {
            if let f = exif[kCGImagePropertyExifFNumber] { lines.append(L.t("光圈 f/\(f)", "Aperture f/\(f)")) }
            if let iso = exif[kCGImagePropertyExifISOSpeedRatings] { lines.append(L.t("ISO \(iso)", "ISO \(iso)")) }
            if let t = exif[kCGImagePropertyExifExposureTime] { lines.append(L.t("快门 \(t)", "Shutter \(t)")) }
        }
        if let gps = props[kCGImagePropertyGPSDictionary] as? [CFString: Any] {
            lines.append(L.t("⚠️ 含 GPS：\(gps[kCGImagePropertyGPSLatitude] ?? ""), \(gps[kCGImagePropertyGPSLongitude] ?? "")",
                             "⚠️ GPS: \(gps[kCGImagePropertyGPSLatitude] ?? ""), \(gps[kCGImagePropertyGPSLongitude] ?? "")"))
        } else {
            lines.append(L.t("不含 GPS 信息", "No GPS data"))
        }
        return MediaResult(text: lines.joined(separator: "\n"))
    }

    static func strip(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let flat = draw(img.size) { _ in img.draw(in: CGRect(origin: .zero, size: img.size)) }
        guard let out = flat, let data = out.jpegData(compressionQuality: 0.92) else {
            return MediaResult(text: L.t("处理失败", "Failed"))
        }
        return MediaResult(text: L.t("已抹掉 EXIF / GPS / 拍摄设备，\(data.count / 1024) KB", "EXIF/GPS stripped, \(data.count / 1024) KB"),
                           images: [UIImage(data: data) ?? out])
    }

    static func pickColor(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let x = min(99, max(0, Double(p.first ?? "") ?? 50)) / 100
        let y = min(99, max(0, Double(p.count > 1 ? p[1] : "") ?? 50)) / 100
        guard let px = pixel(img, x, y) else { return MediaResult(text: L.t("取样失败", "Sample failed")) }
        let color = UIColor(red: CGFloat(px.0) / 255, green: CGFloat(px.1) / 255, blue: CGFloat(px.2) / 255, alpha: 1)
        let hexCode = hex(color)
        let swatch = draw(CGSize(width: 300, height: 160)) { _ in
            color.setFill()
            UIRectFill(CGRect(x: 0, y: 0, width: 300, height: 160))
        }
        return MediaResult(text: L.t("取色位置 \(Int(x * 100))%, \(Int(y * 100))%\n\(hexCode)\nRGB \(Int(px.0)), \(Int(px.1)), \(Int(px.2))",
                                     "At \(Int(x * 100))%, \(Int(y * 100))%\n\(hexCode)\nRGB \(Int(px.0)), \(Int(px.1)), \(Int(px.2))"),
                           images: one(swatch))
    }

    static func palette(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first, let ciImage = ci(img) else { return MediaResult(text: L.t("读图失败", "Failed to read image")) }
        let filter = CIFilter.areaAverage()
        filter.inputImage = ciImage
        filter.extent = ciImage.extent
        guard let output = filter.outputImage, let avg = ui(output) else { return MediaResult(text: L.t("取样失败", "Failed")) }
        let base = hex(avg.averageColor ?? .systemBlue)
        let uiBase = color(base)
        var h: CGFloat = 0, s: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiBase.getHue(&h, saturation: &s, brightness: &b, alpha: &a)
        func make(_ hue: CGFloat, _ sat: CGFloat, _ bri: CGFloat) -> UIColor {
            UIColor(hue: (hue + 1).truncatingRemainder(dividingBy: 1), saturation: min(1, sat), brightness: min(1, bri), alpha: 1)
        }
        let colors = [uiBase, make(h + 0.5, s, b), make(h + 1.0 / 3, s * 0.9, b), make(h + 2.0 / 3, s * 0.9, b), make(h, max(0.1, s * 0.4), min(1, b * 1.2))]
        let names = [L.t("主色", "Base"), L.t("互补", "Complement"), L.t("三分一", "Triad 1"), L.t("三分二", "Triad 2"), L.t("柔和", "Soft")]
        let board = draw(CGSize(width: 500, height: 120)) { _ in
            for (i, c) in colors.enumerated() {
                c.setFill()
                UIRectFill(CGRect(x: CGFloat(i) * 100, y: 0, width: 100, height: 120))
            }
        }
        var lines = [L.t("平均色 \(base)", "Average \(base)")]
        for (i, c) in colors.enumerated() { lines.append("\(names[i])  \(hex(c))") }
        return MediaResult(text: lines.joined(separator: "\n"), images: one(board))
    }

    static func gradient(_ input: [UIImage], _ p: [String]) -> MediaResult {
        let c1 = color(p.first ?? "#3A6FF7")
        let c2 = color(p.count > 1 ? p[1] : "#8E44FF")
        let vertical = (p.count > 2 ? p[2] : "垂直").contains("垂")
        let image = draw(CGSize(width: 600, height: 600)) { c in
            let ctx = c
            let colors = [c1.cgColor, c2.cgColor] as CFArray
            guard let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) else { return }
            let start = CGPoint(x: 0, y: 0)
            let end = vertical ? CGPoint(x: 0, y: 600) : CGPoint(x: 600, y: 0)
            ctx.drawLinearGradient(grad, start: start, end: end, options: [])
        }
        let css = "linear-gradient(\(vertical ? "180deg" : "90deg"), \(hex(c1)), \(hex(c2)))"
        return MediaResult(text: L.t("CSS：\(css)\nSwiftUI：LinearGradient(colors: [Color(hex: \"\(hex(c1))\"), Color(hex: \"\(hex(c2))\")], startPoint: .top, endPoint: .bottom)",
                                     "CSS: \(css)"),
                           images: one(image))
    }

    static func contrastPair(_ p: [String]) -> MediaResult {
        let c1 = color(p.first ?? "#FFFFFF"), c2 = color(p.count > 1 ? p[1] : "#111111")
        func lum(_ c: UIColor) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            c.getRed(&r, green: &g, blue: &b, alpha: &a)
            func f(_ x: CGFloat) -> Double { x <= 0.03928 ? Double(x) / 12.92 : pow((Double(x) + 0.055) / 1.055, 2.4) }
            return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)
        }
        let l1 = max(lum(c1), lum(c2)), l2 = min(lum(c1), lum(c2))
        let ratio = (l1 + 0.05) / (l2 + 0.05)
        let normal = ratio >= 4.5 ? "AA ✓" : "AA ✗"
        let large = ratio >= 3 ? "AA 大字 ✓" : "AA 大字 ✗"
        return MediaResult(text: L.t("\(hex(c1)) / \(hex(c2))\n对比度 \(String(format: "%.2f", ratio)):1\n正文：\(normal)\n大字（≥18pt 粗体）：\(large)\nAAA 需要 7:1",
                                     "\(hex(c1)) / \(hex(c2))\nRatio \(String(format: "%.2f", ratio)):1\nBody \(normal)\nLarge \(large)"),
                           images: [])
    }

    static func colorBlind(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first, let ciImage = ci(img) else { return MediaResult(text: L.t("读图失败", "Failed")) }
        let kind = p.first ?? "红绿"
        var m: [CGFloat]
        if kind.contains("蓝") {
            m = [0.95, 0.05, 0, 0, 0, 0.4, 0.8, 0, 0, 0, 0, 0.2, 0.8, 0, 0, 0, 0, 0, 1, 0]
        } else if kind.contains("全") || kind.contains("灰") {
            m = [0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0.299, 0.587, 0.114, 0, 0, 0, 0, 0, 1, 0]
        } else {
            m = [0.625, 0.375, 0, 0, 0, 0.7, 0.3, 0, 0, 0, 0, 0.3, 0.7, 0, 0, 0, 0, 0, 1, 0]
        }
        let matrix = CIFilter.colorMatrix()
        matrix.inputImage = ciImage
        matrix.rVector = CIVector(x: m[0], y: m[1], z: m[2], w: m[3])
        matrix.gVector = CIVector(x: m[5], y: m[6], z: m[7], w: m[8])
        matrix.bVector = CIVector(x: m[10], y: m[11], z: m[12], w: m[13])
        guard let out = matrix.outputImage, let image = ui(out) else { return MediaResult(text: L.t("模拟失败", "Simulation failed")) }
        return MediaResult(text: L.t("已模拟：\(kind)", "Simulated: \(kind)"), images: [image])
    }

    static func pixelStyle(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first, let ciImage = ci(img) else { return MediaResult(text: L.t("读图失败", "Failed")) }
        let size = max(2, Double(p.first ?? "") ?? 8)
        let filter = CIFilter.pixellate()
        filter.inputImage = ciImage
        filter.scale = Float(size)
        filter.center = CGPoint(x: ciImage.extent.midX, y: ciImage.extent.midY)
        guard let out = filter.outputImage, let image = ui(out) else { return MediaResult(text: L.t("处理失败", "Failed")) }
        return MediaResult(text: L.t("像素块 \(Int(size)) px", "Pixel size \(Int(size)) px"), images: [image])
    }

    static func upscaleNearest(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let factor = max(1.5, min(8, Double(p.first ?? "") ?? 2))
        let target = CGSize(width: img.size.width * factor, height: img.size.height * factor)
        let out = draw(target) { c in
            c.interpolationQuality = .none
            img.draw(in: CGRect(origin: .zero, size: target))
        }
        return MediaResult(text: L.t("最近邻放大 ×\(String(format: "%.1f", factor))\n\(sizeText(img)) → \(sizeText(out ?? img))，边缘保持硬朗",
                                     "Nearest ×\(String(format: "%.1f", factor))"),images: one(out))
    }

    static func ascii(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let width = max(20, min(100, Int(Double(p.first ?? "") ?? 60)))
        let ratio = img.size.height / max(img.size.width, 1)
        let height = max(6, Int(Double(width) * ratio * 0.5))
        let chars = Array(" .:-=+*#%@")
        var rows: [String] = []
        for row in 0..<height {
            var line = ""
            for col in 0..<width {
                let x = Double(col) / Double(width)
                let y = Double(row) / Double(height)
                let rgb = pixel(img, x, y) ?? (0, 0, 0)
                let lum = 0.299 * Double(rgb.0) + 0.587 * Double(rgb.1) + 0.114 * Double(rgb.2)
                let idx = min(chars.count - 1, max(0, Int((1 - lum / 255) * Double(chars.count - 1))))
                line.append(chars[idx])
            }
            rows.append(line)
        }
        return MediaResult(text: rows.joined(separator: "\n"))
    }

    static func roundAvatar(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let side = min(img.size.width, img.size.height)
        let out = draw(CGSize(width: side, height: side)) { _ in
            UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: side, height: side)).addClip()
            img.draw(in: CGRect(x: (side - img.size.width) / 2, y: (side - img.size.height) / 2,
                                width: img.size.width, height: img.size.height))
        }
        return MediaResult(text: L.t("圆形头像 \(Int(side))×\(Int(side))", "Round avatar \(Int(side))×\(Int(side))"),
                           images: one(out))
    }

    static func compareSize(_ input: [UIImage], _ p: [String]) -> MediaResult {
        guard let img = input.first else { return MediaResult(text: L.t("先选一张图", "Pick an image first")) }
        let q = CGFloat(min(1, max(0.1, Double(p.first ?? "") ?? 0.6)))
        let original = img.jpegData(compressionQuality: 1)?.count ?? 0
        let compressed = img.jpegData(compressionQuality: q)?.count ?? 0
        let saved = original > 0 ? (1 - Double(compressed) / Double(original)) * 100 : 0
        return MediaResult(text: L.t("原图（最高质量）\(original / 1024) KB\n\(Int(q * 100))% 质量 \(compressed / 1024) KB\n省了 \(String(format: "%.0f", saved))%\n\(saved > 60 ? "效果明显，可以直接用" : "差别不大，建议保留原图")",
                                     "Original \(original / 1024) KB\nq\(Int(q * 100)) \(compressed / 1024) KB\nSaved \(String(format: "%.0f", saved))%"),
                           images: [])
    }
}

extension UIImage {
    var averageColor: UIColor? {
        guard let input = CIImage(image: self) else { return nil }
        let filter = CIFilter.areaAverage()
        filter.inputImage = input
        filter.extent = input.extent
        guard let output = filter.outputImage else { return nil }
        var bitmap = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: kCFNull as Any])
        context.render(output,
                       toBitmap: &bitmap,
                       rowBytes: 4,
                       bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                       format: .RGBA8,
                       colorSpace: CGColorSpaceCreateDeviceRGB())
        return UIColor(red: CGFloat(bitmap[0]) / 255, green: CGFloat(bitmap[1]) / 255,
                       blue: CGFloat(bitmap[2]) / 255, alpha: CGFloat(bitmap[3]) / 255)
    }
}