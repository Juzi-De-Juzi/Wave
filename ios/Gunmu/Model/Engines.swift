import Foundation
import CryptoKit

enum Engines {

    // MARK: - 通用

    static func fmt(_ v: Double) -> String {
        if v.isNaN || v.isInfinite { return "结果无效" }
        if v == 0 { return "0" }
        if abs(v) >= 1e15 || abs(v) < 1e-6 { return String(format: "%.6e", v) }
        if abs(v - v.rounded()) < 1e-9 && abs(v) < 9e15 {
            return String(Int64(v.rounded()))
        }
        var s = String(format: "%.6f", v)
        while s.hasSuffix("0") { s.removeLast() }
        if s.hasSuffix(".") { s.removeLast() }
        return s
    }

    static func num(_ s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: "")
        return Double(t)
    }

    private static func need(_ s: String) -> Double? { num(s) }

    // MARK: - 计算器

    static func calc(_ expr: String) -> String {
        guard let v = Expr.eval(expr) else { return "算式看不懂，检查括号和运算符" }
        return fmt(v)
    }

    // MARK: - 进制

    static func base(_ value: String, _ from: String, _ to: String) -> String {
        guard let f = Int(from.trimmingCharacters(in: .whitespaces)), let t = Int(to.trimmingCharacters(in: .whitespaces)),
              (2...36).contains(f), (2...36).contains(t) else {
            return "进制要填 2 到 36 之间的整数"
        }
        let s = value.trimmingCharacters(in: .whitespaces).uppercased()
        guard let n = Int64(s, radix: f) else { return "这个数在 \(f) 进制下不合法" }
        var out = String(n, radix: t, uppercase: true)
        if t == 2 {
            out = String(n, radix: 2)
        }
        return "\(f) 进制 \(s)\n= \(t) 进制 \(out)\n= 十进制 \(n)"
    }

    // MARK: - 百分比

    static func percent(_ totalS: String, _ pS: String) -> String {
        guard let total = need(totalS), let p = need(pS) else { return "请填数字" }
        let part = total * p / 100
        return "\(pS)% 的 \(totalS) = \(fmt(part))\n加上它 = \(fmt(total + part))\n减去它 = \(fmt(total - part))\n占比 \(totalS) 的 \(pS)% = \(fmt(part))"
    }

    // MARK: - 贷款

    static func loan(_ amountS: String, _ yearsS: String, _ rateS: String) -> String {
        guard let amount = need(amountS), let years = need(yearsS), let rate = need(rateS), years > 0 else {
            return "请填贷款金额、年限和年利率"
        }
        let n = years * 12
        let r = rate / 100 / 12
        var monthly: Double
        if r == 0 {
            monthly = amount / n
        } else {
            monthly = amount * r * pow(1 + r, n) / (pow(1 + r, n) - 1)
        }
        let totalPay = monthly * n
        return "等额本息\n每月还款 \(fmt(monthly)) 元\n利息合计 \(fmt(totalPay - amount)) 元\n还款总额 \(fmt(totalPay)) 元\n共 \(Int(n)) 期"
    }

    // MARK: - 小费

    static func tip(_ billS: String, _ peopleS: String, _ pctS: String) -> String {
        guard let bill = need(billS), let people = need(peopleS), let pct = need(pctS), people >= 1 else {
            return "请填账单、人数和小费比例"
        }
        let tip = bill * pct / 100
        let total = bill + tip
        return "小费 \(fmt(tip)) 元\n合计 \(fmt(total)) 元\n每人 \(fmt(total / people)) 元（\(Int(people)) 人）"
    }

    // MARK: - 折扣

    static func discount(_ priceS: String, _ offS: String, _ couponS: String) -> String {
        guard let price = need(priceS), let off = need(offS) else { return "请填原价和折扣" }
        let coupon = need(couponS) ?? 0
        let afterOff = price * (1 - off / 100)
        let final = max(0, afterOff - coupon)
        return "原价 \(fmt(price)) 元\n打完 \(fmt(off))% 折 = \(fmt(afterOff)) 元\n再用券 \(fmt(coupon)) 元\n实付 \(fmt(final)) 元，省了 \(fmt(price - final)) 元"
    }

    // MARK: - BMI

    static func bmi(_ hS: String, _ wS: String) -> String {
        guard let h = need(hS), let w = need(wS), h > 0 else { return "请填身高和体重" }
        let m = h / 100
        let bmi = w / (m * m)
        var tag = "正常"
        if bmi < 18.5 { tag = "偏瘦" }
        else if bmi < 24 { tag = "正常" }
        else if bmi < 28 { tag = "偏胖" }
        else { tag = "肥胖" }
        let idealLow = 18.5 * m * m
        let idealHigh = 24 * m * m
        return String(format: "BMI %.1f（%@）\n健康体重范围 %.1f – %.1f kg\n当前体重 %@ kg", bmi, tag, idealLow, idealHigh, wS)
    }

    // MARK: - 时间

    private static let dateFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        return f
    }()

    private static let dateTimeFmt: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        return f
    }()

    static func timestamp(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        if let n = Double(t), n > 1000000 {
            let sec = n > 1e12 ? n / 1000 : n
            let d = Date(timeIntervalSince1970: sec)
            return "\(dateTimeFmt.string(from: d))\n秒级 \(Int(sec))\n毫秒级 \(Int(sec * 1000))"
        }
        if let d = dateTimeFmt.date(from: t) ?? dateFmt.date(from: t) {
            let sec = d.timeIntervalSince1970
            return "秒级 \(Int(sec))\n毫秒级 \(Int(sec * 1000))\n\(dateTimeFmt.string(from: d))"
        }
        return "填 10 位/13 位时间戳，或 2026-12-13 这样的日期"
    }

    static func dateCalc(_ a: String, _ b: String) -> String {
        guard let d1 = dateFmt.date(from: a.trimmingCharacters(in: .whitespaces)),
              let d2 = dateFmt.date(from: b.trimmingCharacters(in: .whitespaces)) else {
            return "日期写成 2026-12-13 这样"
        }
        let days = Int((d2.timeIntervalSince1970 - d1.timeIntervalSince1970) / 86400)
        let absDays = abs(days)
        return "相差 \(absDays) 天\n约 \(absDays / 7) 周 \(absDays % 7) 天\n约 \(absDays / 30) 个月\n\(days >= 0 ? "后者在后" : "后者在前")"
    }

    static func countdown(_ s: String) -> String {
        guard let d = dateFmt.date(from: s.trimmingCharacters(in: .whitespaces)) else { return "日期写成 2027-01-01 这样" }
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        let end = cal.startOfDay(for: d)
        let days = cal.dateComponents([.day], from: start, to: end).day ?? 0
        if days == 0 { return "就是今天" }
        if days > 0 { return "还有 \(days) 天\n约 \(days / 7) 周" }
        return "已经过去 \(-days) 天"
    }

    static func age(_ s: String) -> String {
        guard let d = dateFmt.date(from: s.trimmingCharacters(in: .whitespaces)) else { return "日期写成 2008-05-20 这样" }
        let cal = Calendar.current
        let now = Date()
        let c = cal.dateComponents([.year, .month, .day], from: d, to: now)
        let totalDays = cal.dateComponents([.day], from: cal.startOfDay(for: d), to: cal.startOfDay(for: now)).day ?? 0
        var next = cal.dateComponents([.month, .day], from: d)
        next.year = cal.component(.year, from: now)
        var nextDate = cal.date(from: next) ?? now
        if nextDate < cal.startOfDay(for: now) {
            next.year = cal.component(.year, from: now) + 1
            nextDate = cal.date(from: next) ?? now
        }
        let toBirthday = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: nextDate)).day ?? 0
        return "\(c.year ?? 0) 岁 \(c.month ?? 0) 个月 \(c.day ?? 0) 天\n一共 \(totalDays) 天\n距下次生日 \(toBirthday) 天"
    }

    // MARK: - 编码

    static func hash(_ text: String, _ algo: String) -> String {
        guard let data = text.data(using: .utf8) else { return "文本编码失败" }
        let a = algo.trimmingCharacters(in: .whitespaces).lowercased()
        let digest: [UInt8]
        switch a {
        case "md5":
            digest = Array(Insecure.MD5.hash(data: data))
        case "sha1":
            digest = Array(Insecure.SHA1.hash(data: data))
        case "sha256", "":
            digest = Array(SHA256.hash(data: data))
        default:
            return "算法只支持 md5 / sha1 / sha256"
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func base64(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            guard let d = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)),
                  let s = String(data: d, encoding: .utf8) else { return "不是合法的 Base64" }
            return s
        }
        return Data(text.utf8).base64EncodedString()
    }

    static func urlCode(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            return text.removingPercentEncoding ?? "不是合法的 URL 编码"
        }
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=?+/#")
        return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
    }

    static func htmlEntity(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            var s = text
            let map = ["&lt;": "<", "&gt;": ">", "&amp;": "&", "&quot;": "\"", "&#39;": "'"]
            for (k, v) in map { s = s.replacingOccurrences(of: k, with: v) }
            return s
        }
        var s = text
        s = s.replacingOccurrences(of: "&", with: "&amp;")
        s = s.replacingOccurrences(of: "<", with: "&lt;")
        s = s.replacingOccurrences(of: ">", with: "&gt;")
        s = s.replacingOccurrences(of: "\"", with: "&quot;")
        s = s.replacingOccurrences(of: "'", with: "&#39;")
        return s
    }

    static func uuid(_ countS: String) -> String {
        let n = max(1, min(20, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 1))
        return (0..<n).map { _ in UUID().uuidString }.joined(separator: "\n")
    }

    static func password(_ lenS: String, _ symS: String) -> String {
        let n = max(4, min(64, Int(lenS.trimmingCharacters(in: .whitespaces)) ?? 16))
        let withSymbol = symS.trimmingCharacters(in: .whitespaces) == "1"
        var chars = Array("abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        if withSymbol { chars += Array("!@#$%^&*-_=+?") }
        var out = ""
        for _ in 0..<n {
            out.append(chars[Int.random(in: 0..<chars.count)])
        }
        return out
    }

    // MARK: - 文本

    static func json(_ text: String) -> String {
        guard let data = text.data(using: .utf8) else { return "文本编码失败" }
        guard let obj = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) else {
            return "不是合法 JSON"
        }
        guard let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed]),
              let s = String(data: pretty, encoding: .utf8) else { return "格式化失败" }
        return s
    }

    static func regex(_ pattern: String, _ text: String) -> String {
        guard let re = try? NSRegularExpression(pattern: pattern) else { return "正则写错了" }
        let ns = text as NSString
        let all = re.matches(in: text, range: NSRange(location: 0, length: ns.length))
        if all.isEmpty { return "没有匹配" }
        var lines = ["共 \(all.count) 处匹配"]
        for (i, m) in all.prefix(20).enumerated() {
            lines.append("\(i + 1). \(ns.substring(with: m.range))  @\(m.range.location)")
        }
        if all.count > 20 { lines.append("…只列前 20 条") }
        return lines.joined(separator: "\n")
    }

    static func caseConvert(_ text: String, _ mode: String) -> String {
        switch mode.trimmingCharacters(in: .whitespaces).lowercased() {
        case "lower":
            return text.lowercased()
        case "title":
            return text.capitalized
        case "camel":
            let parts = text.split { !$0.isLetter && !$0.isNumber }
            guard let first = parts.first else { return text }
            return first.lowercased() + parts.dropFirst().map { $0.capitalized }.joined()
        case "snake":
            let parts = text.split { !$0.isLetter && !$0.isNumber }
            return parts.map { $0.lowercased() }.joined(separator: "_")
        default:
            return text.uppercased()
        }
    }

    static func wordCount(_ text: String) -> String {
        let chars = text.count
        let noSpace = text.filter { !$0.isWhitespace }.count
        let lines = text.split(separator: "\n", omittingEmptySubsequences: false).count
        let words = text.split { $0.isWhitespace || $0.isNewline }.count
        let cjk = text.filter { $0.unicodeScalars.first.map { (0x4E00...0x9FFF).contains($0.value) } ?? false }.count
        return "字符 \(chars)\n不计空格 \(noSpace)\n行数 \(lines)\n词数 \(words)\n汉字 \(cjk)"
    }

    static func lineOps(_ text: String, _ mode: String) -> String {
        var lines = text.components(separatedBy: "\n")
        switch mode.trimmingCharacters(in: .whitespaces).lowercased() {
        case "rev":
            lines.reverse()
        case "uniq":
            var seen = Set<String>()
            lines = lines.filter { seen.insert($0).inserted }
        default:
            lines.sort()
        }
        return lines.joined(separator: "\n")
    }

    private static let morseMap: [Character: String] = [
        "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
        "G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
        "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
        "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
        "Y": "-.--", "Z": "--..",
        "0": "-----", "1": ".----", "2": "..---", "3": "...--", "4": "....-",
        "5": ".....", "6": "-....", "7": "--...", "8": "---..", "9": "----."
    ]

    static func morse(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            let reverse = Dictionary(uniqueKeysWithValues: morseMap.map { ($1, $0) })
            let words = text.components(separatedBy: " / ")
            var out = ""
            for w in words {
                for code in w.split(separator: " ") {
                    if let c = reverse[String(code)] { out.append(c) }
                }
                out.append(" ")
            }
            return out.trimmingCharacters(in: .whitespaces)
        }
        var out = ""
        for ch in text.uppercased() {
            if ch == " " {
                out += " / "
            } else if let code = morseMap[ch] {
                out += code + " "
            }
        }
        return out.trimmingCharacters(in: .whitespaces)
    }

    // MARK: - 颜色

    static func color(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespaces).uppercased()
        if t.hasPrefix("#") { t.removeFirst() }
        if t.count == 3 {
            t = t.map { "\($0)\($0)" }.joined()
        }
        guard t.count == 6, let n = Int(t, radix: 16) else { return "写成 #14367C 这样" }
        let r = (n >> 16) & 0xFF
        let g = (n >> 8) & 0xFF
        let b = n & 0xFF
        let rf = Double(r) / 255, gf = Double(g) / 255, bf = Double(b) / 255
        let maxV = max(rf, gf, bf), minV = min(rf, gf, bf)
        var h = 0.0, sat = 0.0
        let light = (maxV + minV) / 2
        if maxV != minV {
            sat = light > 0.5 ? (maxV - minV) / (2 - maxV - minV) : (maxV - minV) / (maxV + minV)
            switch maxV {
            case rf: h = (gf - bf) / (maxV - minV) + (gf < bf ? 6 : 0)
            case gf: h = (bf - rf) / (maxV - minV) + 2
            default: h = (rf - gf) / (maxV - minV) + 4
            }
            h *= 60
        }
        return String(format: "RGB  %d, %d, %d\nHEX  #%02X%02X%02X\nHSL  %.0f°, %.0f%%, %.0f%%",
                      r, g, b, r, g, b, h, sat * 100, light * 100)
    }

    // MARK: - 抽奖

    static func draw(_ list: String, _ countS: String) -> String {
        let items = list.components(separatedBy: CharacterSet(charactersIn: ",，、\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard !items.isEmpty else { return "先填几个候选，用逗号隔开" }
        let n = max(1, min(items.count, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 1))
        let picked = items.shuffled().prefix(n)
        return "抽中：\n" + picked.joined(separator: "\n")
    }

    // MARK: - 单位

    private static let unitTables: [String: [String: Double]] = [
        "长度": ["米": 1, "千米": 1000, "厘米": 0.01, "毫米": 0.001, "英寸": 0.0254, "英尺": 0.3048, "英里": 1609.344, "码": 0.9144],
        "重量": ["千克": 1, "克": 0.001, "吨": 1000, "磅": 0.45359237, "盎司": 0.028349523125],
        "数据": ["B": 1, "KB": 1024, "MB": 1048576, "GB": 1073741824, "TB": 1099511627776],
        "速度": ["米/秒": 1, "千米/时": 0.2777778, "英里/时": 0.44704]
    ]

    static func unit(_ cat: String, _ valueS: String, _ from: String, _ to: String) -> String {
        guard let v = need(valueS) else { return "数值要填数字" }
        let c = cat.trimmingCharacters(in: .whitespaces)
        let f = from.trimmingCharacters(in: .whitespaces)
        let t = to.trimmingCharacters(in: .whitespaces)

        if c == "温度" {
            var celsius: Double
            switch f {
            case "摄氏度", "C": celsius = v
            case "华氏度", "F": celsius = (v - 32) * 5 / 9
            case "开尔文", "K": celsius = v - 273.15
            default: return "温度支持 摄氏度 / 华氏度 / 开尔文"
            }
            var out: Double
            switch t {
            case "摄氏度", "C": out = celsius
            case "华氏度", "F": out = celsius * 9 / 5 + 32
            case "开尔文", "K": out = celsius + 273.15
            default: return "温度支持 摄氏度 / 华氏度 / 开尔文"
            }
            return "\(valueS) \(f) = \(fmt(out)) \(t)"
        }

        guard let table = unitTables[c] else { return "类别支持：长度 / 重量 / 数据 / 速度 / 温度" }
        guard let uf = table[f], let ut = table[t] else {
            return "\(c) 的单位有：\(table.keys.sorted().joined(separator: " / "))"
        }
        let meters = v * uf
        return "\(valueS) \(f) = \(fmt(meters / ut)) \(t)"
    }
}

// MARK: - 表达式求值

struct Expr {
    private let s: [Character]
    private var i = 0

    static func eval(_ str: String) -> Double? {
        var p = Expr(s: Array(str.filter { !$0.isWhitespace }))
        guard !p.s.isEmpty else { return nil }
        guard let v = p.parseExpr() else { return nil }
        return p.i == p.s.count ? v : nil
    }

    private init(s: [Character]) { self.s = s }

    private func peek() -> Character? { i < s.count ? s[i] : nil }

    private mutating func parseExpr() -> Double? {
        guard var v = parseTerm() else { return nil }
        while let c = peek(), c == "+" || c == "-" {
            i += 1
            guard let r = parseTerm() else { return nil }
            v = c == "+" ? v + r : v - r
        }
        return v
    }

    private mutating func parseTerm() -> Double? {
        guard var v = parsePower() else { return nil }
        while let c = peek(), c == "*" || c == "/" || c == "%" {
            i += 1
            guard let r = parsePower() else { return nil }
            if c == "*" { v *= r }
            else if c == "/" {
                if r == 0 { return nil }
                v /= r
            } else {
                if r == 0 { return nil }
                v = v.truncatingRemainder(dividingBy: r)
            }
        }
        return v
    }

    private mutating func parsePower() -> Double? {
        guard let base = parseUnary() else { return nil }
        if let c = peek(), c == "^" {
            i += 1
            guard let exp = parsePower() else { return nil }
            return pow(base, exp)
        }
        return base
    }

    private mutating func parseUnary() -> Double? {
        if let c = peek(), c == "-" {
            i += 1
            guard let v = parseUnary() else { return nil }
            return -v
        }
        if let c = peek(), c == "+" {
            i += 1
            return parseUnary()
        }
        return parsePrimary()
    }

    private mutating func parsePrimary() -> Double? {
        if let c = peek(), c == "(" {
            i += 1
            guard let v = parseExpr() else { return nil }
            if let c2 = peek(), c2 == ")" { i += 1 }
            return v
        }
        var str = ""
        while let c = peek(), c.isNumber || c == "." {
            str.append(c)
            i += 1
        }
        if str.isEmpty { return nil }
        return Double(str)
    }
}