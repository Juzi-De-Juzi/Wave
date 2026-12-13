import SwiftUI

extension Tools3 {

    // MARK: - 七 ~ 十
    static var third: [Tool] {
        [
            // 七、通用开发（24）
            Tool("regextest", "正则测试", "Regex Tester", .codec, "curlybraces.square",
                 fields: [ToolField("正则", "Pattern", def: "\\d+"),
                          ToolField("文本", "Text", def: "订单 2026 号，共 3 件", multiline: true)],
                 run: { v in E4.regexTest(v[0], v[1]) }),

            Tool("regexcheat", "正则速查", "Regex Cheatsheet", .codec, "book.closed",
                 fields: [ToolField("场景，留空看全部", "Scenario", def: "邮箱")],
                 run: { v in E4.regexCheat(v[0]) }),

            Tool("datefmt", "时间格式转换", "Date Formats", .time, "calendar.badge.clock",
                 fields: [ToolField("时间或时间戳", "Time or epoch", def: "2026-12-13"),
                          ToolField("输出格式（可空）", "Output format", def: "yyyy-MM-dd HH:mm:ss")],
                 run: { v in E4.dateFmt(v[0], v[1]) }),

            Tool("cronbuild", "Cron 生成器", "Cron Builder", .codec, "clock.badge",
                 fields: [ToolField("星期：每天/工作日/周一…", "Day", def: "工作日"),
                          ToolField("小时", "Hour", def: "9"),
                          ToolField("分钟", "Minute", def: "0")],
                 run: { v in E4.cronBuild(v[0], v[1], v[2]) }),

            Tool("gitcheat", "Git 命令小抄", "Git Cheatsheet", .codec, "arrow.triangle.branch",
                 fields: [ToolField("想做什么，留空看全部", "What", def: "撤销")],
                 run: { v in E4.gitCheat(v[0]) }),

            Tool("commitlint", "提交信息规范", "Commit Lint", .codec, "text.bubble",
                 fields: [ToolField("提交信息", "Message", def: "feat(tool): add 150 tools")],
                 run: { v in E4.commitLint(v[0]) }),

            Tool("branchname", "分支名规范", "Branch Naming", .codec, "arrow.triangle.branch",
                 fields: [ToolField("描述", "Description", def: "Add image compress tool")],
                 run: { v in E4.branchName(v[0]) }),

            Tool("gitignore", "gitignore 生成", "gitignore", .codec, "doc.text",
                 fields: [ToolField("技术栈，逗号分隔", "Stacks", def: "swift,node")],
                 run: { v in E4.gitignore(v[0]) }),

            Tool("license", "许可证对比", "License Compare", .codec, "doc.text.magnifyingglass",
                 fields: [ToolField("许可证，留空看全部", "License", def: "MIT")],
                 run: { v in E4.licenseCompare(v[0]) }),

            Tool("statuscode", "HTTP 状态码", "Status Codes", .codec, "number.square",
                 fields: [ToolField("状态码或含义，留空看全部", "Code", def: "401")],
                 run: { v in E4.statusCodes(v[0]) }),

            Tool("headers", "HTTP 头速查", "HTTP Headers", .codec, "list.bullet.rectangle.portrait",
                 fields: [ToolField("关键词，留空看全部", "Keyword", def: "cache")],
                 run: { v in E4.httpHeaders(v[0]) }),

            Tool("mimerev", "MIME 反查", "MIME Reverse", .codec, "doc.on.doc",
                 fields: [ToolField("类型或扩展名", "Type or ext", def: "image")],
                 run: { v in E4.mimeReverse(v[0]) }),

            Tool("portcheck", "端口对照", "Port Check", .codec, "cable.connector",
                 fields: [ToolField("端口，逗号分隔", "Ports", def: "3000,8080,443")],
                 run: { v in E4.portCheck(v[0]) }),

            Tool("cidrsplit", "CIDR 拆子网", "CIDR Split", .codec, "network",
                 fields: [ToolField("网段", "CIDR", def: "192.168.1.0/24"),
                          ToolField("拆成几份", "Parts", def: "4")],
                 run: { v in E4.cidrSplit(v[0], v[1]) }),

            Tool("macfmt", "MAC 地址格式", "MAC Format", .codec, "wifi",
                 fields: [ToolField("MAC", "MAC", def: "a4c3612b7f09")],
                 run: { v in E4.macFormat(v[0]) }),

            Tool("uuidbatch", "UUID 批量", "UUID Batch", .codec, "square.stack.3d.up",
                 fields: [ToolField("数量 1–50", "Count", def: "5"),
                          ToolField("大小写：小写/大写", "Case", def: "小写")],
                 run: { v in E4.uuidBatch(v[0], v[1]) }),

            Tool("b64size", "Base64 体积", "Base64 Size", .codec, "scalemass",
                 fields: [ToolField("原始大小", "Original size", def: "1024"),
                          ToolField("单位", "Unit", def: "KB")],
                 run: { v in E4.base64Size(v[0], v[1]) }),

            Tool("queryedit", "URL 参数编辑", "Query Editor", .codec, "link.badge.plus",
                 fields: [ToolField("URL", "URL", def: "https://example.com/api?page=1"),
                          ToolField("参数名", "Key", def: "size"),
                          ToolField("参数值", "Value", def: "20"),
                          ToolField("动作：加/改/删", "Action", def: "加")],
                 run: { v in E4.queryEditor(v[0], v[1], v[2], v[3]) }),

            Tool("jsonschema", "JSON Schema 校验", "Schema Check", .codec, "checkmark.square",
                 fields: [ToolField("Schema", "Schema", def: "{\"required\":[\"id\",\"name\"],\"properties\":{\"id\":{\"type\":\"number\"},\"name\":{\"type\":\"string\"}}}", multiline: true),
                          ToolField("JSON", "JSON", def: "{\"id\":1,\"name\":\"gunmu\"}", multiline: true)],
                 run: { v in E4.jsonSchema(v[0], v[1]) }),

            Tool("sqlbind", "SQL 占位符转换", "SQL Binder", .codec, "cylinder",
                 fields: [ToolField("SQL", "SQL", def: "select * from t where a = ? and b = ?", multiline: true),
                          ToolField("转换方向：named / positional", "Direction", def: "named")],
                 run: { v in E4.sqlBinder(v[0], v[1]) }),

            Tool("ddlmodel", "DDL 转 Swift 模型", "DDL to Model", .codec, "tablecells.badge.ellipsis",
                 fields: [ToolField("CREATE TABLE 语句", "DDL", def: "CREATE TABLE user (\n  id INT NOT NULL,\n  name VARCHAR(20),\n  score DECIMAL(4,2)\n);", multiline: true)],
                 run: { v in E4.ddlModel(v[0]) }),

            Tool("jsoncodable", "JSON 转 Codable", "JSON to Codable", .codec, "swift",
                 fields: [ToolField("JSON", "JSON", def: "{\"id\":1,\"name\":\"橘\",\"vip\":true}", multiline: true)],
                 run: { v in E4.jsonCodable(v[0]) }),

            Tool("mockjson", "Mock 数据生成", "Mock JSON", .codec, "wand.and.rays",
                 fields: [ToolField("字段名，逗号分隔", "Fields", def: "id,name,email,price"),
                          ToolField("条数", "Count", def: "3")],
                 run: { v in E4.mockJson(v[0], v[1]) }),

            Tool("qrpayload", "二维码内容解析", "QR Payload", .codec, "qrcode",
                 fields: [ToolField("扫码内容", "Payload", def: "https://github.com/Juzi-De-Juzi/Gun-Mu", multiline: true)],
                 run: { v in E4.qrPayload(v[0]) }),

            // 八、设计与排版（12）
            Tool("palettematrix", "配色对比矩阵", "Palette Matrix", .calc, "square.grid.3x3.fill",
                 fields: [ToolField("颜色列表 #RRGGBB", "Colors", def: "#111111,#FFFFFF,#3A6FF7")],
                 run: { v in E4.paletteMatrix(v[0]) }),

            Tool("shadow", "阴影生成", "Shadow", .calc, "shadow",
                 fields: [ToolField("X 偏移", "X", def: "0"),
                          ToolField("Y 偏移", "Y", def: "6"),
                          ToolField("模糊半径", "Blur", def: "20"),
                          ToolField("颜色", "Color", def: "rgba(0,0,0,0.18)")],
                 run: { v in E4.shadowCSS(v[0], v[1], v[2], v[3]) }),

            Tool("radius", "圆角生成", "Border Radius", .calc, "rectangle.roundedtop",
                 fields: [ToolField("圆角半径", "Radius", def: "16")],
                 run: { v in E4.radiusCSS(v[0]) }),

            Tool("spacing", "间距系统", "Spacing Scale", .calc, "arrow.up.and.down",
                 fields: [ToolField("基准值", "Base", def: "4")],
                 run: { v in E4.spacingScale(v[0]) }),

            Tool("gridmath", "栅格计算", "Grid Math", .calc, "square.grid.3x3",
                 fields: [ToolField("容器宽 pt", "Width", def: "375"),
                          ToolField("列数", "Columns", def: "4"),
                          ToolField("间距", "Gap", def: "16")],
                 run: { v in E4.gridMath(v[0], v[1], v[2]) }),

            Tool("optical", "图标视觉对齐", "Optical Align", .calc, "circle.dashed",
                 fields: [ToolField("形状：圆/方/不规则", "Shape", def: "圆"),
                          ToolField("尺寸 pt", "Size", def: "24")],
                 run: { v in E4.opticalAlign(v[0], v[1]) }),

            Tool("aspect", "比例适配建议", "Aspect Advice", .calc, "aspectratio",
                 fields: [ToolField("图片宽", "Width", def: "4032"),
                          ToolField("图片高", "Height", def: "3024")],
                 run: { v in E4.aspectAdvice(v[0], v[1]) }),

            Tool("fontpair", "字体搭配", "Font Pairing", .calc, "textformat",
                 fields: [ToolField("风格关键词，留空看全部", "Style", def: "")],
                 run: { v in E4.fontPairing(v[0]) }),

            Tool("unitdp", "dp/sp/pt 换算", "dp ↔ pt", .calc, "arrow.left.arrow.right",
                 fields: [ToolField("数值", "Value", def: "16"),
                          ToolField("从单位", "From", def: "dp"),
                          ToolField("到单位", "To", def: "pt")],
                 run: { v in E4.unitDP(v[0], v[1], v[2]) }),

            Tool("safearea", "安全区数值", "Safe Area", .calc, "rectangle.inset.filled",
                 fields: [ToolField("机型", "Model", def: "iPhone 16")],
                 run: { v in E4.safeArea(v[0]) }),

            Tool("motion", "动效时长", "Motion Timing", .calc, "waveform.path.ecg",
                 fields: [ToolField("类型：进场/退场/弹性", "Type", def: "进场")],
                 run: { v in E4.motionTiming(v[0]) }),

            Tool("stroke", "描边宽度", "Stroke Width", .calc, "rectangle.dashed",
                 fields: [ToolField("设计稿宽度 px", "Width px", def: "3"),
                          ToolField("倍率", "Scale", def: "3")],
                 run: { v in
                     let px = Engines.num(v[0]) ?? 1
                     let s = Engines.num(v[1]) ?? 3
                     return L.t("\(Engines.fmt(px)) px @\(Engines.fmt(s))x = \(String(format: "%.1f", px / s)) pt\n1pt 细线 = \(Engines.fmt(s)) px\n视觉一致建议用 0.5 的倍数",
                                "\(Engines.fmt(px)) px → \(String(format: "%.1f", px / s)) pt")
                 }),

            // 九、数据与算法（9）
            Tool("sortdemo", "排序过程演示", "Sort Steps", .calc, "arrow.up.arrow.down.square",
                 fields: [ToolField("算法：冒泡/插入/选择", "Algorithm", def: "冒泡"),
                          ToolField("数据", "Data", def: "5,3,8,1,9")],
                 run: { v in E4.sortDemo(v[0], v[1]) }),

            Tool("bigo", "复杂度速查", "Big-O", .calc, "function",
                 fields: [ToolField("结构或算法，留空看全部", "Structure", def: "哈希")],
                 run: { v in E4.bigO(v[0]) }),

            Tool("bitops", "位运算", "Bit Ops", .calc, "chevron.left.slash.chevron.right",
                 fields: [ToolField("a", "a", def: "12"), ToolField("b", "b", def: "10")],
                 run: { v in E4.bitOps(v[0], v[1]) }),

            Tool("ieee", "IEEE 754 拆解", "IEEE 754", .calc, "number.square",
                 fields: [ToolField("浮点数", "Float", def: "3.14")],
                 run: { v in E4.ieee754(v[0]) }),

            Tool("crc", "CRC32 校验", "CRC32", .codec, "checkmark.seal",
                 fields: [ToolField("文本", "Text", def: "gunmu", multiline: true)],
                 run: { v in E4.crc32(v[0]) }),

            Tool("gzipest", "压缩率估算", "Gzip Estimate", .codec, "arrow.down.circle",
                 fields: [ToolField("文本", "Text", def: "把要压缩的内容粘进来", multiline: true)],
                 run: { v in E4.gzipEstimate(v[0]) }),

            Tool("randdist", "随机分布", "Random Distribution", .calc, "chart.bar.fill",
                 fields: [ToolField("样本数", "Samples", def: "500"),
                          ToolField("分桶数", "Buckets", def: "5")],
                 run: { v in E4.randomDist(v[0], v[1]) }),

            Tool("confint", "置信区间", "Confidence Interval", .calc, "chart.bar.doc.horizontal",
                 fields: [ToolField("均值", "Mean", def: "72"),
                          ToolField("标准差", "SD", def: "8"),
                          ToolField("样本量", "n", def: "40"),
                          ToolField("置信水平 90/95/99", "Level", def: "95")],
                 run: { v in E4.confidence(v[0], v[1], v[2], v[3]) }),

            Tool("abtest", "A/B 显著性", "A/B Significance", .calc, "chart.pie.fill",
                 fields: [ToolField("A 转化数", "A conversions", def: "120"),
                          ToolField("A 样本", "A samples", def: "1000"),
                          ToolField("B 转化数", "B conversions", def: "145"),
                          ToolField("B 样本", "B samples", def: "1000")],
                 run: { v in E4.abTest(v[0], v[1], v[2], v[3]) }),

            // 十、趣味与教学（4）
            Tool("typing", "打字测速", "Typing Test", .fun, "keyboard",
                 fields: [ToolField("目标文本", "Target", def: "Wave 工具箱 2.1", multiline: true),
                          ToolField("你输入的", "Typed", def: "Wave 工具箱 2.1", multiline: true),
                          ToolField("用时（秒）", "Seconds", def: "30")],
                 run: { v in E4.typingResult(v[0], v[1], v[2]) }),

            Tool("reaction", "反应力评估", "Reaction Time", .fun, "bolt",
                 fields: [ToolField("反应时间 ms", "Reaction ms", def: "240"),
                          ToolField("年龄", "Age", def: "16")],
                 run: { v in E4.reactionBench(v[0], v[1]) }),

            Tool("g2048", "2048 分数推算", "2048 Math", .fun, "square.grid.4x3.fill",
                 fields: [ToolField("目标方块", "Target tile", def: "2048")],
                 run: { v in E4.game2048(v[0]) }),

            Tool("morseplus", "摩斯电码进阶", "Morse Advanced", .fun, "dot.radiowaves.left.and.right",
                 fields: [ToolField("文本或电码", "Text or code", def: "SOS", multiline: true),
                          ToolField("enc 编码 / dec 解码", "enc / dec", def: "enc")],
                 run: { v in E4.morseCode(v[0], v[1]) })
        ]
    }
}