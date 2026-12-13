import SwiftUI

/// 第二批工具（纯本地可算的那一类）。全部走 form 形态，字段中英双语。
enum Tools2 {

    static var all: [Tool] {
        [
            // MARK: 换算与算术
            Tool("bignum", "大数运算", "Big Number Math", .calc, "infinity",
                 fields: [ToolField("算式（支持 + - * / 和括号）", "Expression (+ - * / and brackets)", def: "12345678901234567890 * 987654321")],
                 run: { v in Engines2.big(v[0]) }),

            Tool("fraction", "分数计算", "Fraction Math", .calc, "divide.circle",
                 fields: [ToolField("分子 a", "Numerator a", def: "1"),
                          ToolField("分母 b", "Denominator b", def: "2"),
                          ToolField("分子 c", "Numerator c", def: "1"),
                          ToolField("分母 d", "Denominator d", def: "3"),
                          ToolField("运算 + - * /", "Operator + - * /", def: "+")],
                 run: { v in Engines2.fraction(v[0], v[1], v[2], v[3], v[4]) }),

            Tool("trig", "三角与几何", "Trigonometry", .calc, "angle",
                 fields: [ToolField("角度 / 数值", "Angle / value", def: "30"),
                          ToolField("函数 sin/cos/tan/asin/acos/atan", "Function", def: "sin")],
                 run: { v in Engines2.trig(v[0], v[1]) }),

            Tool("matrix", "矩阵计算", "Matrix", .calc, "square.grid.3x3",
                 fields: [ToolField("4 个数（2×2）或 9 个数（3×3），逗号分隔", "4 numbers (2×2) or 9 (3×3), comma separated", def: "1,2,3,4")],
                 run: { v in Engines2.matrix(v[0]) }),

            Tool("stats", "统计速算", "Quick Stats", .calc, "chart.bar",
                 fields: [ToolField("一串数字，逗号或空格分隔", "Numbers, comma or space separated", def: "12, 7, 9, 15, 22, 8", multiline: true)],
                 run: { v in Engines2.stats(v[0]) }),

            Tool("normal", "正态分布", "Normal Distribution", .calc, "function",
                 fields: [ToolField("x", "x", def: "85"),
                          ToolField("均值 μ", "Mean", def: "70"),
                          ToolField("标准差 σ", "SD", def: "10")],
                 run: { v in Engines2.normal(v[0], v[1], v[2]) }),

            Tool("corr", "相关系数", "Correlation", .calc, "chart.dots.scatter",
                 fields: [ToolField("序列 X", "Series X", def: "1,2,3,4,5"),
                          ToolField("序列 Y", "Series Y", def: "2,4,5,4,5")],
                 run: { v in Engines2.correlation(v[0], v[1]) }),

            Tool("regress", "回归拟合", "Linear Regression", .calc, "chart.line.uptrend.xyaxis",
                 fields: [ToolField("X 值", "X values", def: "1,2,3,4,5"),
                          ToolField("Y 值", "Y values", def: "2.1,4.0,6.2,7.9,10.1")],
                 run: { v in Engines2.regression(v[0], v[1]) }),

            Tool("entropy", "信息熵", "Entropy", .codec, "shield.lefthalf.filled",
                 fields: [ToolField("文本", "Text", def: "hello Wave", multiline: true)],
                 run: { v in Engines2.entropy(v[0]) }),

            // MARK: 文本处理
            Tool("dedupe", "文本去重", "Remove Duplicates", .text, "square.on.square",
                 fields: [ToolField("每行一条", "One item per line", def: "苹果\n香蕉\n苹果\n橙子", multiline: true)],
                 run: { v in Engines2.dedupe(v[0]) }),

            Tool("fullwidth", "全半角转换", "Full/Half Width", .text, "character.cursor.ibeam",
                 fields: [ToolField("文本", "Text", def: "ＡＢＣ１２３ abc", multiline: true),
                          ToolField("enc 半角→全角 / dec 全角→半角", "enc / dec", def: "enc")],
                 run: { v in Engines2.fullwidth(v[0], v[1]) }),

            Tool("diff", "文本差异对比", "Text Diff", .text, "arrow.left.and.right.text.vertical",
                 fields: [ToolField("文本 A", "Text A", def: "第一行\n第二行\n第三行", multiline: true),
                          ToolField("文本 B", "Text B", def: "第一行\n第二行改过\n第三行", multiline: true)],
                 run: { v in Engines2.diff(v[0], v[1]) }),

            Tool("tabletext", "表格文本互转", "Table ↔ Text", .text, "tablecells",
                 fields: [ToolField("CSV 或 Markdown 表格", "CSV or Markdown table", def: "姓名,分数\n小明,92\n小红,88", multiline: true),
                          ToolField("md 转 Markdown / csv 转回 CSV", "md / csv", def: "md")],
                 run: { v in Engines2.tableText(v[0], v[1]) }),

            Tool("lorem", "占位文本生成", "Lorem Ipsum", .text, "text.alignleft",
                 fields: [ToolField("段数 1–10", "Paragraphs 1-10", def: "3")],
                 run: { v in Engines2.lorem(v[0]) }),

            Tool("typo", "排版清理", "Typo Cleaner", .text, "wand.and.stars",
                 fields: [ToolField("粘一段排版乱的文本", "Paste messy text", def: "  这里   有　多余空格  \n第二行  也是", multiline: true)],
                 run: { v in Engines2.typo(v[0]) }),

            Tool("naming", "命名规范器", "Naming Convention", .text, "textformat.abc",
                 fields: [ToolField("词组", "Words", def: "user profile image"),
                          ToolField("camel/snake/kebab/pascal/constant", "Style", def: "camel")],
                 run: { v in Engines2.naming(v[0], v[1]) }),

            Tool("fake", "假数据生成", "Fake Data", .text, "person.text.rectangle",
                 fields: [ToolField("类型：姓名/邮箱/手机/身份证/地址", "Type: name/email/phone/id/address", def: "邮箱"),
                          ToolField("数量 1–50", "Count 1-50", def: "5")],
                 run: { v in Engines2.fake(v[0], v[1]) }),

            Tool("mask", "数据脱敏", "Data Masking", .text, "eye.slash",
                 fields: [ToolField("每行一条", "One item per line", def: "13812345678\nzhangsan@example.com", multiline: true),
                          ToolField("类型：手机/邮箱/身份证/姓名", "Type: phone/email/id/name", def: "手机")],
                 run: { v in Engines2.mask(v[0], v[1]) }),

            // MARK: 编码与安全
            Tool("base32", "Base32 编解码", "Base32", .codec, "textformat.123",
                 fields: [ToolField("文本", "Text", def: "Wave Toolbox", multiline: true),
                          ToolField("enc / dec", "enc / dec", def: "enc")],
                 run: { v in Engines2.base32(v[0], v[1]) }),

            Tool("base58", "Base58 编解码", "Base58", .codec, "number.square",
                 fields: [ToolField("文本", "Text", def: "Gunmu", multiline: true),
                          ToolField("enc / dec", "enc / dec", def: "enc")],
                 run: { v in Engines2.base58(v[0], v[1]) }),

            Tool("hexstr", "Hex 与字符串", "Hex ↔ String", .codec, "chevron.left.forwardslash.chevron.right",
                 fields: [ToolField("文本或十六进制", "Text or hex", def: "Wave", multiline: true),
                          ToolField("enc 转十六进制 / dec 转回文本", "enc / dec", def: "enc")],
                 run: { v in Engines2.hex(v[0], v[1]) }),

            Tool("jwtview", "JWT 查看器", "JWT Viewer", .codec, "key.horizontal",
                 fields: [ToolField("JWT", "JWT", def: "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxMjMifQ.abc", multiline: true)],
                 run: { v in Engines2.jwt(v[0]) }),

            Tool("aes", "对称加密", "AES-256-GCM", .codec, "lock.shield",
                 fields: [ToolField("文本 / 密文", "Text / ciphertext", def: "只有我知道的内容", multiline: true),
                          ToolField("口令", "Password", def: "gunmu"),
                          ToolField("enc 加密 / dec 解密", "enc / dec", def: "enc")],
                 run: { v in Engines2.aes(v[0], v[1], v[2]) }),

            Tool("totp", "TOTP 验证码", "TOTP Codes", .codec, "clock.badge.checkmark",
                 fields: [ToolField("Base32 密钥", "Base32 secret", def: "JBSWY3DPEHPK3PXP")],
                 run: { v in Engines2.totp(v[0]) }),

            Tool("ipv4", "IPv4 网段计算", "IPv4 Subnet", .codec, "network",
                 fields: [ToolField("IP/掩码", "IP/prefix", def: "192.168.1.10/24")],
                 run: { v in Engines2.ipv4(v[0]) }),

            // MARK: 开发小工具
            Tool("cron", "Cron 解析", "Cron Parser", .codec, "clock.arrow.circlepath",
                 fields: [ToolField("5 段表达式", "5-field expression", def: "0 9 * * 1-5")],
                 run: { v in Engines2.cron(v[0]) }),

            Tool("sqlfmt", "SQL 美化", "SQL Formatter", .codec, "cylinder.split.1x2",
                 fields: [ToolField("SQL", "SQL", def: "select id,name from users where age>18 order by id desc", multiline: true)],
                 run: { v in Engines2.sql(v[0]) }),

            Tool("httpraw", "HTTP 报文解析", "HTTP Parser", .codec, "network.badge.shield.half.filled",
                 fields: [ToolField("请求/响应头", "Request / response", def: "GET /api/user HTTP/1.1\nHost: example.com\nContent-Length: 0", multiline: true)],
                 run: { v in Engines2.http(v[0]) }),

            Tool("uaparse", "UA 解析", "User-Agent Parser", .codec, "desktopcomputer",
                 fields: [ToolField("User-Agent", "User-Agent", def: "Mozilla/5.0 (iPhone; CPU iPhone OS 26_0) AppleWebKit/605.1.15 Safari/604.1", multiline: true)],
                 run: { v in Engines2.ua(v[0]) }),

            Tool("mime", "MIME 类型表", "MIME Types", .codec, "doc.on.doc",
                 fields: [ToolField("扩展名或类型，留空看全表", "Extension or type, empty for all", def: "png")],
                 run: { v in Engines2.mime(v[0]) }),

            Tool("ports", "端口速查", "Port Reference", .codec, "cable.connector",
                 fields: [ToolField("端口号或服务名，留空看全表", "Port or service, empty for all", def: "443")],
                 run: { v in Engines2.ports(v[0]) }),

            // MARK: 时间
            Tool("worldclock", "世界时钟", "World Clock", .time, "globe",
                 fields: [ToolField("城市，留空看全部", "City, empty for all", def: "")],
                 run: { v in Engines2.worldClock(v[0]) }),

            Tool("tzconv", "时区换算", "Time Zone Convert", .time, "globe.asia.australia",
                 fields: [ToolField("时间 HH:mm", "Time HH:mm", def: "09:30"),
                          ToolField("原时区（UTC 偏移）", "From offset", def: "8"),
                          ToolField("目标时区（UTC 偏移）", "To offset", def: "0")],
                 run: { v in Engines2.tzConvert(v[0], v[1], v[2]) }),

            Tool("workhours", "工时计算", "Work Hours", .time, "briefcase",
                 fields: [ToolField("上班时间", "Start", def: "09:00"),
                          ToolField("下班时间", "End", def: "18:30"),
                          ToolField("休息（分钟）", "Break (min)", def: "60")],
                 run: { v in Engines2.workhours(v[0], v[1], v[2]) }),

            Tool("weekno", "周数看板", "Week Number", .time, "calendar",
                 fields: [ToolField("日期", "Date", def: "2026-12-13")],
                 run: { v in Engines2.weekNo(v[0]) }),

            Tool("ledger2", "时间账本", "Time Ledger", .time, "hourglass",
                 fields: [ToolField("时长列表，如 1:30 或 90，逗号分隔", "Durations like 1:30 or 90, comma separated", def: "1:30, 0:45, 25", multiline: true)],
                 run: { v in Engines2.ledger(v[0]) }),

            Tool("sleepcycle", "睡眠周期", "Sleep Cycles", .time, "moon.zzz",
                 fields: [ToolField("上床时间 HH:mm", "Bedtime HH:mm", def: "23:30")],
                 run: { v in Engines2.sleepCycle(v[0]) }),

            Tool("birthday", "生日提醒", "Birthday Countdown", .time, "birthday.cake",
                 fields: [ToolField("生日", "Birthday", def: "2008-05-20")],
                 run: { v in Engines2.birthday(v[0]) }),

            // MARK: 健康与生活
            Tool("calorie", "卡路里查询", "Calorie Table", .health, "fork.knife",
                 fields: [ToolField("食物名，留空看全表", "Food, empty for all", def: "鸡蛋")],
                 run: { v in Engines2.calories(v[0]) }),

            Tool("macros", "三大营养素", "Macro Split", .health, "chart.pie",
                 fields: [ToolField("总热量 kcal", "Total kcal", def: "2000"),
                          ToolField("蛋白质占比", "Protein %", def: "30"),
                          ToolField("碳水占比", "Carbs %", def: "45"),
                          ToolField("脂肪占比", "Fat %", def: "25")],
                 run: { v in Engines2.macros(v[0], v[1], v[2], v[3]) }),

            Tool("water", "饮水目标", "Water Target", .health, "drop",
                 fields: [ToolField("体重 (kg)", "Weight (kg)", def: "60")],
                 run: { v in Engines2.water(v[0]) }),

            Tool("heartrate", "心率区间", "Heart Rate Zones", .health, "heart",
                 fields: [ToolField("年龄", "Age", def: "16")],
                 run: { v in Engines2.heartRate(v[0]) }),

            Tool("recipe", "菜谱换算", "Recipe Scaler", .health, "frying.pan",
                 fields: [ToolField("原份数", "Original servings", def: "2"),
                          ToolField("目标份数", "Target servings", def: "3"),
                          ToolField("原用量", "Amount", def: "150")],
                 run: { v in Engines2.recipe(v[0], v[1], v[2]) }),

            Tool("caffeine", "咖啡因计算", "Caffeine", .health, "cup.and.saucer",
                 fields: [ToolField("饮品（美式/拿铁/红茶/可乐…）", "Drink", def: "美式"),
                          ToolField("杯数", "Cups", def: "2"),
                          ToolField("过了几小时", "Hours later", def: "4")],
                 run: { v in Engines2.caffeine(v[0], v[1], v[2]) }),

            Tool("alcohol", "酒精计算", "Alcohol", .health, "wineglass",
                 fields: [ToolField("容量 ml", "Volume (ml)", def: "500"),
                          ToolField("酒精度 %", "ABV %", def: "4.5"),
                          ToolField("体重 kg", "Weight (kg)", def: "60")],
                 run: { v in Engines2.alcohol(v[0], v[1], v[2]) }),

            Tool("sizechart", "尺寸对照", "Size Chart", .health, "ruler",
                 fields: [ToolField("鞋 / 衣服", "Shoes / clothes", def: "鞋")],
                 run: { v in Engines2.sizeChart(v[0]) }),

            // MARK: 随手玩
            Tool("dice", "骰子", "Dice", .fun, "die.face.5",
                 fields: [ToolField("2d6 或 20", "2d6 or 20", def: "2d6")],
                 run: { v in Engines2.dice(v[0]) }),

            Tool("coin", "抛硬币", "Coin Flip", .fun, "circle.circle",
                 fields: [ToolField("次数 1–50", "Flips 1-50", def: "5")],
                 run: { v in Engines2.coin(v[0]) }),

            Tool("groups", "随机分组", "Random Groups", .fun, "person.3",
                 fields: [ToolField("名单，逗号分隔", "Names, comma separated", def: "小明,小红,小刚,小美,阿杰,阿珍", multiline: true),
                          ToolField("分几组", "Groups", def: "2")],
                 run: { v in Engines2.groups(v[0], v[1]) }),

            Tool("roster", "名单轮值", "Duty Roster", .fun, "calendar.badge.clock",
                 fields: [ToolField("名单，逗号分隔", "Names, comma separated", def: "小明,小红,小刚", multiline: true),
                          ToolField("起始日期", "Start date", def: "2026-12-14")],
                 run: { v in Engines2.roster(v[0], v[1]) }),

            Tool("namegen", "名字生成器", "Name Generator", .fun, "textformat",
                 fields: [ToolField("男 / 女", "Male / Female", def: "女"),
                          ToolField("数量", "Count", def: "5")],
                 run: { v in Engines2.nameGen(v[0], v[1]) }),

            Tool("dailyquote", "每日一签", "Daily Quote", .fun, "quote.bubble",
                 fields: [],
                 run: { _ in Engines2.quote() }),

            Tool("whattoeat", "今天吃什么", "What to Eat", .fun, "takeoutbag.and.cup.and.straw",
                 fields: [ToolField("自己的候选项，留空用内置的", "Your options, empty for built-in", def: "")],
                 run: { v in Engines2.whatToEat(v[0]) }),

            Tool("fishday", "摸鱼日历", "Slack Calendar", .fun, "fish",
                 fields: [ToolField("日期", "Date", def: "2026-12-13")],
                 run: { v in Engines2.fish(v[0]) })
        ]
    }
}