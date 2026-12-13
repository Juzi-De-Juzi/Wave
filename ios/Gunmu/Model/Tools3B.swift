import SwiftUI

extension Tools3 {

    // MARK: - 五、文件与格式（12 + 1）
    static var second: [Tool] {
        [
            Tool("filehash", "文件哈希", "File Hash", .codec, "number.square",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.hashFile(f, []) }),

            Tool("renamerule", "重命名规则预览", "Rename Preview", .text, "character.cursor.ibeam",
                 fields: [ToolField("规则，{n} 序号 {name} 原名 {ext} 扩展名", "Pattern", def: "IMG_{n}"),
                          ToolField("文件名，每行一个", "Names", def: "photo1.jpg\nphoto2.jpg", multiline: true)],
                 run: { v in E4.renamePreview(v[0], v[1]) }),

            Tool("zippeek", "压缩包目录", "Archive Peek", .codec, "archivebox",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.zipPeek(f, []) }),

            Tool("zippack", "ZIP 打包", "Zip Pack", .codec, "archivebox.fill",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.zipPack(f, []) }, maxPick: 20),

            Tool("encdetect", "编码侦探", "Encoding Detective", .codec, "textformat.abc.dottedunderline",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.encodingDetect(f, []) }),

            Tool("encconvert", "文本编码转换", "Text Encoding", .codec, "arrow.triangle.2.circlepath",
                 kind: .file, fields: [ToolField("目标：utf8 / gbk", "Target", def: "utf8")],
                 mediaRun: { p, _, f in DocKit.encodingConvert(f, p) }),

            Tool("csvview", "CSV 查看器", "CSV Viewer", .codec, "tablecells",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.csvView(f, []) }),

            Tool("jsonyaml", "JSON ↔ YAML", "JSON to YAML", .text, "arrow.left.arrow.right",
                 fields: [ToolField("JSON", "JSON", def: "{\"name\":\"gunmu\",\"v\":2.1}", multiline: true)],
                 run: { v in E4.jsonYaml(v[0], "yaml") }),

            Tool("jsonxml", "JSON → XML", "JSON to XML", .text, "chevron.left.forwardslash.chevron.right",
                 fields: [ToolField("JSON", "JSON", def: "{\"user\":{\"id\":1,\"name\":\"橘子\"}}", multiline: true)],
                 run: { v in E4.jsonXml(v[0]) }),

            Tool("toml", "TOML 查看", "TOML Reader", .text, "list.bullet.indent",
                 fields: [ToolField("TOML", "TOML", def: "[app]\nname = \"gunmu\"\nversion = \"2.1\"", multiline: true)],
                 run: { v in E4.tomlRead(v[0]) }),

            Tool("plistview", "plist 查看", "Plist Viewer", .codec, "list.bullet.rectangle",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.plistView(f, []) }),

            Tool("packageinfo", "包信息查看", "Package Info", .codec, "shippingbox",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.packageInfo(f, []) }),

            Tool("recsize", "录音体积估算", "Recording Size", .calc, "waveform",
                 fields: [ToolField("时长（分钟）", "Minutes", def: "30"),
                          ToolField("码率 kbps", "Bitrate kbps", def: "128")],
                 run: { v in
                     let min = Engines.num(v[0]) ?? 0
                     let kbps = Engines.num(v[1]) ?? 128
                     let mb = min * 60 * kbps / 8 / 1024
                     return L.t("\(Engines.fmt(min)) 分钟 @ \(Engines.fmt(kbps)) kbps\n约 \(String(format: "%.1f", mb)) MB\n按 64 kbps 只需 \(String(format: "%.1f", mb / 2)) MB",
                                "\(Engines.fmt(min)) min @ \(Engines.fmt(kbps)) kbps\n≈ \(String(format: "%.1f", mb)) MB")
                 }),

            // MARK: - 六、iOS 开发专用（25）
            Tool("device", "机型规格表", "Device Specs", .codec, "iphone.gen3",
                 fields: [ToolField("机型，留空看全部", "Model", def: "iPhone 16")],
                 run: { v in E3.deviceSpecs(v[0]) }),

            Tool("ptpx", "pt/px 换算", "pt ↔ px", .codec, "arrow.left.arrow.right.square",
                 fields: [ToolField("数值", "Value", def: "44"),
                          ToolField("倍率 1/2/3", "Scale", def: "3")],
                 run: { v in E3.ptpx(v[0], v[1]) }),

            Tool("layout", "Auto Layout 速算", "Layout Math", .codec, "rectangle.split.3x1",
                 fields: [ToolField("容器宽 pt", "Container pt", def: "343"),
                          ToolField("列数", "Columns", def: "3"),
                          ToolField("间距 pt", "Gap", def: "12")],
                 run: { v in E3.layoutMath(v[0], v[1], v[2]) }),

            Tool("hexswift", "Hex → SwiftUI", "Color to Swift", .codec, "swatchpalette",
                 fields: [ToolField("颜色 #RRGGBB", "Hex", def: "#3A6FF7")],
                 run: { v in E3.hexSwift(v[0]) }),

            Tool("uicolor", "UIColor 分量", "UIColor Components", .codec, "circle.grid.cross",
                 fields: [ToolField("颜色 #RRGGBB", "Hex", def: "#FF6B35")],
                 run: { v in E3.uiColor(v[0]) }),

            Tool("sfsymbols", "SF Symbols 速查", "SF Symbols", .codec, "star.square",
                 fields: [ToolField("关键词，留空看常用", "Keyword", def: "photo")],
                 run: { v in E3.sfSymbols(v[0]) }),

            Tool("typescale", "字号阶梯", "Type Scale", .codec, "textformat.size",
                 fields: [ToolField("基准字号 pt", "Base pt", def: "17"),
                          ToolField("比例", "Ratio", def: "1.25")],
                 run: { v in E3.typeScale(v[0], v[1]) }),

            Tool("iconsizes", "AppIcon 尺寸", "Icon Sizes", .codec, "app.badge",
                 fields: [ToolField("筛选（可空）", "Filter", def: "")],
                 run: { v in E3.iconSizes(v[0]) }),

            Tool("launchsizes", "启动图尺寸", "Launch Sizes", .codec, "rectangle.on.rectangle",
                 fields: [],
                 run: { _ in E3.launchSizes() }),

            Tool("bundleid", "Bundle ID 检查", "Bundle ID Check", .codec, "barcode",
                 fields: [ToolField("Bundle ID", "Bundle ID", def: "com.jzh.gunmu")],
                 run: { v in E3.bundleID(v[0]) }),

            Tool("semver", "版本号管理", "SemVer", .codec, "number.circle",
                 fields: [ToolField("版本 A", "Version A", def: "2.1.0"),
                          ToolField("版本 B", "Version B", def: "2.0.9")],
                 run: { v in E3.semver(v[0], v[1]) }),

            Tool("aso", "App Store 字数", "ASO Limits", .codec, "text.magnifyingglass",
                 fields: [ToolField("标题", "Title", def: "Wave 工具箱"),
                          ToolField("副标题", "Subtitle", def: "本地离线小工具合集"),
                          ToolField("关键词", "Keywords", def: "工具,计算器,离线")],
                 run: { v in E3.asoLimits(v[0], v[1], v[2]) }),

            Tool("screenshot", "截图规格", "Screenshot Spec", .codec, "camera.viewfinder",
                 fields: [ToolField("尺寸，留空看全部", "Size", def: "")],
                 run: { v in E3.screenshotSpec(v[0]) }),

            Tool("privacy", "Privacy Manifest", "Privacy Manifest", .codec, "hand.raised",
                 fields: [ToolField("用到哪类 API，可空", "API", def: "相册")],
                 run: { v in E3.privacyManifest(v[0]) }),

            Tool("plistsnip", "权限描述模板", "Usage Strings", .codec, "doc.badge.plus",
                 fields: [ToolField("权限关键词", "Permission", def: "相机")],
                 run: { v in E3.plistSnippets(v[0]) }),

            Tool("usagelint", "权限文案体检", "Usage String Lint", .codec, "checkmark.shield",
                 fields: [ToolField("你的权限描述", "Description", def: "用于拍照上传头像", multiline: true)],
                 run: { v in E3.usageLint(v[0]) }),

            Tool("deeplink", "Deep Link 解析", "Deep Link", .codec, "link",
                 fields: [ToolField("URL", "URL", def: "gunmu://tool/base32?from=widget")],
                 run: { v in E3.deepLink(v[0]) }),

            Tool("aasa", "Universal Link 检查", "Universal Link", .codec, "globe.badge.chevron.backward",
                 fields: [ToolField("目标路径", "Path", def: "/tool/base32"),
                          ToolField("AASA paths 规则", "Rules", def: "/tool/*")],
                 run: { v in E3.aasa(v[0], v[1]) }),

            Tool("buildcmp", "版本 build 对比", "Build Compare", .codec, "arrow.up.arrow.down",
                 fields: [ToolField("版本 A", "A", def: "2.1(2)"),
                          ToolField("版本 B", "B", def: "2.1(3)")],
                 run: { v in E3.buildCompare(v[0], v[1]) }),

            Tool("udid", "UDID 格式化", "UDID Format", .codec, "number",
                 fields: [ToolField("UDID", "UDID", def: "00008030-001A2B3C4D5E6F7G")],
                 run: { v in E3.udid(v[0]) }),

            Tool("deriveddata", "Xcode 缓存估算", "DerivedData", .codec, "externaldrive",
                 fields: [ToolField("模块数量", "Modules", def: "80")],
                 run: { v in E3.derivedData(v[0]) }),

            Tool("loc", "代码行数统计", "Lines of Code", .codec, "text.alignleft",
                 fields: [ToolField("贴一段代码", "Code", def: "let a = 1\n// 注释\n\nlet b = 2", multiline: true)],
                 run: { v in E3.locCount(v[0]) }),

            Tool("lintlite", "SwiftLint 轻检", "Swift Lint Lite", .codec, "checkmark.seal",
                 fields: [ToolField("贴一段 Swift", "Swift code", def: "let x = try! foo() as! Bar // TODO", multiline: true)],
                 run: { v in E3.swiftLintLite(v[0]) }),

            Tool("regexswift", "Swift 正则写法", "Regex for Swift", .codec, "curlybraces",
                 fields: [ToolField("正则", "Pattern", def: "\\d{4}-\\d{2}-\\d{2}")],
                 run: { v in E3.regexSwift(v[0]) }),

            Tool("crashlog", "崩溃日志速读", "Crash Log", .codec, "exclamationmark.triangle",
                 fields: [ToolField("粘贴 .ips 头部", "Crash header", def: "Exception Type: EXC_BAD_ACCESS (SIGSEGV)\nTriggered by Thread: 0", multiline: true)],
                 run: { v in E3.crashLog(v[0]) })
        ]
    }
}