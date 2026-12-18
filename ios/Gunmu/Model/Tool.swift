import SwiftUI

enum ToolKind: Equatable {
    case form
    case qr
    case timer
    case todo
    case diary
    case image
    case file
}

/// 工具分类（中英对照）。
enum Cat: String, CaseIterable {
    case calc, text, codec, image, time, health, fun

    var zh: String {
        switch self {
        case .calc: return "换算与算术"
        case .text: return "文本处理"
        case .codec: return "编码与安全"
        case .image: return "图片与色彩"
        case .time: return "时间"
        case .health: return "健康与生活"
        case .fun: return "随手玩"
        }
    }

    var en: String {
        switch self {
        case .calc: return "Convert & Math"
        case .text: return "Text"
        case .codec: return "Codec & Security"
        case .image: return "Image & Color"
        case .time: return "Time"
        case .health: return "Health & Life"
        case .fun: return "Fun"
        }
    }

    var title: String { L.t(zh, en) }
}

struct ToolField: Identifiable {
    let id = UUID()
    let labelZh: String
    let labelEn: String
    let def: String
    let multiline: Bool

    var label: String { L.t(labelZh, labelEn) }

    init(_ zh: String, _ en: String, def: String = "", multiline: Bool = false) {
        self.labelZh = zh
        self.labelEn = en
        self.def = def
        self.multiline = multiline
    }
}

struct Tool: Identifiable {
    let id: String
    let nameZh: String
    let nameEn: String
    let cat: Cat
    let icon: String
    let kind: ToolKind
    let fields: [ToolField]
    let run: (([String]) -> String)?
    /// 图片 / 文件类工具的处理器：参数、图片、文件 → 结果
    let mediaRun: (([String], [UIImage], [URL]) -> MediaResult)?
    /// 最多可以选几个文件 / 图片
    let maxPick: Int

    var name: String { L.t(nameZh, nameEn) }

    init(_ id: String, _ zh: String, _ en: String, _ cat: Cat, _ icon: String,
         kind: ToolKind = .form,
         fields: [ToolField] = [],
         run: (([String]) -> String)? = nil,
         mediaRun: (([String], [UIImage], [URL]) -> MediaResult)? = nil,
         maxPick: Int = 1) {
        self.id = id
        self.nameZh = zh
        self.nameEn = en
        self.cat = cat
        self.icon = icon
        self.kind = kind
        self.fields = fields
        self.run = run
        self.mediaRun = mediaRun
        self.maxPick = maxPick
    }
}

enum Registry {
    static let version = "2.2-beta"
    static let build = "40"

    /// 每次访问都重新构建，保证切换语言后名称/字段立刻跟着变。
    /// 第一批工具（52 个）。
    private static var base: [Tool] {
        [
            // MARK: 换算与算术
            Tool("calc", "科学计算器", "Scientific Calculator", .calc, "function",
                 fields: [ToolField("算式", "Expression", def: "1+2*3")],
                 run: { v in Engines.calc(v[0]) }),

            Tool("unit", "单位换算", "Unit Converter", .calc, "arrow.left.arrow.right",
                 fields: [ToolField("类别：长度/重量/温度/数据/速度", "Category: length/weight/temp/data/speed", def: "长度"),
                          ToolField("数值", "Value", def: "1"),
                          ToolField("从单位", "From unit", def: "米"),
                          ToolField("到单位", "To unit", def: "英尺")],
                 run: { v in Engines.unit(v[0], v[1], v[2], v[3]) }),

            Tool("base", "进制转换", "Base Converter", .calc, "number",
                 fields: [ToolField("数值", "Value", def: "FF"),
                          ToolField("原进制", "From base", def: "16"),
                          ToolField("目标进制", "To base", def: "10")],
                 run: { v in Engines.base(v[0], v[1], v[2]) }),

            Tool("percent", "百分比实验室", "Percentage Lab", .calc, "percent",
                 fields: [ToolField("总数", "Total", def: "200"),
                          ToolField("百分比", "Percent", def: "15")],
                 run: { v in Engines.percent(v[0], v[1]) }),

            Tool("loan", "房贷车贷", "Loan Calculator", .calc, "house",
                 fields: [ToolField("贷款金额 (元)", "Loan amount", def: "1000000"),
                          ToolField("年限 (年)", "Years", def: "30"),
                          ToolField("年利率 (%)", "Annual rate (%)", def: "3.85")],
                 run: { v in Engines.loan(v[0], v[1], v[2]) }),

            Tool("tip", "小费与 AA", "Tip & Split", .calc, "person.2",
                 fields: [ToolField("账单金额", "Bill", def: "300"),
                          ToolField("人数", "People", def: "3"),
                          ToolField("小费 (%)", "Tip (%)", def: "10")],
                 run: { v in Engines.tip(v[0], v[1], v[2]) }),

            Tool("discount", "折扣叠加", "Discount Stack", .calc, "tag",
                 fields: [ToolField("原价", "Price", def: "599"),
                          ToolField("折扣 (%)", "Discount (%)", def: "20"),
                          ToolField("优惠券 (元)", "Coupon", def: "50")],
                 run: { v in Engines.discount(v[0], v[1], v[2]) }),

            Tool("quad", "一元二次方程", "Quadratic Solver", .calc, "x.squareroot",
                 fields: [ToolField("a", "a", def: "1"),
                          ToolField("b", "b", def: "-3"),
                          ToolField("c", "c", def: "2")],
                 run: { v in Engines.quadratic(v[0], v[1], v[2]) }),

            Tool("gcd", "最大公约数", "GCD & LCM", .calc, "number.circle",
                 fields: [ToolField("第一个数", "First number", def: "24"),
                          ToolField("第二个数", "Second number", def: "36")],
                 run: { v in Engines.gcdLcm(v[0], v[1]) }),

            Tool("prime", "质因数分解", "Prime Factors", .calc, "atom",
                 fields: [ToolField("整数 (2 ~ 1 亿)", "Integer (2 - 100M)", def: "360")],
                 run: { v in Engines.primeFactors(v[0]) }),

            Tool("comb", "排列组合", "Combinations", .calc, "square.grid.2x2",
                 fields: [ToolField("总数 n", "n", def: "10"),
                          ToolField("取出 k", "k", def: "3")],
                 run: { v in Engines.combination(v[0], v[1]) }),

            Tool("fact", "阶乘", "Factorial", .calc, "exclamationmark.circle",
                 fields: [ToolField("n (0 ~ 20)", "n (0 - 20)", def: "10")],
                 run: { v in Engines.factorial(v[0]) }),

            Tool("pctchange", "涨跌幅", "Percent Change", .calc, "chart.line.uptrend.xyaxis",
                 fields: [ToolField("原值", "Old value", def: "100"),
                          ToolField("新值", "New value", def: "128")],
                 run: { v in Engines.pctChange(v[0], v[1]) }),

            Tool("compound", "复利计算", "Compound Interest", .calc, "banknote",
                 fields: [ToolField("本金", "Principal", def: "10000"),
                          ToolField("年利率 (%)", "Annual rate (%)", def: "5"),
                          ToolField("年数", "Years", def: "10")],
                 run: { v in Engines.compound(v[0], v[1], v[2]) }),

            // MARK: 时间
            Tool("ts", "时间戳转换", "Timestamp", .time, "clock",
                 fields: [ToolField("时间戳或 yyyy-MM-dd HH:mm", "Timestamp or yyyy-MM-dd HH:mm", def: "1700000000")],
                 run: { v in Engines.timestamp(v[0]) }),

            Tool("datecalc", "日期计算", "Date Difference", .time, "calendar",
                 fields: [ToolField("开始日期", "Start date", def: "2026-12-13"),
                          ToolField("结束日期", "End date", def: "2027-01-01")],
                 run: { v in Engines.dateCalc(v[0], v[1]) }),

            Tool("countdown", "倒数日", "Countdown", .time, "hourglass",
                 fields: [ToolField("目标日期", "Target date", def: "2027-01-01")],
                 run: { v in Engines.countdown(v[0]) }),

            Tool("age", "年龄计算", "Age Calculator", .time, "birthday.cake",
                 fields: [ToolField("出生日期", "Birth date", def: "2008-05-20")],
                 run: { v in Engines.age(v[0]) }),

            Tool("timediff", "时长换算", "Duration Converter", .time, "timer.square",
                 fields: [ToolField("秒数", "Seconds", def: "93784")],
                 run: { v in Engines.duration(v[0]) }),

            Tool("dateadd", "日期加减", "Date Add", .time, "calendar.badge.plus",
                 fields: [ToolField("基准日期", "Base date", def: "2026-12-13"),
                          ToolField("加多少天（负数即往前）", "Days to add (negative = back)", def: "100")],
                 run: { v in Engines.dateAdd(v[0], v[1]) }),

            Tool("weekday", "星期几", "Weekday", .time, "calendar.day.timeline.left",
                 fields: [ToolField("日期", "Date", def: "2026-12-13")],
                 run: { v in Engines.weekday(v[0]) }),

            Tool("workdays", "工作日计算", "Workdays", .time, "briefcase",
                 fields: [ToolField("开始日期", "Start date", def: "2026-12-13"),
                          ToolField("结束日期", "End date", def: "2027-01-01")],
                 run: { v in Engines.workdays(v[0], v[1]) }),

            // MARK: 编码与安全
            Tool("hash", "哈希工具箱", "Hash Toolbox", .codec, "number.square",
                 fields: [ToolField("文本", "Text", def: "hello"),
                          ToolField("算法：md5/sha1/sha256", "Algorithm: md5/sha1/sha256", def: "sha256")],
                 run: { v in Engines.hash(v[0], v[1]) }),

            Tool("base64", "Base64 编解码", "Base64", .codec, "textformat",
                 fields: [ToolField("文本", "Text", def: "hello"),
                          ToolField("模式：enc/dec", "Mode: enc/dec", def: "enc")],
                 run: { v in Engines.base64(v[0], v[1]) }),

            Tool("urlcode", "URL 编解码", "URL Encode", .codec, "link",
                 fields: [ToolField("文本", "Text", def: "a b&c"),
                          ToolField("模式：enc/dec", "Mode: enc/dec", def: "enc")],
                 run: { v in Engines.urlCode(v[0], v[1]) }),

            Tool("urlparse", "URL 解析", "URL Parser", .codec, "link.badge.plus",
                 fields: [ToolField("链接", "URL", def: "https://example.com/path?a=1&b=2")],
                 run: { v in Engines.urlParse(v[0]) }),

            Tool("htmlent", "HTML 实体", "HTML Entities", .codec, "chevron.left.forwardslash.chevron.right",
                 fields: [ToolField("文本", "Text", def: "<b>&"),
                          ToolField("模式：enc/dec", "Mode: enc/dec", def: "enc")],
                 run: { v in Engines.htmlEntity(v[0], v[1]) }),

            Tool("uuid", "UUID 生成器", "UUID Generator", .codec, "square.grid.3x3",
                 fields: [ToolField("数量", "Count", def: "5")],
                 run: { v in Engines.uuid(v[0]) }),

            Tool("pwd", "随机密码", "Password Generator", .codec, "key",
                 fields: [ToolField("长度", "Length", def: "16"),
                          ToolField("含符号 0/1", "Symbols 0/1", def: "1")],
                 run: { v in Engines.password(v[0], v[1]) }),

            Tool("rand", "随机整数", "Random Numbers", .codec, "dice",
                 fields: [ToolField("最小值", "Min", def: "1"),
                          ToolField("最大值", "Max", def: "100"),
                          ToolField("生成几个", "Count", def: "5")],
                 run: { v in Engines.randomInts(v[0], v[1], v[2]) }),

            Tool("validate", "格式校验", "Validators", .codec, "checkmark.shield",
                 fields: [ToolField("类型：邮箱/手机号/身份证/银行卡/URL", "Type: email/phone/id/card/url", def: "邮箱"),
                          ToolField("内容", "Value", def: "someone@example.com")],
                 run: { v in Engines.validate(v[0], v[1]) }),

            // MARK: 文本处理
            Tool("json", "JSON 格式化", "JSON Formatter", .text, "curlybraces",
                 fields: [ToolField("JSON 文本", "JSON text", def: "{\"a\":1,\"b\":[2,3]}", multiline: true)],
                 run: { v in Engines.json(v[0]) }),

            Tool("json2csv", "JSON 转 CSV", "JSON to CSV", .text, "tablecells",
                 fields: [ToolField("对象数组 JSON", "Array of objects", def: "[{\"name\":\"A\",\"score\":90},{\"name\":\"B\",\"score\":85}]", multiline: true)],
                 run: { v in Engines.jsonToCSV(v[0]) }),

            Tool("csv2json", "CSV 转 JSON", "CSV to JSON", .text, "tablecells.badge.ellipsis",
                 fields: [ToolField("CSV 文本", "CSV text", def: "name,score\nA,90\nB,85", multiline: true)],
                 run: { v in Engines.csvToJSON(v[0]) }),

            Tool("regex", "正则试验台", "Regex Tester", .text, "magnifyingglass",
                 fields: [ToolField("正则", "Pattern", def: "\\d+"),
                          ToolField("测试文本", "Test text", def: "13800138000")],
                 run: { v in Engines.regex(v[0], v[1]) }),

            Tool("case", "大小写转换", "Case Converter", .text, "textformat.size",
                 fields: [ToolField("文本", "Text", def: "helloWorld"),
                          ToolField("模式：upper/lower/title/camel/snake", "Mode: upper/lower/title/camel/snake", def: "upper")],
                 run: { v in Engines.caseConvert(v[0], v[1]) }),

            Tool("wc", "字数统计", "Word Count", .text, "text.alignleft",
                 fields: [ToolField("文本", "Text", def: "", multiline: true)],
                 run: { v in Engines.wordCount(v[0]) }),

            Tool("lineops", "行处理", "Line Tools", .text, "list.bullet",
                 fields: [ToolField("文本", "Text", def: "b\na\nc", multiline: true),
                          ToolField("操作：sort/rev/uniq", "Action: sort/rev/uniq", def: "sort")],
                 run: { v in Engines.lineOps(v[0], v[1]) }),

            Tool("replace", "查找替换", "Find & Replace", .text, "arrow.triangle.2.circlepath",
                 fields: [ToolField("原文本", "Source text", def: "Wave 很好用", multiline: true),
                          ToolField("查找", "Find", def: "很好用"),
                          ToolField("替换为", "Replace with", def: "真香")],
                 run: { v in Engines.replace(v[0], v[1], v[2]) }),

            Tool("morse", "摩斯电码", "Morse Code", .text, "dot.radiowaves.left.and.right",
                 fields: [ToolField("文本", "Text", def: "SOS"),
                          ToolField("模式：enc/dec", "Mode: enc/dec", def: "enc")],
                 run: { v in Engines.morse(v[0], v[1]) }),

            Tool("roman", "罗马数字", "Roman Numerals", .text, "textformat.abc",
                 fields: [ToolField("阿拉伯数字 (1 ~ 3999)", "Number (1 - 3999)", def: "2026")],
                 run: { v in Engines.roman(v[0]) }),

            Tool("cny", "人民币大写", "RMB in Words", .text, "yensign.circle",
                 fields: [ToolField("金额", "Amount", def: "12680.35")],
                 run: { v in Engines.rmbWords(v[0]) }),

            // MARK: 图片与色彩
            Tool("color", "颜色代码转换", "Color Converter", .image, "paintpalette",
                 fields: [ToolField("颜色值", "Color value", def: "#14367C")],
                 run: { v in Engines.color(v[0]) }),

            Tool("contrast", "对比度检测", "Contrast Check", .image, "circle.lefthalf.filled",
                 fields: [ToolField("文字颜色", "Text color", def: "#14181F"),
                          ToolField("背景颜色", "Background color", def: "#F4F7FF")],
                 run: { v in Engines.contrast(v[0], v[1]) }),

            Tool("qr", "二维码生成", "QR Generator", .image, "qrcode", kind: .qr,
                 fields: [ToolField("内容", "Content", def: "https://github.com/Juzi-De-Juzi/Wave")]),

            // MARK: 健康与生活
            Tool("bmi", "BMI 与体脂", "BMI & Body Fat", .health, "figure.stand",
                 fields: [ToolField("身高 (cm)", "Height (cm)", def: "170"),
                          ToolField("体重 (kg)", "Weight (kg)", def: "60")],
                 run: { v in Engines.bmi(v[0], v[1]) }),

            Tool("bmr", "基础代谢", "BMR & TDEE", .health, "flame",
                 fields: [ToolField("性别：男/女", "Gender: male/female", def: "男"),
                          ToolField("身高 (cm)", "Height (cm)", def: "170"),
                          ToolField("体重 (kg)", "Weight (kg)", def: "60"),
                          ToolField("年龄", "Age", def: "18")],
                 run: { v in Engines.bmr(v[0], v[1], v[2], v[3]) }),

            Tool("pace", "配速计算", "Running Pace", .health, "figure.run",
                 fields: [ToolField("距离 (公里)", "Distance (km)", def: "5"),
                          ToolField("用时 (分:秒)", "Time (mm:ss)", def: "25:30")],
                 run: { v in Engines.pace(v[0], v[1]) }),

            Tool("todo", "待办清单", "To-Do List", .health, "checklist", kind: .todo),
            Tool("diary", "日记本", "Diary", .health, "book", kind: .diary),
            Tool("pomodoro", "番茄钟", "Pomodoro", .time, "timer", kind: .timer),

            // MARK: 随手玩
            Tool("draw", "随机抽奖", "Lucky Draw", .fun, "sparkles",
                 fields: [ToolField("候选（逗号分隔）", "Candidates (comma separated)", def: "张三,李四,王五"),
                          ToolField("抽几个", "How many", def: "1")],
                 run: { v in Engines.draw(v[0], v[1]) })
        ]
    }

    /// 全部工具：第一批 + 第二批。
    static var all: [Tool] { base + Tools2.all + Tools3.all }

    static var categories: [String] {
        [L.t("全部", "All")] + Cat.allCases.map { $0.title }
    }
}