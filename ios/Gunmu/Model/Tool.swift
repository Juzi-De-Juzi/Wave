import SwiftUI

enum ToolKind {
    case form
    case qr
    case timer
    case todo
    case diary
}

struct ToolField: Identifiable {
    let id = UUID()
    let label: String
    let def: String
    let multiline: Bool

    init(_ label: String, _ def: String = "", multiline: Bool = false) {
        self.label = label
        self.def = def
        self.multiline = multiline
    }
}

struct Tool: Identifiable {
    let id: String
    let name: String
    let cat: String
    let icon: String
    let kind: ToolKind
    let fields: [ToolField]
    let run: (([String]) -> String)?

    init(_ id: String, _ name: String, _ cat: String, _ icon: String,
         kind: ToolKind = .form,
         fields: [ToolField] = [],
         run: (([String]) -> String)? = nil) {
        self.id = id
        self.name = name
        self.cat = cat
        self.icon = icon
        self.kind = kind
        self.fields = fields
        self.run = run
    }
}

enum Registry {
    static let version = "2.1 For iOS Beta"

    static let all: [Tool] = [
        Tool("calc", "科学计算器", "换算与算术", "function",
             fields: [ToolField("算式", "1+2*3")],
             run: { v in Engines.calc(v[0]) }),

        Tool("unit", "单位换算", "换算与算术", "arrow.left.arrow.right",
             fields: [ToolField("类别：长度/重量/温度/数据/速度", "长度"),
                      ToolField("数值", "1"),
                      ToolField("从单位", "米"),
                      ToolField("到单位", "英尺")],
             run: { v in Engines.unit(v[0], v[1], v[2], v[3]) }),

        Tool("base", "进制转换", "换算与算术", "number",
             fields: [ToolField("数值", "FF"),
                      ToolField("原进制", "16"),
                      ToolField("目标进制", "10")],
             run: { v in Engines.base(v[0], v[1], v[2]) }),

        Tool("percent", "百分比实验室", "换算与算术", "percent",
             fields: [ToolField("总数", "200"), ToolField("百分比", "15")],
             run: { v in Engines.percent(v[0], v[1]) }),

        Tool("loan", "房贷车贷", "换算与算术", "house",
             fields: [ToolField("贷款金额 (元)", "1000000"),
                      ToolField("年限 (年)", "30"),
                      ToolField("年利率 (%)", "3.85")],
             run: { v in Engines.loan(v[0], v[1], v[2]) }),

        Tool("tip", "小费与 AA", "换算与算术", "person.2",
             fields: [ToolField("账单金额", "300"),
                      ToolField("人数", "3"),
                      ToolField("小费 (%)", "10")],
             run: { v in Engines.tip(v[0], v[1], v[2]) }),

        Tool("discount", "折扣叠加", "换算与算术", "tag",
             fields: [ToolField("原价", "599"),
                      ToolField("折扣 (%)", "20"),
                      ToolField("优惠券 (元)", "50")],
             run: { v in Engines.discount(v[0], v[1], v[2]) }),

        Tool("bmi", "BMI 与体脂", "健康与生活", "figure.stand",
             fields: [ToolField("身高 (cm)", "170"), ToolField("体重 (kg)", "60")],
             run: { v in Engines.bmi(v[0], v[1]) }),

        Tool("ts", "时间戳转换", "时间", "clock",
             fields: [ToolField("时间戳或 yyyy-MM-dd HH:mm", "1700000000")],
             run: { v in Engines.timestamp(v[0]) }),

        Tool("datecalc", "日期计算", "时间", "calendar",
             fields: [ToolField("开始日期", "2026-12-13"),
                      ToolField("结束日期", "2027-01-01")],
             run: { v in Engines.dateCalc(v[0], v[1]) }),

        Tool("countdown", "倒数日", "时间", "hourglass",
             fields: [ToolField("目标日期", "2027-01-01")],
             run: { v in Engines.countdown(v[0]) }),

        Tool("age", "年龄计算", "时间", "birthday.cake",
             fields: [ToolField("出生日期", "2008-05-20")],
             run: { v in Engines.age(v[0]) }),

        Tool("hash", "哈希工具箱", "编码与安全", "number.square",
             fields: [ToolField("文本", "hello"),
                      ToolField("算法：md5/sha1/sha256", "sha256")],
             run: { v in Engines.hash(v[0], v[1]) }),

        Tool("base64", "Base64 编解码", "编码与安全", "textformat",
             fields: [ToolField("文本", "hello"), ToolField("模式：enc/dec", "enc")],
             run: { v in Engines.base64(v[0], v[1]) }),

        Tool("urlcode", "URL 编解码", "编码与安全", "link",
             fields: [ToolField("文本", "a b&c"), ToolField("模式：enc/dec", "enc")],
             run: { v in Engines.urlCode(v[0], v[1]) }),

        Tool("htmlent", "HTML 实体", "编码与安全", "chevron.left.forwardslash.chevron.right",
             fields: [ToolField("文本", "<b>&"), ToolField("模式：enc/dec", "enc")],
             run: { v in Engines.htmlEntity(v[0], v[1]) }),

        Tool("uuid", "UUID 生成器", "编码与安全", "square.grid.3x3",
             fields: [ToolField("数量", "5")],
             run: { v in Engines.uuid(v[0]) }),

        Tool("pwd", "随机密码", "编码与安全", "key",
             fields: [ToolField("长度", "16"), ToolField("含符号 0/1", "1")],
             run: { v in Engines.password(v[0], v[1]) }),

        Tool("json", "JSON 格式化", "文本处理", "curlybraces",
             fields: [ToolField("JSON 文本", "{\"a\":1,\"b\":[2,3]}", multiline: true)],
             run: { v in Engines.json(v[0]) }),

        Tool("regex", "正则试验台", "文本处理", "magnifyingglass",
             fields: [ToolField("正则", "\\d+"), ToolField("测试文本", "13800138000")],
             run: { v in Engines.regex(v[0], v[1]) }),

        Tool("case", "大小写转换", "文本处理", "textformat.size",
             fields: [ToolField("文本", "helloWorld"),
                      ToolField("模式：upper/lower/title/camel/snake", "upper")],
             run: { v in Engines.caseConvert(v[0], v[1]) }),

        Tool("wc", "字数统计", "文本处理", "text.alignleft",
             fields: [ToolField("文本", "", multiline: true)],
             run: { v in Engines.wordCount(v[0]) }),

        Tool("lineops", "行处理", "文本处理", "list.bullet",
             fields: [ToolField("文本", "b\na\nc", multiline: true),
                      ToolField("操作：sort/rev/uniq", "sort")],
             run: { v in Engines.lineOps(v[0], v[1]) }),

        Tool("morse", "摩斯电码", "文本处理", "dot.radiowaves.left.and.right",
             fields: [ToolField("文本", "SOS"), ToolField("模式：enc/dec", "enc")],
             run: { v in Engines.morse(v[0], v[1]) }),

        Tool("color", "颜色代码转换", "图片与色彩", "paintpalette",
             fields: [ToolField("颜色值", "#14367C")],
             run: { v in Engines.color(v[0]) }),

        Tool("qr", "二维码生成", "图片与色彩", "qrcode", kind: .qr,
             fields: [ToolField("内容", "https://github.com/Juzi-De-Juzi/Gun-Mu")]),

        Tool("draw", "随机抽奖", "随手玩", "dice",
             fields: [ToolField("候选（逗号分隔）", "张三,李四,王五"),
                      ToolField("抽几个", "1")],
             run: { v in Engines.draw(v[0], v[1]) }),

        Tool("pomodoro", "番茄钟", "时间", "timer", kind: .timer),
        Tool("todo", "待办清单", "健康与生活", "checklist", kind: .todo),
        Tool("diary", "日记本", "健康与生活", "book", kind: .diary)
    ]

    static let categories = ["全部", "换算与算术", "文本处理", "编码与安全", "图片与色彩", "时间", "健康与生活", "随手玩"]
}