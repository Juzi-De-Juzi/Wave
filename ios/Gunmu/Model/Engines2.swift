import Foundation
import CryptoKit

/// 第二批工具的引擎。全部纯本地计算，不依赖任何系统能力。
enum Engines2 {

    // MARK: - 通用小工具

    private static func list(_ s: String) -> [Double] {
        s.components(separatedBy: CharacterSet(charactersIn: ",，、;； \n\t"))
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
    }

    private static func date(_ s: String) -> Date? {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return f.date(from: s.trimmingCharacters(in: .whitespaces))
    }

    // MARK: - 大数四则

    struct BigParser {
        let s: [Character]
        var i = 0

        static func eval(_ str: String) -> Decimal? {
            var p = BigParser(s: Array(str.filter { !$0.isWhitespace }))
            guard !p.s.isEmpty, let v = p.expr() else { return nil }
            return p.i == p.s.count ? v : nil
        }

        func peek() -> Character? { i < s.count ? s[i] : nil }

        mutating func expr() -> Decimal? {
            guard var v = term() else { return nil }
            while let c = peek(), c == "+" || c == "-" {
                i += 1
                guard let r = term() else { return nil }
                v = c == "+" ? v + r : v - r
            }
            return v
        }

        mutating func term() -> Decimal? {
            guard var v = factor() else { return nil }
            while let c = peek(), c == "*" || c == "/" {
                i += 1
                guard let r = factor() else { return nil }
                if c == "*" {
                    v = v * r
                } else {
                    if r == 0 { return nil }
                    v = v / r
                }
            }
            return v
        }

        mutating func factor() -> Decimal? {
            if let c = peek(), c == "(" {
                i += 1
                guard let v = expr() else { return nil }
                if peek() == ")" { i += 1 }
                return v
            }
            if let c = peek(), c == "-" {
                i += 1
                guard let v = factor() else { return nil }
                return -v
            }
            var str = ""
            while let c = peek(), c.isNumber || c == "." {
                str.append(c)
                i += 1
            }
            guard !str.isEmpty, let d = Decimal(string: str) else { return nil }
            return d
        }
    }

    static func big(_ s: String) -> String {
        guard let v = BigParser.eval(s) else {
            return L.t("算式看不懂，只支持 + - * / 和括号", "Can't parse — only + - * / and brackets are supported")
        }
        let n = NSDecimalNumber(decimal: v)
        let plain = n.stringValue
        if plain.contains(".") {
            let parts = plain.split(separator: ".")
            if parts.count == 2, parts[1].count > 18 {
                return String(plain.prefix(40)) + "…"
            }
        }
        return plain
    }

    // MARK: - 分数

    static func fraction(_ aS: String, _ bS: String, _ cS: String, _ dS: String, _ op: String) -> String {
        guard let a = Int64(aS.trimmingCharacters(in: .whitespaces)),
              let b = Int64(bS.trimmingCharacters(in: .whitespaces)),
              let c = Int64(cS.trimmingCharacters(in: .whitespaces)),
              let d = Int64(dS.trimmingCharacters(in: .whitespaces)),
              b != 0, d != 0 else {
            return L.t("分母不能是 0，分子分母都填整数", "Denominator can't be 0; use integers")
        }
        var num: Int64, den: Int64
        switch op.trimmingCharacters(in: .whitespaces) {
        case "-": num = a * d - c * b; den = b * d
        case "*": num = a * c; den = b * d
        case "/":
            guard c != 0 else { return L.t("除数不能是 0", "Divisor can't be 0") }
            num = a * d; den = b * c
        default: num = a * d + c * b; den = b * d
        }
        if den < 0 { num = -num; den = -den }
        func gcd(_ x: Int64, _ y: Int64) -> Int64 {
            var p = abs(x), q = abs(y)
            while q != 0 { let t = p % q; p = q; q = t }
            return p == 0 ? 1 : p
        }
        let g = gcd(num, den)
        num /= g; den /= g
        let value = Double(num) / Double(den)
        if den == 1 {
            return "\(num)"
        }
        return L.t("\(num)/\(den)  ≈ \(Engines.fmt(value))", "\(num)/\(den)  ≈ \(Engines.fmt(value))")
    }

    // MARK: - 三角

    static func trig(_ valueS: String, _ fn: String) -> String {
        guard let v = Engines.num(valueS) else {
            return L.t("填一个数字", "Enter a number")
        }
        let f = fn.trimmingCharacters(in: .whitespaces).lowercased()
        let rad = v * .pi / 180
        var out: Double
        var name = f
        switch f {
        case "cos": out = cos(rad)
        case "tan": out = tan(rad)
        case "asin": out = asin(v) * 180 / .pi; name = "arcsin"
        case "acos": out = acos(v) * 180 / .pi; name = "arccos"
        case "atan": out = atan(v) * 180 / .pi; name = "arctan"
        default: out = sin(rad); name = "sin"
        }
        let unit = (f == "asin" || f == "acos" || f == "atan") ? L.t("度", "deg") : ""
        return L.t("\(name)(\(valueS)°) = \(Engines.fmt(out))\(unit)",
                   "\(name)(\(valueS)°) = \(Engines.fmt(out))\(unit)")
    }

    // MARK: - 矩阵

    static func matrix(_ s: String) -> String {
        let v = list(s)
        if v.count == 4 {
            let det = v[0] * v[3] - v[1] * v[2]
            var lines = [L.t("2×2 行列式 = \(Engines.fmt(det))", "det = \(Engines.fmt(det))")]
            if abs(det) > 1e-12 {
                lines.append(L.t("逆矩阵", "Inverse"))
                lines.append(String(format: "[ %.4f  %.4f ]", v[3] / det, -v[1] / det))
                lines.append(String(format: "[ %.4f  %.4f ]", -v[2] / det, v[0] / det))
            } else {
                lines.append(L.t("行列式为 0，不可逆", "Determinant is 0 — not invertible"))
            }
            return lines.joined(separator: "\n")
        }
        if v.count == 9 {
            let det = v[0] * (v[4] * v[8] - v[5] * v[7])
                - v[1] * (v[3] * v[8] - v[5] * v[6])
                + v[2] * (v[3] * v[7] - v[4] * v[6])
            return L.t("3×3 行列式 = \(Engines.fmt(det))", "3×3 determinant = \(Engines.fmt(det))")
        }
        return L.t("填 4 个数（2×2）或 9 个数（3×3），用逗号隔开",
                   "Enter 4 numbers (2×2) or 9 numbers (3×3), comma separated")
    }

    // MARK: - 统计

    static func stats(_ s: String) -> String {
        let v = list(s).sorted()
        guard !v.isEmpty else { return L.t("用逗号或空格隔开一串数字", "Enter numbers separated by commas or spaces") }
        let n = Double(v.count)
        let sum = v.reduce(0, +)
        let mean = sum / n
        let median: Double = v.count % 2 == 1 ? v[v.count / 2] : (v[v.count / 2 - 1] + v[v.count / 2]) / 2
        let variance = v.reduce(0) { $0 + pow($1 - mean, 2) } / n
        let sd = variance.squareRoot()
        return L.t("样本数 \(v.count)\n合计 \(Engines.fmt(sum))\n平均 \(Engines.fmt(mean))\n中位数 \(Engines.fmt(median))\n标准差 \(Engines.fmt(sd))\n最小 \(Engines.fmt(v.first!))　最大 \(Engines.fmt(v.last!))",
                   "n \(v.count)\nSum \(Engines.fmt(sum))\nMean \(Engines.fmt(mean))\nMedian \(Engines.fmt(median))\nSD \(Engines.fmt(sd))\nMin \(Engines.fmt(v.first!))　Max \(Engines.fmt(v.last!))")
    }

    // MARK: - 正态分布

    private static func erf(_ x: Double) -> Double {
        let t = 1 / (1 + 0.3275911 * abs(x))
        let y = 1 - (((((1.061405429 * t - 1.453152027) * t) + 1.421413741) * t - 0.284496736) * t + 0.254829592) * t * exp(-x * x)
        return x >= 0 ? y : -y
    }

    static func normal(_ xS: String, _ meanS: String, _ sdS: String) -> String {
        guard let x = Engines.num(xS), let m = Engines.num(meanS), let s = Engines.num(sdS), s > 0 else {
            return L.t("请填 x、均值、标准差（标准差要大于 0）", "Enter x, mean and a standard deviation > 0")
        }
        let z = (x - m) / s
        let pdf = exp(-0.5 * z * z) / (s * (2 * .pi).squareRoot())
        let cdf = 0.5 * (1 + erf(z / sqrt(2.0)))
        return L.t("z = \(String(format: "%.4f", z))\n概率密度 \(String(format: "%.6f", pdf))\nP(X ≤ x) = \(String(format: "%.4f", cdf))\nP(X > x) = \(String(format: "%.4f", 1 - cdf))",
                   "z = \(String(format: "%.4f", z))\nPDF \(String(format: "%.6f", pdf))\nP(X ≤ x) = \(String(format: "%.4f", cdf))\nP(X > x) = \(String(format: "%.4f", 1 - cdf))")
    }

    // MARK: - 相关与回归

    static func correlation(_ xs: String, _ ys: String) -> String {
        let a = list(xs), b = list(ys)
        guard a.count == b.count, a.count >= 2 else {
            return L.t("两组数据个数要一样，且至少 2 个", "Both series need the same length, at least 2")
        }
        let n = Double(a.count)
        let ma = a.reduce(0, +) / n, mb = b.reduce(0, +) / n
        var num = 0.0, da = 0.0, db = 0.0
        for i in 0..<a.count {
            num += (a[i] - ma) * (b[i] - mb)
            da += pow(a[i] - ma, 2)
            db += pow(b[i] - mb, 2)
        }
        let r = num / (da * db).squareRoot()
        var level = L.t("几乎不相关", "very weak")
        let ar = abs(r)
        if ar >= 0.8 { level = L.t("强相关", "strong") }
        else if ar >= 0.5 { level = L.t("中等相关", "moderate") }
        else if ar >= 0.3 { level = L.t("弱相关", "weak") }
        return L.t("皮尔逊相关系数 r = \(String(format: "%.4f", r))\n判定：\(level)\nr² = \(String(format: "%.4f", r * r))",
                   "Pearson r = \(String(format: "%.4f", r))\nStrength: \(level)\nr² = \(String(format: "%.4f", r * r))")
    }

    static func regression(_ xs: String, _ ys: String) -> String {
        let a = list(xs), b = list(ys)
        guard a.count == b.count, a.count >= 2 else {
            return L.t("两组数据个数要一样，且至少 2 个", "Both series need the same length, at least 2")
        }
        let n = Double(a.count)
        let mx = a.reduce(0, +) / n, my = b.reduce(0, +) / n
        var sxy = 0.0, sxx = 0.0
        for i in 0..<a.count {
            sxy += (a[i] - mx) * (b[i] - my)
            sxx += pow(a[i] - mx, 2)
        }
        guard sxx != 0 else { return L.t("x 全都一样，拟合不出来", "All x are identical — can't fit") }
        let slope = sxy / sxx
        let intercept = my - slope * mx
        return L.t("拟合直线 y = \(String(format: "%.4f", slope))x + \(String(format: "%.4f", intercept))\n斜率 \(String(format: "%.4f", slope))，截距 \(String(format: "%.4f", intercept))",
                   "y = \(String(format: "%.4f", slope))x + \(String(format: "%.4f", intercept))\nslope \(String(format: "%.4f", slope)), intercept \(String(format: "%.4f", intercept))")
    }

    // MARK: - 信息熵

    static func entropy(_ text: String) -> String {
        guard !text.isEmpty else { return L.t("先粘一段文本", "Paste some text first") }
        var counts: [Character: Int] = [:]
        for ch in text { counts[ch, default: 0] += 1 }
        let n = Double(text.count)
        var h = 0.0
        for (_, c) in counts {
            let p = Double(c) / n
            h -= p * log2(p)
        }
        return L.t("字符数 \(text.count)，不同字符 \(counts.count)\n信息熵 \(String(format: "%.3f", h)) bit/字符\n理论最短 \(String(format: "%.0f", h * n / 8)) 字节",
                   "Characters \(text.count), distinct \(counts.count)\nEntropy \(String(format: "%.3f", h)) bit/char\nTheoretical minimum \(String(format: "%.0f", h * n / 8)) bytes")
    }

    // MARK: - 文本处理

    static func dedupe(_ text: String) -> String {
        var seen = Set<String>()
        let lines = text.components(separatedBy: "\n").filter { seen.insert($0).inserted }
        return lines.joined(separator: "\n")
    }

    static func fullwidth(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            var out = ""
            for ch in text {
                if let s = ch.unicodeScalars.first, s.value >= 0xFF01, s.value <= 0xFF5E {
                    out.append(Character(UnicodeScalar(s.value - 0xFEE0)!))
                } else if ch == "　" {
                    out.append(" ")
                } else {
                    out.append(ch)
                }
            }
            return out
        }
        var out = ""
        for ch in text {
            if let s = ch.unicodeScalars.first, s.value >= 0x21, s.value <= 0x7E {
                out.append(Character(UnicodeScalar(s.value + 0xFEE0)!))
            } else if ch == " " {
                out.append("　")
            } else {
                out.append(ch)
            }
        }
        return out
    }

    static func diff(_ a: String, _ b: String) -> String {
        let xs = a.components(separatedBy: "\n")
        let ys = b.components(separatedBy: "\n")
        var dp = Array(repeating: Array(repeating: 0, count: ys.count + 1), count: xs.count + 1)
        for i in stride(from: xs.count - 1, through: 0, by: -1) {
            for j in stride(from: ys.count - 1, through: 0, by: -1) {
                dp[i][j] = xs[i] == ys[j] ? dp[i + 1][j + 1] + 1 : max(dp[i + 1][j], dp[i][j + 1])
            }
        }
        var out: [String] = []
        var i = 0, j = 0
        while i < xs.count && j < ys.count {
            if xs[i] == ys[j] {
                out.append("  " + xs[i])
                i += 1; j += 1
            } else if dp[i + 1][j] >= dp[i][j + 1] {
                out.append("- " + xs[i])
                i += 1
            } else {
                out.append("+ " + ys[j])
                j += 1
            }
        }
        while i < xs.count { out.append("- " + xs[i]); i += 1 }
        while j < ys.count { out.append("+ " + ys[j]); j += 1 }
        if out.count > 300 { out = Array(out.prefix(300)) + [L.t("…太长了，只显示前 300 行", "…too long, first 300 lines only")] }
        let plus = out.filter { $0.hasPrefix("+ ") }.count
        let minus = out.filter { $0.hasPrefix("- ") }.count
        return L.t("新增 \(plus) 行，删除 \(minus) 行\n\n", "+\(plus) / -\(minus)\n\n") + out.joined(separator: "\n")
    }

    static func tableText(_ text: String, _ mode: String) -> String {
        let m = mode.trimmingCharacters(in: .whitespaces).lowercased()
        let rows = text.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if m == "md" {
            guard let first = rows.first else { return L.t("先粘 CSV", "Paste CSV first") }
            let head = first.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            var out = ["| " + head.joined(separator: " | ") + " |",
                       "|" + head.map { _ in " --- |" }.joined()]
            for r in rows.dropFirst() {
                let cells = r.split(separator: ",", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
                out.append("| " + cells.joined(separator: " | ") + " |")
            }
            return out.joined(separator: "\n")
        }
        // Markdown 表格 → CSV
        var out: [String] = []
        for r in rows {
            guard r.contains("|") else { continue }
            if r.replacingOccurrences(of: " ", with: "").allSatisfy({ $0 == "|" || $0 == "-" || $0 == ":" }) { continue }
            let cells = r.split(separator: "|", omittingEmptySubsequences: false)
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            out.append(cells.joined(separator: ","))
        }
        return out.isEmpty ? L.t("没找到表格行", "No table rows found") : out.joined(separator: "\n")
    }

    static func lorem(_ countS: String) -> String {
        let n = max(1, min(10, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 3))
        let pool = [
            "lorem ipsum dolor sit amet, consectetur adipiscing elit",
            "sed do eiusmod tempor incididunt ut labore et dolore magna aliqua",
            "ut enim ad minim veniam, quis nostrud exercitation ullamco laboris",
            "duis aute irure dolor in reprehenderit in voluptate velit esse cillum",
            "excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia",
            "deserunt mollit anim id est laborum, sed ut perspiciatis unde omnis iste"
        ]
        return (0..<n).map { _ in pool[Int.random(in: 0..<pool.count)].capitalized + "." }.joined(separator: "\n\n")
    }

    static func typo(_ text: String) -> String {
        var lines: [String] = []
        for raw in text.components(separatedBy: "\n") {
            var line = raw.replacingOccurrences(of: "　", with: " ")
            while line.contains("  ") { line = line.replacingOccurrences(of: "  ", with: " ") }
            lines.append(line.trimmingCharacters(in: .whitespaces))
        }
        return lines.joined(separator: "\n")
    }

    static func naming(_ text: String, _ style: String) -> String {
        let words = text.split { !$0.isLetter && !$0.isNumber }.map { String($0).lowercased() }
        guard !words.isEmpty else { return L.t("先填一个词组", "Enter some words first") }
        switch style.trimmingCharacters(in: .whitespaces).lowercased() {
        case "snake": return words.joined(separator: "_")
        case "kebab": return words.joined(separator: "-")
        case "constant": return words.joined(separator: "_").uppercased()
        case "pascal": return words.map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        default:
            let head = words[0]
            return head + words.dropFirst().map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined()
        }
    }

    static func fake(_ kind: String, _ countS: String) -> String {
        let n = max(1, min(50, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 5))
        let surnames = ["王", "李", "张", "刘", "陈", "杨", "赵", "周", "吴", "徐"]
        let given = ["梓涵", "子墨", "雨桐", "浩然", "思远", "静怡", "宇航", "若曦", "一鸣", "嘉宁"]
        let domains = ["example.com", "mail.com", "test.cn"]
        let k = kind.trimmingCharacters(in: .whitespaces).lowercased()

        var out: [String] = []
        for _ in 0..<n {
            if k.contains("邮箱") || k.contains("mail") {
                let user = ["kai", "lin", "momo", "sunny", "coder", "jay", "nova", "leo"][Int.random(in: 0..<8)]
                out.append("\(user)\(Int.random(in: 100...999))@\(domains[Int.random(in: 0..<domains.count)])")
            } else if k.contains("手机") || k.contains("phone") {
                let prefix = ["138", "139", "150", "151", "176", "186", "199"]
                out.append(prefix[Int.random(in: 0..<prefix.count)] + String(format: "%08d", Int.random(in: 0...99999999)))
            } else if k.contains("身份") || k.contains("id") {
                let area = ["110101", "310104", "440305", "510107", "320102"]
                out.append(area[Int.random(in: 0..<area.count)] + String(format: "%04d%02d%02d", Int.random(in: 1960...2006), Int.random(in: 1...12), Int.random(in: 1...28)) + String(format: "%04d", Int.random(in: 0...9999)))
            } else if k.contains("地址") || k.contains("address") {
                let cities = ["北京市朝阳区", "上海市徐汇区", "广州市天河区", "成都市武侯区", "杭州市西湖区"]
                out.append(cities[Int.random(in: 0..<cities.count)] + "某某路" + "\(Int.random(in: 1...200))" + "号")
            } else {
                out.append(surnames[Int.random(in: 0..<surnames.count)] + given[Int.random(in: 0..<given.count)])
            }
        }
        return out.joined(separator: "\n")
    }

    static func mask(_ text: String, _ kind: String) -> String {
        let k = kind.trimmingCharacters(in: .whitespaces).lowercased()
        let lines = text.components(separatedBy: "\n")
        return lines.map { line -> String in
            if k.contains("手机") || k.contains("phone") {
                let digits = line.filter { $0.isNumber }
                guard digits.count == 11 else { return line }
                return String(digits.prefix(3)) + "****" + String(digits.suffix(4))
            }
            if k.contains("邮箱") || k.contains("mail") {
                let parts = line.split(separator: "@")
                guard parts.count == 2, parts[0].count > 2 else { return "***@" + (parts.count == 2 ? parts[1] : "***") }
                return String(parts[0].prefix(1)) + "***@" + parts[1]
            }
            if k.contains("身份") || k.contains("id") {
                let digits = line.filter { $0.isNumber || $0 == "X" || $0 == "x" }
                guard digits.count == 18 else { return line }
                return String(digits.prefix(6)) + "********" + String(digits.suffix(4))
            }
            if k.contains("姓名") || k.contains("name") {
                guard line.count >= 2 else { return "*" }
                return String(line.prefix(1)) + String(repeating: "*", count: line.count - 1)
            }
            return line
        }.joined(separator: "\n")
    }

    // MARK: - 编码与安全

    private static let b32 = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

    static func base32(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            let s = text.uppercased().replacingOccurrences(of: "=", with: "")
            var bits = 0, value = 0
            var out = [UInt8]()
            for ch in s {
                guard let idx = b32.firstIndex(of: ch) else { continue }
                value = value << 5 | b32.distance(from: b32.startIndex, to: idx)
                bits += 5
                if bits >= 8 {
                    bits -= 8
                    out.append(UInt8((value >> bits) & 0xFF))
                }
            }
            return String(data: Data(out), encoding: .utf8) ?? L.t("解码失败", "Decode failed")
        }
        let data = Array(text.utf8)
        var out = ""
        var bits = 0, value = 0
        for byte in data {
            value = value << 8 | Int(byte)
            bits += 8
            while bits >= 5 {
                bits -= 5
                let idx = (value >> bits) & 0x1F
                out.append(Array(b32)[idx])
            }
        }
        if bits > 0 {
            let idx = (value << (5 - bits)) & 0x1F
            out.append(Array(b32)[idx])
        }
        while out.count % 8 != 0 { out.append("=") }
        return out
    }

    private static let b58 = Array("123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz")

    static func base58(_ text: String, _ mode: String) -> String {
        let data = Array(text.utf8)
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            var num = [UInt8]()
            for ch in text {
                guard let idx = b58.firstIndex(of: ch) else { continue }
                var carry = idx
                for k in 0..<num.count {
                    carry += Int(num[k]) * 58
                    num[k] = UInt8(carry & 0xFF)
                    carry >>= 8
                }
                while carry > 0 {
                    num.append(UInt8(carry & 0xFF))
                    carry >>= 8
                }
            }
            var bytes = Array(num.reversed())
            let zeros = text.prefix { $0 == "1" }.count
            bytes = Array(repeating: 0, count: zeros) + bytes
            return String(data: Data(bytes), encoding: .utf8) ?? L.t("解码失败", "Decode failed")
        }
        var num = [UInt8]()
        for byte in data {
            var carry = Int(byte)
            for k in 0..<num.count {
                carry += Int(num[k]) << 8
                num[k] = UInt8(carry % 58)
                carry /= 58
            }
            while carry > 0 {
                num.append(UInt8(carry % 58))
                carry /= 58
            }
        }
        let zeros = data.prefix { $0 == 0 }.count
        var out = String(repeating: "1", count: zeros)
        for v in num.reversed() { out.append(b58[Int(v)]) }
        return out
    }

    static func hex(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            let clean = text.filter { $0.isHexDigit }
            guard clean.count % 2 == 0 else { return L.t("十六进制位数要是偶数", "Hex length must be even") }
            var bytes = [UInt8]()
            var i = clean.startIndex
            while i < clean.endIndex {
                let next = clean.index(i, offsetBy: 2)
                guard let b = UInt8(clean[i..<next], radix: 16) else { return L.t("不是合法的十六进制", "Invalid hex") }
                bytes.append(b)
                i = next
            }
            return String(data: Data(bytes), encoding: .utf8) ?? text
        }
        return text.utf8.map { String(format: "%02X", $0) }.joined(separator: " ")
    }

    static func jwt(_ token: String) -> String {
        let parts = token.trimmingCharacters(in: .whitespacesAndNewlines).components(separatedBy: ".")
        guard parts.count >= 2 else { return L.t("JWT 应该有三段，用点分开", "A JWT has three dot-separated parts") }
        func decode(_ s: String) -> String {
            var b = s.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
            while b.count % 4 != 0 { b += "=" }
            guard let d = Data(base64Encoded: b) else { return L.t("解不开", "Can't decode") }
            if let obj = try? JSONSerialization.jsonObject(with: d),
               let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let out = String(data: pretty, encoding: .utf8) {
                return out
            }
            return String(data: d, encoding: .utf8) ?? ""
        }
        var lines = [L.t("— 头部 —", "— Header —"), decode(parts[0]),
                     L.t("— 载荷 —", "— Payload —"), decode(parts[1])]
        if parts.count == 3 {
            lines.append(L.t("— 签名 —", "— Signature —"))
            lines.append(parts[2])
            lines.append(L.t("（签名只解码不校验，需要密钥）", "(Signature is shown, not verified)"))
        }
        return lines.joined(separator: "\n")
    }

    static func aes(_ text: String, _ password: String, _ mode: String) -> String {
        guard !password.isEmpty else { return L.t("口令不能为空", "Password can't be empty") }
        let key = SymmetricKey(data: SHA256.hash(data: Data(password.utf8)))
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            guard let data = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)),
                  let box = try? AES.GCM.SealedBox(combined: data),
                  let open = try? AES.GCM.open(box, using: key),
                  let s = String(data: open, encoding: .utf8) else {
                return L.t("解不开：口令错了，或者这段不是这里加密的", "Can't open: wrong password, or not encrypted here")
            }
            return s
        }
        guard let sealed = try? AES.GCM.seal(Data(text.utf8), using: key),
              let combined = sealed.combined else {
            return L.t("加密失败", "Encryption failed")
        }
        return combined.base64EncodedString()
    }

    static func totp(_ secret: String) -> String {
        let clean = secret.uppercased().replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "=", with: "")
        var bits = 0, value = 0
        var keyBytes = [UInt8]()
        for ch in clean {
            guard let idx = b32.firstIndex(of: ch) else { continue }
            value = value << 5 | b32.distance(from: b32.startIndex, to: idx)
            bits += 5
            if bits >= 8 {
                bits -= 8
                keyBytes.append(UInt8((value >> bits) & 0xFF))
            }
        }
        guard !keyBytes.isEmpty else { return L.t("密钥要是 Base32（比如 2FA 密钥）", "Secret must be Base32 (like a 2FA key)") }
        let counter = UInt64(Date().timeIntervalSince1970 / 30)
        var msg = counter.bigEndian
        let msgData = Data(bytes: &msg, count: 8)
        let mac = HMAC<Insecure.SHA1>.authenticationCode(for: msgData, using: SymmetricKey(data: Data(keyBytes)))
        let hash = Array(mac)
        let offset = Int(hash[hash.count - 1] & 0x0F)
        let code = (UInt32(hash[offset] & 0x7F) << 24)
            | (UInt32(hash[offset + 1]) << 16)
            | (UInt32(hash[offset + 2]) << 8)
            | UInt32(hash[offset + 3])
        let value6 = code % 1000000
        let remain = 30 - Int(Date().timeIntervalSince1970.truncatingRemainder(dividingBy: 30))
        return L.t("\(String(format: "%06d", value6))\n\(remain) 秒后刷新", "\(String(format: "%06d", value6))\nrefreshes in \(remain)s")
    }

    // MARK: - 网络

    static func ipv4(_ cidr: String) -> String {
        let parts = cidr.trimmingCharacters(in: .whitespaces).split(separator: "/")
        guard parts.count == 2,
              let prefix = Int(parts[1]), (0...32).contains(prefix) else {
            return L.t("写成 192.168.1.10/24 这样", "Write it like 192.168.1.10/24")
        }
        let octets = parts[0].split(separator: ".").compactMap { UInt32($0) }
        guard octets.count == 4, octets.allSatisfy({ $0 <= 255 }) else {
            return L.t("IP 段要在 0-255 之间", "Each octet must be 0-255")
        }
        let ip = (octets[0] << 24) | (octets[1] << 16) | (octets[2] << 8) | octets[3]
        let mask: UInt32 = prefix == 0 ? 0 : ~UInt32(0) << (32 - prefix)
        let network = ip & mask
        let broadcast = network | ~mask
        func str(_ v: UInt32) -> String {
            "\(v >> 24).\((v >> 16) & 0xFF).\((v >> 8) & 0xFF).\(v & 0xFF)"
        }
        let hosts: UInt64 = prefix >= 31 ? (prefix == 32 ? 1 : 2) : UInt64(1) << (32 - prefix) - 2
        return L.t("网络地址 \(str(network))\n广播地址 \(str(broadcast))\n子网掩码 \(str(mask))\n可用主机 \(hosts) 个\n地址段 \(str(network)) – \(str(broadcast))",
                   "Network \(str(network))\nBroadcast \(str(broadcast))\nMask \(str(mask))\nUsable hosts \(hosts)\nRange \(str(network)) – \(str(broadcast))")
    }

    static func http(_ raw: String) -> String {
        let lines = raw.components(separatedBy: "\n")
        guard let first = lines.first, first.contains("HTTP/") || first.contains("GET ") || first.contains("POST ") else {
            return L.t("粘一个完整请求头，第一行像 GET / HTTP/1.1", "Paste a full request; first line like GET / HTTP/1.1")
        }
        var out = [L.t("请求行：\(first)", "Request line: \(first)")]
        var headers: [(String, String)] = []
        for line in lines.dropFirst() {
            if line.trimmingCharacters(in: .whitespaces).isEmpty { break }
            let kv = line.split(separator: ":", maxSplits: 1)
            if kv.count == 2 {
                headers.append((kv[0].trimmingCharacters(in: .whitespaces), kv[1].trimmingCharacters(in: .whitespaces)))
            }
        }
        out.append(L.t("请求头 \(headers.count) 个", "\(headers.count) headers"))
        for (k, v) in headers { out.append("  \(k): \(v)") }
        if let body = headers.first(where: { $0.0.lowercased() == "content-length" }) {
            out.append(L.t("声明正文长度 \(body.1) 字节", "Content-Length: \(body.1) bytes"))
        }
        return out.joined(separator: "\n")
    }

    static func ua(_ s: String) -> String {
        let t = s
        var items: [String] = []
        func match(_ pattern: String, _ label: String) {
            if t.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil {
                items.append(label)
            }
        }
        match("Edg/", "Edge")
        match("OPR/", "Opera")
        match("Firefox/", "Firefox")
        match("Chrome/", "Chrome")
        match("Safari/", "Safari")
        match("iPhone", "iPhone")
        match("iPad", "iPad")
        match("Android", "Android")
        match("Windows NT", "Windows")
        match("Mac OS X", "macOS")
        match("Linux", "Linux")
        match("MicroMessenger", L.t("微信内置浏览器", "WeChat browser"))
        guard !items.isEmpty else { return L.t("看不出是什么客户端", "Can't identify the client") }
        return L.t("浏览器 / 系统：\n", "Browser / OS:\n") + items.joined(separator: " · ")
    }

    private static let mimeTable: [(String, String)] = [
        ("jpg/jpeg", "image/jpeg"), ("png", "image/png"), ("gif", "image/gif"),
        ("webp", "image/webp"), ("svg", "image/svg+xml"), ("heic", "image/heic"),
        ("mp4", "video/mp4"), ("mov", "video/quicktime"), ("m4a", "audio/mp4"),
        ("mp3", "audio/mpeg"), ("wav", "audio/wav"), ("pdf", "application/pdf"),
        ("zip", "application/zip"), ("rar", "application/vnd.rar"),
        ("7z", "application/x-7z-compressed"), ("json", "application/json"),
        ("xml", "application/xml"), ("html", "text/html"), ("css", "text/css"),
        ("js", "text/javascript"), ("txt", "text/plain"), ("csv", "text/csv"),
        ("md", "text/markdown"), ("apk", "application/vnd.android.package-archive"),
        ("ipa", "application/octet-stream"), ("docx", "application/vnd.openxmlformats-officedocument.wordprocessingml.document"),
        ("xlsx", "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"),
        ("pptx", "application/vnd.openxmlformats-officedocument.presentationml.presentation"),
        ("ttf", "font/ttf"), ("woff2", "font/woff2")
    ]

    static func mime(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased().replacingOccurrences(of: ".", with: "")
        let hits = mimeTable.filter { $0.0.contains(key) || $0.1.contains(key) }
        guard !hits.isEmpty else { return L.t("没查到，试试 jpg、pdf、json 这样的扩展名", "Not found — try an extension like jpg, pdf, json") }
        return hits.prefix(8).map { "\($0.0)  →  \($0.1)" }.joined(separator: "\n")
    }

    private static let portTable: [(Int, String)] = [
        (20, "FTP-data"), (21, "FTP"), (22, "SSH"), (23, "Telnet"), (25, "SMTP"),
        (53, "DNS"), (67, "DHCP"), (80, "HTTP"), (110, "POP3"), (123, "NTP"),
        (143, "IMAP"), (161, "SNMP"), (443, "HTTPS"), (445, "SMB"), (465, "SMTPS"),
        (587, "SMTP-submission"), (993, "IMAPS"), (995, "POP3S"), (1433, "SQL Server"),
        (1521, "Oracle"), (2049, "NFS"), (2375, "Docker"), (2376, "Docker TLS"),
        (3000, "Dev server"), (3306, "MySQL"), (3389, "RDP"), (5432, "PostgreSQL"),
        (5900, "VNC"), (6379, "Redis"), (8080, "HTTP-alt"), (8443, "HTTPS-alt"),
        (9200, "Elasticsearch"), (27017, "MongoDB")
    ]

    static func ports(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        if key.isEmpty {
            return portTable.map { "\($0.0)  \($0.1)" }.joined(separator: "\n")
        }
        if let n = Int(key) {
            let hit = portTable.first { $0.0 == n }
            return hit.map { "\($0.0)  \($0.1)" } ?? L.t("\(n) 没在常用表里", "\(n) is not in the common table")
        }
        let hits = portTable.filter { $0.1.lowercased().contains(key) }
        return hits.isEmpty ? L.t("没查到", "Not found") : hits.map { "\($0.0)  \($0.1)" }.joined(separator: "\n")
    }

    // MARK: - Cron

    static func cron(_ expr: String) -> String {
        let fields = expr.split(separator: " ").map(String.init)
        guard fields.count == 5 else {
            return L.t("标准 cron 是 5 段：分 时 日 月 周", "Standard cron has 5 fields: min hour dom month dow")
        }
        func expand(_ field: String, _ range: ClosedRange<Int>) -> Set<Int>? {
            var set = Set<Int>()
            for part in field.split(separator: ",") {
                if part == "*" {
                    range.forEach { set.insert($0) }
                } else if part.hasPrefix("*/") {
                    guard let step = Int(part.dropFirst(2)), step > 0 else { return nil }
                    for v in range where v % step == 0 { set.insert(v) }
                } else if part.contains("-") {
                    let b = part.split(separator: "-").compactMap { Int($0) }
                    guard b.count == 2 else { return nil }
                    for v in b[0]...b[1] where range.contains(v) { set.insert(v) }
                } else if let v = Int(part), range.contains(v) {
                    set.insert(v)
                } else {
                    return nil
                }
            }
            return set
        }
        guard let mins = expand(fields[0], 0...59),
              let hours = expand(fields[1], 0...23),
              let doms = expand(fields[2], 1...31),
              let months = expand(fields[3], 1...12),
              let dows = expand(fields[4], 0...6) else {
            return L.t("字段值超出范围", "A field is out of range")
        }
        let cal = Calendar.current
        var runs: [String] = []
        var cursor = Date()
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd HH:mm EEE"
        fmt.locale = Locale(identifier: "en_US_POSIX")
        let limit = Date().addingTimeInterval(400 * 86400)
        while runs.count < 5 && cursor < limit {
            guard let next = cal.date(byAdding: .minute, value: 1, to: cursor) else { break }
            cursor = next
            let c = cal.dateComponents([.minute, .hour, .day, .month, .weekday], from: cursor)
            let dow = (c.weekday ?? 1) - 1
            if mins.contains(c.minute ?? -1), hours.contains(c.hour ?? -1),
               doms.contains(c.day ?? -1), months.contains(c.month ?? -1), dows.contains(dow) {
                runs.append(fmt.string(from: cursor))
            }
        }
        if runs.isEmpty { return L.t("未来一年内没有匹配时间", "No matching time within a year") }
        return L.t("接下来 5 次：\n", "Next 5 runs:\n") + runs.joined(separator: "\n")
    }

    // MARK: - SQL

    static func sql(_ input: String) -> String {
        let words = input.replacingOccurrences(of: "\n", with: " ").split(separator: " ").map(String.init)
        let upper = ["SELECT", "FROM", "WHERE", "GROUP", "ORDER", "HAVING", "LIMIT",
                     "INSERT", "VALUES", "UPDATE", "SET", "DELETE", "LEFT", "RIGHT",
                     "INNER", "JOIN", "ON", "AND", "OR", "UNION", "BY", "INTO"]
        var tokens: [String] = []
        for w in words {
            let u = w.uppercased().trimmingCharacters(in: .punctuationCharacters)
            tokens.append(upper.contains(u) ? u : w)
        }
        let starts: Set<String> = ["SELECT", "FROM", "WHERE", "GROUP", "ORDER", "HAVING",
                                   "LIMIT", "INSERT", "VALUES", "UPDATE", "SET", "DELETE",
                                   "LEFT", "RIGHT", "INNER", "JOIN", "UNION"]
        let joins: Set<String> = ["ON", "AND", "OR"]
        var lines: [String] = []
        var current = ""
        func flush() {
            if !current.isEmpty { lines.append(current); current = "" }
        }
        var i = 0
        while i < tokens.count {
            let t = tokens[i]
            if starts.contains(t) || joins.contains(t) {
                flush()
                var head = t
                // GROUP BY / ORDER BY / UNION ALL 合成一句
                if (t == "GROUP" || t == "ORDER") && i + 1 < tokens.count && tokens[i + 1] == "BY" {
                    head += " BY"; i += 1
                } else if t == "UNION" && i + 1 < tokens.count && tokens[i + 1] == "ALL" {
                    head += " ALL"; i += 1
                }
                current = (starts.contains(t) ? "" : "  ") + head
            } else {
                current += (current.isEmpty ? "" : " ") + t
            }
            i += 1
        }
        flush()
        return lines.joined(separator: "\n")
    }

    // MARK: - 时间

    private static let cities: [(String, String, Int)] = [
        ("北京", "Beijing", 8), ("东京", "Tokyo", 9), ("首尔", "Seoul", 9),
        ("新加坡", "Singapore", 8), ("迪拜", "Dubai", 4), ("莫斯科", "Moscow", 3),
        ("柏林", "Berlin", 1), ("巴黎", "Paris", 1), ("伦敦", "London", 0),
        ("纽约", "New York", -5), ("芝加哥", "Chicago", -6), ("洛杉矶", "Los Angeles", -8),
        ("悉尼", "Sydney", 10), ("奥克兰", "Auckland", 12)
    ]

    private static func zoneName(_ offset: Int) -> String {
        let sign = offset >= 0 ? "+" : "-"
        return "UTC\(sign)\(abs(offset))"
    }

    static func worldClock(_ query: String) -> String {
        let q = query.trimmingCharacters(in: .whitespaces).lowercased()
        let now = Date()
        let fmt = DateFormatter()
        fmt.dateFormat = "MM-dd HH:mm"
        fmt.locale = Locale(identifier: "en_US_POSIX")
        fmt.timeZone = TimeZone(secondsFromGMT: 0)
        let base = now.timeIntervalSince1970
        let filtered = q.isEmpty ? cities : cities.filter { $0.0.contains(q) || $0.1.lowercased().contains(q) }
        let target = filtered.isEmpty ? cities : filtered
        return target.map { c in
            let d = Date(timeIntervalSince1970: base + Double(c.2) * 3600)
            let t = fmt.string(from: d)
            return "\(L.t(c.0, c.1))  \(t)  \(zoneName(c.2))"
        }.joined(separator: "\n")
    }

    static func tzConvert(_ time: String, _ fromS: String, _ toS: String) -> String {
        let parts = time.trimmingCharacters(in: .whitespaces).split(separator: ":")
        guard parts.count == 2, let h = Int(parts[0]), let m = Int(parts[1]),
              let from = Int(fromS.trimmingCharacters(in: .whitespaces)),
              let to = Int(toS.trimmingCharacters(in: .whitespaces)) else {
            return L.t("时间写成 09:30，时区填整数偏移，比如 8、0、-5", "Time like 09:30; offsets as integers like 8, 0, -5")
        }
        let total = (h * 60 + m + (to - from) * 60 + 24 * 60 * 2) % (24 * 60)
        let th = total / 60, tm = total % 60
        let dayShift = (h * 60 + m + (to - from) * 60) / (24 * 60)
        var note = ""
        if dayShift > 0 { note = L.t("（次日）", " (next day)") }
        if dayShift < 0 { note = L.t("（前一天）", " (previous day)") }
        return L.t("\(time) \(zoneName(from)) → \(String(format: "%02d:%02d", th, tm)) \(zoneName(to))\(note)",
                   "\(time) \(zoneName(from)) → \(String(format: "%02d:%02d", th, tm)) \(zoneName(to))\(note)")
    }

    static func workhours(_ start: String, _ end: String, _ breakS: String) -> String {
        func minutes(_ s: String) -> Int? {
            let p = s.trimmingCharacters(in: .whitespaces).split(separator: ":")
            guard p.count == 2, let h = Int(p[0]), let m = Int(p[1]) else { return nil }
            return h * 60 + m
        }
        guard let a = minutes(start), let b = minutes(end) else {
            return L.t("时间写成 09:00 这样", "Write times like 09:00")
        }
        let brk = Int(breakS.trimmingCharacters(in: .whitespaces)) ?? 60
        var diff = b - a
        if diff < 0 { diff += 24 * 60 }
        let work = max(0, diff - brk)
        return L.t("在岗 \(diff / 60) 小时 \(diff % 60) 分\n扣除休息 \(brk) 分\n实际工作 \(work / 60) 小时 \(work % 60) 分\n按 8 小时制算 \(String(format: "%.2f", Double(work) / 480)) 天",
                   "On site \(diff / 60)h \(diff % 60)m\nBreak \(brk)m\nWork \(work / 60)h \(work % 60)m\n\(String(format: "%.2f", Double(work) / 480)) days of 8h")
    }

    static func weekNo(_ s: String) -> String {
        guard let d = date(s) else {
            return L.t("日期写成 2026-12-13 这样", "Write the date like 2026-12-13")
        }
        var cal = Calendar(identifier: .iso8601)
        cal.timeZone = TimeZone.current
        let week = cal.component(.weekOfYear, from: d)
        let year = cal.component(.yearForWeekOfYear, from: d)
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: d) ?? 0
        let weekday = cal.component(.weekday, from: d)
        let names = ["", "周一", "周二", "周三", "周四", "周五", "周六", "周日"]
        let enNames = ["", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
        let left = 7 - (dayOfYear - 1) % 7
        return L.t("\(year) 年第 \(week) 周 · \(names[weekday])\n当年第 \(dayOfYear) 天\n本周还剩 \(left) 天",
                   "\(year) W\(week) · \(enNames[weekday])\nDay \(dayOfYear) of the year\n\(left) days left this week")
    }

    static func ledger(_ text: String) -> String {
        let parts = text.components(separatedBy: CharacterSet(charactersIn: ",，、;；\n "))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        var total = 0
        for p in parts {
            let hm = p.split(separator: ":")
            if hm.count == 2, let h = Int(hm[0]), let m = Int(hm[1]) {
                total += h * 60 + m
            } else if let minutes = Int(p) {
                total += minutes
            }
        }
        guard total > 0 else { return L.t("填 1:30 或 90 这样的时长，用逗号分开", "Enter durations like 1:30 or 90, comma separated") }
        return L.t("合计 \(total / 60) 小时 \(total % 60) 分\n按 8 小时工作日 = \(String(format: "%.2f", Double(total) / 480)) 天\n条目 \(parts.count) 条",
                   "Total \(total / 60)h \(total % 60)m\n\(String(format: "%.2f", Double(total) / 480)) workdays of 8h\n\(parts.count) entries")
    }

    static func sleepCycle(_ timeS: String) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        f.locale = Locale(identifier: "en_US_POSIX")
        guard let t = f.date(from: timeS.trimmingCharacters(in: .whitespaces)) else {
            return L.t("时间写成 23:30 这样", "Write the time like 23:30")
        }
        let cal = Calendar.current
        let comps = cal.dateComponents([.hour, .minute], from: t)
        let base = (comps.hour ?? 23) * 60 + (comps.minute ?? 0) + 15
        var lines = [L.t("按 90 分钟一个周期，含 15 分钟入睡：", "90-minute cycles, plus 15 min to fall asleep:")]
        for i in 1...5 {
            let m = (base + i * 90) % (24 * 60)
            lines.append(String(format: "%d 个周期：%02d:%02d", i, m / 60, m % 60))
        }
        return lines.joined(separator: "\n")
    }

    static func birthday(_ s: String) -> String {
        guard let d = date(s) else {
            return L.t("日期写成 2008-05-20 这样", "Write the date like 2008-05-20")
        }
        let cal = Calendar.current
        let now = Date()
        var comps = cal.dateComponents([.month, .day], from: d)
        comps.year = cal.component(.year, from: now)
        var next = cal.date(from: comps) ?? now
        if next < cal.startOfDay(for: now) {
            comps.year = cal.component(.year, from: now) + 1
            next = cal.date(from: comps) ?? now
        }
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: now), to: cal.startOfDay(for: next)).day ?? 0
        let age = cal.dateComponents([.year], from: d, to: now).year ?? 0
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return L.t("下次生日 \(f.string(from: next))，还有 \(days) 天\n今年 \(age + (days == 0 ? 1 : 0)) 岁",
                   "Next birthday \(f.string(from: next)) in \(days) days\nTurning \(age + (days == 0 ? 1 : 0))")
    }

    // MARK: - 健康

    private static let foodTable: [(String, Int)] = [
        ("米饭", 116), ("面条", 110), ("馒头", 223), ("全麦面包", 246), ("鸡蛋", 144),
        ("鸡胸肉", 133), ("牛肉", 125), ("猪肉", 395), ("三文鱼", 208), ("牛奶", 54),
        ("酸奶", 72), ("苹果", 53), ("香蕉", 93), ("橙子", 48), ("西瓜", 31),
        ("西兰花", 36), ("土豆", 77), ("红薯", 99), ("豆腐", 82), ("坚果", 600),
        ("巧克力", 546), ("薯片", 548), ("可乐", 43), ("拿铁", 55), ("啤酒", 43)
    ]

    static func calories(_ food: String) -> String {
        let q = food.trimmingCharacters(in: .whitespaces)
        if q.isEmpty {
            return foodTable.map { "\($0.0)  \($0.1) kcal/100g" }.joined(separator: "\n")
        }
        let hits = foodTable.filter { $0.0.contains(q) }
        guard !hits.isEmpty else {
            return L.t("没查到，试试：米饭、鸡蛋、香蕉、拿铁", "Not found — try rice, egg, banana, latte")
        }
        return hits.map { "\($0.0)  \($0.1) kcal/100g" }.joined(separator: "\n")
    }

    static func macros(_ kcalS: String, _ pS: String, _ cS: String, _ fS: String) -> String {
        guard let kcal = Engines.num(kcalS), kcal > 0,
              let p = Engines.num(pS), let c = Engines.num(cS), let f = Engines.num(fS),
              p + c + f > 0 else {
            return L.t("请填总热量和三档比例", "Enter total kcal and the three ratios")
        }
        let sum = p + c + f
        let protein = kcal * p / sum / 4
        let carb = kcal * c / sum / 4
        let fat = kcal * f / sum / 9
        return L.t("蛋白质 \(String(format: "%.0f", protein)) g（\(String(format: "%.0f", kcal * p / sum)) kcal）\n碳水 \(String(format: "%.0f", carb)) g（\(String(format: "%.0f", kcal * c / sum)) kcal）\n脂肪 \(String(format: "%.0f", fat)) g（\(String(format: "%.0f", kcal * f / sum)) kcal）",
                   "Protein \(String(format: "%.0f", protein)) g (\(String(format: "%.0f", kcal * p / sum)) kcal)\nCarbs \(String(format: "%.0f", carb)) g (\(String(format: "%.0f", kcal * c / sum)) kcal)\nFat \(String(format: "%.0f", fat)) g (\(String(format: "%.0f", kcal * f / sum)) kcal)")
    }

    static func water(_ weightS: String) -> String {
        guard let w = Engines.num(weightS), w > 0 else {
            return L.t("填体重（kg）", "Enter your weight in kg")
        }
        let ml = w * 35
        return L.t("建议每天 \(String(format: "%.0f", ml)) ml\n约 \(String(format: "%.1f", ml / 250)) 杯（250 ml）\n运动日再加 500 ml 左右",
                   "About \(String(format: "%.0f", ml)) ml per day\n≈ \(String(format: "%.1f", ml / 250)) cups of 250 ml\nAdd ~500 ml on workout days")
    }

    static func heartRate(_ ageS: String) -> String {
        guard let age = Engines.num(ageS), age > 0, age < 120 else {
            return L.t("填年龄", "Enter your age")
        }
        let maxHR = 220 - age
        return L.t("最大心率约 \(Int(maxHR)) bpm\n热身区 50–60%：\(Int(maxHR * 0.5))–\(Int(maxHR * 0.6))\n燃脂区 60–70%：\(Int(maxHR * 0.6))–\(Int(maxHR * 0.7))\n有氧区 70–80%：\(Int(maxHR * 0.7))–\(Int(maxHR * 0.8))\n无氧区 80–90%：\(Int(maxHR * 0.8))–\(Int(maxHR * 0.9))",
                   "Max HR ≈ \(Int(maxHR)) bpm\nWarm-up 50–60%: \(Int(maxHR * 0.5))–\(Int(maxHR * 0.6))\nFat burn 60–70%: \(Int(maxHR * 0.6))–\(Int(maxHR * 0.7))\nAerobic 70–80%: \(Int(maxHR * 0.7))–\(Int(maxHR * 0.8))\nAnaerobic 80–90%: \(Int(maxHR * 0.8))–\(Int(maxHR * 0.9))")
    }

    static func recipe(_ servings: String, _ target: String, _ amount: String) -> String {
        guard let s = Engines.num(servings), s > 0,
              let t = Engines.num(target), t > 0,
              let a = Engines.num(amount) else {
            return L.t("填原份数、目标份数和一个用量", "Enter original servings, target servings and an amount")
        }
        let k = t / s
        return L.t("换算系数 ×\(String(format: "%.2f", k))\n\(amount) → \(Engines.fmt(a * k))\n水/油等液体按同样比例，盐和香料建议先放 \(String(format: "%.0f", k * 100))%",
                   "Factor ×\(String(format: "%.2f", k))\n\(amount) → \(Engines.fmt(a * k))\nScale salt and spices to about \(String(format: "%.0f", min(k, 1.5) * 100))%")
    }

    private static let caffeineTable: [(String, Int)] = [
        ("美式", 95), ("拿铁", 63), ("速溶", 60), ("冷萃", 150),
        ("红茶", 47), ("绿茶", 28), ("可乐", 34), ("能量饮料", 80), ("黑巧克力", 20)
    ]

    static func caffeine(_ drink: String, _ cupsS: String, _ hoursS: String) -> String {
        let q = drink.trimmingCharacters(in: .whitespaces)
        let per = caffeineTable.first { q.contains($0.0) }?.1 ?? 95
        let cups = Engines.num(cupsS) ?? 1
        let hours = Engines.num(hoursS) ?? 0
        let total = Double(per) * cups
        let remain = total * pow(0.5, hours / 5)
        return L.t("\(q.isEmpty ? "咖啡" : q) 每杯约 \(per) mg\n\(Engines.fmt(cups)) 杯 = \(Engines.fmt(total)) mg\n\(Engines.fmt(hours)) 小时后还剩约 \(String(format: "%.0f", remain)) mg（半衰期 5 小时）\n每日上限参考 400 mg",
                   "\(q.isEmpty ? "Coffee" : q) ≈ \(per) mg each\n\(Engines.fmt(cups)) cups = \(Engines.fmt(total)) mg\nAfter \(Engines.fmt(hours))h ≈ \(String(format: "%.0f", remain)) mg left (5h half-life)\nDaily limit reference: 400 mg")
    }

    static func alcohol(_ mlS: String, _ abvS: String, _ weightS: String) -> String {
        guard let ml = Engines.num(mlS), ml > 0,
              let abv = Engines.num(abvS), abv > 0,
              let w = Engines.num(weightS), w > 0 else {
            return L.t("填容量、酒精度和体重", "Enter volume, ABV and body weight")
        }
        let grams = ml * abv / 100 * 0.789
        let standard = grams / 10
        let bac = grams / (w * 0.68) / 10
        return L.t("纯酒精 \(String(format: "%.1f", grams)) g\n约 \(String(format: "%.1f", standard)) 个标准杯\n理论血液酒精浓度约 \(String(format: "%.2f", bac))‰（仅供参考，别拿来判断能不能开车）",
                   "Pure alcohol \(String(format: "%.1f", grams)) g\n≈ \(String(format: "%.1f", standard)) standard drinks\nEstimated BAC ≈ \(String(format: "%.2f", bac))‰ (reference only — never use this to decide about driving)")
    }

    static func sizeChart(_ kind: String) -> String {
        let k = kind.trimmingCharacters(in: .whitespaces).lowercased()
        if k.contains("鞋") || k.contains("shoe") {
            return [
                "EU 39 / US 6.5 / UK 6 / 24.5 cm",
                "EU 40 / US 7 / UK 6.5 / 25 cm",
                "EU 41 / US 8 / UK 7.5 / 26 cm",
                "EU 42 / US 8.5 / UK 8 / 26.5 cm",
                "EU 43 / US 9.5 / UK 9 / 27.5 cm",
                "EU 44 / US 10 / UK 9.5 / 28 cm"
            ].joined(separator: "\n")
        }
        return [
            "S  / 身高 160–168 / 胸围 84–88",
            "M  / 身高 168–175 / 胸围 88–94",
            "L  / 身高 175–182 / 胸围 94–100",
            "XL / 身高 182–188 / 胸围 100–106",
            "XXL/ 身高 188+   / 胸围 106+"
        ].joined(separator: "\n")
    }

    // MARK: - 随手玩

    static func dice(_ spec: String) -> String {
        let s = spec.trimmingCharacters(in: .whitespaces).lowercased()
        var count = 1, sides = 6
        if let d = s.firstIndex(of: "d") {
            count = Int(s[s.startIndex..<d]) ?? 1
            sides = Int(s[s.index(after: d)...]) ?? 6
        } else if let v = Int(s) {
            sides = v
        }
        count = max(1, min(20, count))
        sides = max(2, min(100, sides))
        let rolls = (0..<count).map { _ in Int.random(in: 1...sides) }
        let sum = rolls.reduce(0, +)
        return L.t("\(rolls.map(String.init).joined(separator: " + ")) = \(sum)",
                   "\(rolls.map(String.init).joined(separator: " + ")) = \(sum)")
    }

    static func coin(_ nS: String) -> String {
        let n = max(1, min(50, Int(nS.trimmingCharacters(in: .whitespaces)) ?? 1))
        let flips = (0..<n).map { _ in Bool.random() }
        let heads = flips.filter { $0 }.count
        let line = flips.map { $0 ? L.t("正", "H") : L.t("反", "T") }.joined(separator: " ")
        return L.t("\(line)\n正面 \(heads) 次，反面 \(n - heads) 次", "\(line)\nHeads \(heads), tails \(n - heads)")
    }

    static func groups(_ names: String, _ groupsS: String) -> String {
        let people = names.components(separatedBy: CharacterSet(charactersIn: ",，、\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard people.count >= 2 else { return L.t("至少两个人，用逗号分开", "Need at least two names, comma separated") }
        let g = max(2, min(people.count, Int(groupsS.trimmingCharacters(in: .whitespaces)) ?? 2))
        let shuffled = people.shuffled()
        var buckets = Array(repeating: [String](), count: g)
        for (i, p) in shuffled.enumerated() { buckets[i % g].append(p) }
        return buckets.enumerated().map { idx, list in
            L.t("第 \(idx + 1) 组：", "Group \(idx + 1): ") + list.joined(separator: L.t("、", ", "))
        }.joined(separator: "\n")
    }

    static func roster(_ names: String, _ start: String) -> String {
        let people = names.components(separatedBy: CharacterSet(charactersIn: ",，、\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard people.count >= 2 else { return L.t("至少两个人，用逗号分开", "Need at least two names, comma separated") }
        guard let d = date(start) else { return L.t("起始日期写成 2026-12-13 这样", "Start date like 2026-12-13") }
        let f = DateFormatter()
        f.dateFormat = "MM-dd"
        let cal = Calendar.current
        var lines: [String] = []
        for i in 0..<min(12, people.count * 2) {
            let day = cal.date(byAdding: .weekOfYear, value: i, to: d) ?? d
            lines.append("\(f.string(from: day))  \(people[i % people.count])")
        }
        return lines.joined(separator: "\n")
    }

    static func nameGen(_ gender: String, _ nS: String) -> String {
        let n = max(1, min(20, Int(nS.trimmingCharacters(in: .whitespaces)) ?? 5))
        let surnames = ["林", "沈", "顾", "江", "温", "许", "苏", "陆", "季", "傅"]
        let male = ["知远", "砚舟", "星野", "屿川", "清和", "斯年", "既明", "望舒"]
        let female = ["知夏", "南乔", "语堂", "清欢", "以宁", "轻舟", "amour", "拾光"]
        let g = gender.trimmingCharacters(in: .whitespaces).lowercased()
        let pool = g.hasPrefix("女") || g.hasPrefix("f") ? female : male
        return (0..<n).map { _ in
            surnames[Int.random(in: 0..<surnames.count)] + pool[Int.random(in: 0..<pool.count)]
        }.joined(separator: "  ")
    }

    private static let quotes: [(String, String)] = [
        ("慢一点没关系，方向对就行。", "Go slow if you must — just keep the right heading."),
        ("把今天过好，就是对明天最好的准备。", "A good today is the best preparation for tomorrow."),
        ("做不完的事，先做最要紧的那一件。", "When you can't do it all, do the one that matters."),
        ("能重复的小事，最后会长成实力。", "Small things repeated become real skill."),
        ("别把情绪当结论。", "Don't mistake a mood for a conclusion."),
        ("认真生活的人，运气不会太差。", "Fortune tends to favor those who live deliberately.")
    ]

    static func quote() -> String {
        let day = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        let q = quotes[day % quotes.count]
        return L.t(q.0, q.1)
    }

    private static let dishes = ["番茄炒蛋", "青椒肉丝", "麻婆豆腐", "咖喱鸡", "红烧肉",
                                 "螺蛳粉", "麻辣烫", "牛肉面", "黄焖鸡", "饺子", "寿司", "汉堡"]

    static func whatToEat(_ extra: String) -> String {
        let custom = extra.components(separatedBy: CharacterSet(charactersIn: ",，、\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        let pool = custom.isEmpty ? dishes : custom
        return L.t("今天就吃：", "Today: ") + pool.randomElement()!
    }

    static func fish(_ s: String) -> String {
        guard let d = date(s) else { return L.t("日期写成 2026-12-13 这样", "Write the date like 2026-12-13") }
        let cal = Calendar.current
        let weekday = cal.component(.weekday, from: d)
        let toWeekend = (7 - weekday + 7) % 7
        var remain = 0
        var cur = d
        let month = cal.component(.month, from: d)
        while cal.component(.month, from: cur) == month {
            let w = cal.component(.weekday, from: cur)
            if w != 1 && w != 7 { remain += 1 }
            guard let next = cal.date(byAdding: .day, value: 1, to: cur) else { break }
            cur = next
        }
        return L.t("距周末还有 \(toWeekend) 天\n本月还剩 \(remain) 个工作日\n（今天周\(["", "日", "一", "二", "三", "四", "五", "六"][weekday])）",
                   "\(toWeekend) days to the weekend\n\(remain) workdays left this month")
    }
}