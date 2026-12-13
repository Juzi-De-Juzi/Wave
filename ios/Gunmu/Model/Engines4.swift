import Foundation

/// 第三批续：通用开发 / 设计 / 数据 / 趣味 / 文本。
enum E4 {

    static func n(_ s: String) -> Double? { Engines.num(s) }
    static func f(_ v: Double) -> String { Engines.fmt(v) }
    static func t(_ zh: String, _ en: String) -> String { L.t(zh, en) }

    // MARK: - 七、通用开发

    static func regexTest(_ pattern: String, _ text: String) -> String {
        guard let re = try? NSRegularExpression(pattern: pattern) else {
            return t("正则语法有问题", "Invalid regular expression")
        }
        let range = NSRange(text.startIndex..., in: text)
        let matches = re.matches(in: text, range: range)
        guard !matches.isEmpty else { return t("没有匹配", "No matches") }
        var lines = [t("匹配 \(matches.count) 处", "\(matches.count) matches")]
        for (i, m) in matches.prefix(20).enumerated() {
            guard let r = Range(m.range, in: text) else { continue }
            var line = "\(i + 1). \(text[r])"
            if m.numberOfRanges > 1 {
                var groups: [String] = []
                for g in 1..<m.numberOfRanges {
                    if let gr = Range(m.range(at: g), in: text) { groups.append(String(text[gr])) }
                }
                if !groups.isEmpty { line += "  →  " + groups.joined(separator: " | ") }
            }
            lines.append(line)
        }
        return lines.joined(separator: "\n")
    }

    private static let regexTable: [(String, String)] = [
        ("邮箱", #"^[\w.+-]+@[\w-]+\.[\w.]+$"#),
        ("手机号", #"^1[3-9]\d{9}$"#),
        ("URL", #"^https?://[^\s]+$"#),
        ("IPv4", #"^((25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(25[0-5]|2[0-4]\d|1?\d?\d)$"#),
        ("日期", #"^\d{4}-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$"#),
        ("时间", #"^([01]\d|2[0-3]):[0-5]\d$"#),
        ("中文字符", #"[\u4e00-\u9fa5]"#),
        ("HTML 标签", #"<[^>]+>"#),
        ("十六进制颜色", #"^#?([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$"#),
        ("身份证", #"^\d{17}[\dXx]$"#),
        ("整数", #"^-?\d+$"#),
        ("小数", #"^-?\d+(\.\d+)?$"#),
        ("空白行", #"^\s*$"#),
        ("重复词", #"\b(\w+)\s+\1\b"#)
    ]

    static func regexCheat(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? regexTable : regexTable.filter { $0.0.contains(key) || $0.1.lowercased().contains(key) }
        guard !hits.isEmpty else { return t("试试：邮箱 / URL / 日期 / 手机号", "Try email / URL / date / phone") }
        return hits.map { "\($0.0)\n\($0.1)" }.joined(separator: "\n\n")
    }

    static func dateFmt(_ input: String, _ style: String) -> String {
        let fmts = ["yyyy-MM-dd", "yyyy/MM/dd", "yyyy-MM-dd HH:mm:ss", "HH:mm", "MM-dd"]
        let s = input.trimmingCharacters(in: .whitespaces)
        if let ts = Double(s), ts > 1_000_000_000 {
            let d = Date(timeIntervalSince1970: ts)
            let f = DateFormatter()
            f.dateFormat = "yyyy-MM-dd HH:mm:ss"
            let iso = ISO8601DateFormatter().string(from: d)
            return t("时间戳 \(s)\n本地 \(f.string(from: d))\nISO8601 \(iso)", "Timestamp \(s)\nLocal \(f.string(from: d))\nISO \(iso)")
        }
        for fmt in fmts {
            let df = DateFormatter()
            df.dateFormat = fmt
            df.locale = Locale(identifier: "en_US_POSIX")
            if let d = df.date(from: s) {
                let out = DateFormatter()
                out.dateFormat = style.isEmpty ? "yyyy-MM-dd HH:mm:ss" : style
                return t("识别格式 \(fmt)\n输出 \(out.string(from: d))\n时间戳 \(Int(d.timeIntervalSince1970))",
                         "Matched \(fmt)\nOutput \(out.string(from: d))\nEpoch \(Int(d.timeIntervalSince1970))")
            }
        }
        return t("认不出这个时间，试试 2026-12-13 或 1765000000", "Can't parse — try 2026-12-13 or 1765000000")
    }

    static func cronBuild(_ weekday: String, _ hour: String, _ minute: String) -> String {
        let w = weekday.trimmingCharacters(in: .whitespaces).lowercased()
        let map: [String: String] = ["每天": "*", "工作日": "1-5", "周一": "1", "周二": "2", "周三": "3",
                                     "周四": "4", "周五": "5", "周六": "6", "周日": "0",
                                     "mon": "1", "tue": "2", "wed": "3", "thu": "4", "fri": "5", "sat": "6", "sun": "0",
                                     "daily": "*", "weekday": "1-5"]
        let dow = map[w] ?? (w.isEmpty ? "*" : w)
        let h = Int(hour.trimmingCharacters(in: .whitespaces)) ?? 9
        let m = Int(minute.trimmingCharacters(in: .whitespaces)) ?? 0
        let expr = "\(m) \(h) * * \(dow)"
        return t("表达式：\(expr)\n含义：\(w.isEmpty ? "每天" : weekday) \(h):\(String(format: "%02d", m))（服务器本地时区）",
                 "Expression: \(expr)\nRuns \(weekday.isEmpty ? "daily" : weekday) at \(h):\(String(format: "%02d", m))")
    }

    private static let gitTable: [(String, String)] = [
        ("撤销未提交", "git restore ."),
        ("撤销暂存", "git restore --staged ."),
        ("改最后一次提交", "git commit --amend --no-edit"),
        ("找回丢失提交", "git reflog"),
        ("变基到 main", "git rebase main"),
        ("取消变基", "git rebase --abort"),
        ("查看远程分支", "git branch -r"),
        ("删本地分支", "git branch -d name"),
        ("挑一个提交", "git cherry-pick <sha>"),
        ("暂存现场", "git stash push -m \"wip\""),
        ("恢复现场", "git stash pop"),
        ("查谁改的", "git blame file"),
        ("二分定位", "git bisect start"),
        ("压缩提交", "git reset --soft HEAD~3")
    ]

    static func gitCheat(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? gitTable : gitTable.filter { $0.0.contains(key) || $0.1.lowercased().contains(key) }
        return hits.isEmpty ? t("没找到，试试：撤销 / 变基 / stash", "Not found — try undo / rebase / stash") : hits.map { "\($0.0)\n  \($0.1)" }.joined(separator: "\n")
    }

    static func commitLint(_ msg: String) -> String {
        let m = msg.trimmingCharacters(in: .whitespacesAndNewlines)
        let types = ["feat", "fix", "docs", "style", "refactor", "perf", "test", "build", "ci", "chore", "revert"]
        guard let head = m.split(separator: ":").first else { return t("格式：type(scope): subject", "Format: type(scope): subject") }
        let type = head.split(separator: "(").first.map(String.init) ?? ""
        var issues: [String] = []
        if !types.contains(type) { issues.append(t("type 不在规范里：\(type)", "Invalid type: \(type)")) }
        if !m.contains(": ") { issues.append(t("冒号后面要一个空格", "Need a space after the colon")) }
        if m.count > 72 { issues.append(t("标题 \(m.count) 字符，建议 ≤72", "Subject \(m.count) chars, keep ≤72")) }
        if m.hasSuffix(".") { issues.append(t("标题别加句号", "No trailing period")) }
        return issues.isEmpty ? t("✓ 符合 Conventional Commits", "✓ Follows Conventional Commits") : issues.joined(separator: "\n")
    }

    static func branchName(_ s: String) -> String {
        let bad = CharacterSet(charactersIn: " ~^:?*[\\")
        var out = s.trimmingCharacters(in: .whitespaces)
            .lowercased()
            .replacingOccurrences(of: " ", with: "-")
        out = out.components(separatedBy: bad).joined(separator: "-")
        while out.contains("--") { out = out.replacingOccurrences(of: "--", with: "-") }
        let prefix = out.contains("fix") ? "fix/" : "feat/"
        return t("建议：\(prefix)\(out)\n长度 \(out.count + prefix.count)（建议 ≤ 50）\n检查：不含空格、大写和特殊符号 ✓",
                 "Suggested: \(prefix)\(out)\nLength \(out.count + prefix.count) (keep ≤50)")
    }

    static func gitignore(_ stacks: String) -> String {
        let s = stacks.lowercased()
        var out: [String] = []
        if s.contains("swift") || s.contains("ios") || s.isEmpty {
            out += [".DS_Store", "*.xcuserstate", "DerivedData/", "build/", "*.ipa", "*.dSYM.zip", "Pods/", ".build/"]
        }
        if s.contains("node") || s.contains("web") {
            out += ["node_modules/", "dist/", ".env", "*.log"]
        }
        if s.contains("python") || s.contains("py") {
            out += ["__pycache__/", "*.pyc", ".venv/", "venv/"]
        }
        if s.contains("android") || s.contains("java") {
            out += [".gradle/", "local.properties", "*.apk", "*.aab", "build/"]
        }
        return Array(Set(out)).sorted().joined(separator: "\n")
    }

    static func licenseCompare(_ q: String) -> String {
        let table: [(String, String)] = [
            ("MIT", "最宽松：可商用、可闭源，保留版权声明即可"),
            ("Apache-2.0", "宽松 + 专利授权，改动文件要标注，保留 NOTICE"),
            ("BSD-3", "宽松，禁止用作者名背书"),
            ("GPL-3.0", "传染：衍生作品也必须 GPL 开源"),
            ("AGPL-3.0", "比 GPL 更严：网络服务也算分发"),
            ("MPL-2.0", "文件级传染：改过的文件要开源，其它可闭源"),
            ("Unlicense", "公有领域，什么都不用做")
        ]
        let key = q.trimmingCharacters(in: .whitespaces).uppercased()
        let hits = key.isEmpty ? table : table.filter { $0.0.uppercased().contains(key) || key.contains($0.0.uppercased()) }
        return hits.isEmpty ? t("没这个许可证，试试 MIT / Apache-2.0 / GPL-3.0", "Unknown license — try MIT / Apache-2.0 / GPL-3.0") : hits.map { "\($0.0)：\($0.1)" }.joined(separator: "\n")
    }

    private static let statusTable: [(Int, String, String)] = [
        (200, "OK", "成功"), (201, "Created", "已创建"), (204, "No Content", "成功但无正文"),
        (301, "Moved Permanently", "永久重定向"), (302, "Found", "临时重定向"),
        (304, "Not Modified", "缓存仍有效"), (400, "Bad Request", "参数不合法"),
        (401, "Unauthorized", "没登录/令牌无效"), (403, "Forbidden", "登录了但没权限"),
        (404, "Not Found", "资源不存在"), (405, "Method Not Allowed", "方法不对"),
        (408, "Request Timeout", "客户端超时"), (409, "Conflict", "状态冲突"),
        (413, "Payload Too Large", "请求体太大"), (418, "I'm a teapot", "彩蛋"),
        (422, "Unprocessable Entity", "字段校验失败"), (429, "Too Many Requests", "限流"),
        (500, "Internal Server Error", "服务端崩了"), (502, "Bad Gateway", "上游返回异常"),
        (503, "Service Unavailable", "服务暂不可用"), (504, "Gateway Timeout", "上游超时")
    ]

    static func statusCodes(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces)
        if key.isEmpty {
            return statusTable.map { "\($0.0) \($0.1) — \($0.2)" }.joined(separator: "\n")
        }
        let hits = statusTable.filter { String($0.0).contains(key) || $0.1.lowercased().contains(key.lowercased()) || $0.2.contains(key) }
        return hits.isEmpty ? t("没这个状态码", "Unknown status code") : hits.map { "\($0.0) \($0.1)\n  \($0.2)" }.joined(separator: "\n")
    }

    private static let headerTable: [(String, String)] = [
        ("Authorization", "Bearer <token> 或 Basic base64(user:pass)"),
        ("Content-Type", "application/json; charset=utf-8"),
        ("Accept", "客户端能接受的类型，如 application/json"),
        ("Cache-Control", "no-store / max-age=3600"),
        ("ETag", "内容指纹，配合 If-None-Match 走 304"),
        ("If-None-Match", "带上上次的 ETag，省流量"),
        ("Access-Control-Allow-Origin", "跨域白名单，* 表示全放"),
        ("Access-Control-Allow-Methods", "预检时声明允许的方法"),
        ("Access-Control-Allow-Headers", "预检时声明允许的请求头"),
        ("Set-Cookie", "HttpOnly; Secure; SameSite=Lax"),
        ("User-Agent", "客户端标识"),
        ("Referer", "来源页"),
        ("Content-Length", "正文字节数"),
        ("X-Request-Id", "链路追踪 id")
    ]

    static func httpHeaders(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? headerTable : headerTable.filter { $0.0.lowercased().contains(key) || $0.1.lowercased().contains(key) }
        return hits.isEmpty ? t("没找到，试试 cache / cors / auth", "Not found — try cache / cors / auth") : hits.map { "\($0.0): \($0.1)" }.joined(separator: "\n")
    }

    private static let mimeRev: [(String, String)] = [
        ("image/jpeg", "jpg, jpeg"), ("image/png", "png"), ("image/webp", "webp"),
        ("image/heic", "heic"), ("application/pdf", "pdf"), ("application/json", "json"),
        ("text/html", "html, htm"), ("text/css", "css"), ("text/javascript", "js, mjs"),
        ("application/zip", "zip"), ("video/mp4", "mp4, m4v"), ("audio/mpeg", "mp3"),
        ("application/vnd.apple.mpegurl", "m3u8"), ("font/woff2", "woff2")
    ]

    static func mimeReverse(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = mimeRev.filter { $0.0.contains(key) || $0.1.contains(key) }
        return hits.isEmpty ? t("没查到，试试 image / json / pdf", "Not found — try image / json / pdf") : hits.map { "\($0.0)  →  \($0.1)" }.joined(separator: "\n")
    }

    static func portCheck(_ ports: String) -> String {
        let list = ports.components(separatedBy: CharacterSet(charactersIn: ",， \n")).compactMap { Int($0) }
        guard !list.isEmpty else { return t("填几个端口，如 3000,8080", "Enter ports like 3000,8080") }
        let known: [Int: String] = [22: "SSH", 80: "HTTP", 443: "HTTPS", 3000: "前端 dev", 3306: "MySQL",
                                    5000: "Flask/airplay", 5432: "PostgreSQL", 6379: "Redis", 7000: "AirPlay",
                                    8080: "后端/代理", 8443: "HTTPS alt", 9090: "Prometheus"]
        return list.map { p in
            known[p].map { "\(p)  \($0)" } ?? t("\(p)  空闲/自定义", "\(p)  free / custom")
        }.joined(separator: "\n")
    }

    static func cidrSplit(_ cidr: String, _ parts: String) -> String {
        let comps = cidr.split(separator: "/")
        guard comps.count == 2, let prefix = Int(comps[1]), let k = Int(parts.trimmingCharacters(in: .whitespaces)) else {
            return t("写成 192.168.1.0/24，拆分份数填整数", "Use 192.168.1.0/24 and an integer count")
        }
        let octets = comps[0].split(separator: ".").compactMap { UInt32($0) }
        guard octets.count == 4 else { return t("IP 不合法", "Invalid IP") }
        var ip = (octets[0] << 24) | (octets[1] << 16) | (octets[2] << 8) | octets[3]
        let newPrefix = prefix + Int(ceil(log2(Double(max(k, 1)))))
        guard newPrefix <= 32 else { return t("拆不了这么多份", "Too many subnets") }
        let size = UInt32(1) << (32 - newPrefix)
        ip = ip & (~UInt32(0) << (32 - prefix))
        func s(_ v: UInt32) -> String { "\(v >> 24).\((v >> 16) & 0xFF).\((v >> 8) & 0xFF).\(v & 0xFF)" }
        var out: [String] = []
        for i in 0..<min(k, 16) {
            let base = ip + UInt32(i) * size
            out.append("\(s(base))/\(newPrefix)")
        }
        return t("拆成 \(k) 个 /\(newPrefix) 子网：\n", "\(k) subnets of /\(newPrefix):\n") + out.joined(separator: "\n")
    }

    static func macFormat(_ s: String) -> String {
        let hex = s.filter { $0.isHexDigit }.uppercased()
        guard hex.count == 12 else { return t("MAC 应该是 12 位十六进制", "A MAC has 12 hex digits") }
        let pairs = stride(from: 0, to: 12, by: 2).map { String(hex[hex.index(hex.startIndex, offsetBy: $0)..<hex.index(hex.startIndex, offsetBy: $0 + 2)]) }
        return t("冒号 \(pairs.joined(separator: ":"))\n短横 \(pairs.joined(separator: "-"))\n点分 \(pairs.joined(separator: ".").lowercased())\n厂商前缀 \(pairs[0])\(pairs[1])\(pairs[2])",
                 "Colon \(pairs.joined(separator: ":"))\nDash \(pairs.joined(separator: "-"))\nDot \(pairs.joined(separator: ".").lowercased())\nOUI \(pairs[0])\(pairs[1])\(pairs[2])")
    }

    static func uuidBatch(_ nS: String, _ style: String) -> String {
        let n = max(1, min(50, Int(nS.trimmingCharacters(in: .whitespaces)) ?? 5))
        let upper = style.contains("大写") || style.lowercased().contains("upper")
        return (0..<n).map { _ in
            let u = UUID().uuidString
            return upper ? u : u.lowercased()
        }.joined(separator: "\n")
    }

    static func base64Size(_ size: String, _ unit: String) -> String {
        guard let s = n(size), s > 0 else { return t("填个文件大小", "Enter a file size") }
        let encoded = s * 4 / 3
        let overhead = encoded / s
        return t("原始 \(f(s)) \(unit.isEmpty ? "KB" : unit)\nBase64 后 \(String(format: "%.1f", encoded))（约 \(String(format: "%.2f", overhead)) 倍）\nURL-safe 编码同尺寸，只换字符表",
                 "Original \(f(s)) \(unit.isEmpty ? "KB" : unit)\nBase64 \(String(format: "%.1f", encoded)) (×\(String(format: "%.2f", overhead)))")
    }

    static func queryEditor(_ url: String, _ key: String, _ value: String, _ action: String) -> String {
        guard var comps = URLComponents(string: url.trimmingCharacters(in: .whitespaces)) else { return t("URL 不合法", "Invalid URL") }
        var items = comps.queryItems ?? []
        let k = key.trimmingCharacters(in: .whitespaces)
        let act = action.trimmingCharacters(in: .whitespaces).lowercased()
        if !k.isEmpty {
            if act.contains("删") || act.contains("remove") {
                items.removeAll { $0.name == k }
            } else if act.contains("改") || act.contains("set") || act.contains("加") || act.contains("add") {
                items.removeAll { $0.name == k }
                items.append(URLQueryItem(name: k, value: value))
            }
        }
        comps.queryItems = items.isEmpty ? nil : items
        var out = [comps.string ?? url]
        for i in items { out.append("\(i.name) = \(i.value ?? "")") }
        return out.joined(separator: "\n")
    }

    static func jsonSchema(_ schema: String, _ json: String) -> String {
        guard let sData = schema.data(using: .utf8), let jData = json.data(using: .utf8),
              let sObj = try? JSONSerialization.jsonObject(with: sData) as? [String: Any],
              let jObj = try? JSONSerialization.jsonObject(with: jData) as? [String: Any] else {
            return t("schema 和 json 都要是对象", "Both schema and JSON must be objects")
        }
        let required = sObj["required"] as? [String] ?? []
        var missing: [String] = []
        for r in required where jObj[r] == nil { missing.append(r) }
        var extra: [String] = []
        if let props = sObj["properties"] as? [String: Any] {
            for key in jObj.keys where props[key] == nil { extra.append(key) }
            var typeIssues: [String] = []
            for (k, v) in props {
                guard let rule = v as? [String: Any], let type = rule["type"] as? String, let val = jObj[k] else { continue }
                let ok: Bool
                switch type {
                case "string": ok = val is String
                case "number", "integer": ok = val is NSNumber
                case "boolean": ok = val is Bool
                case "array": ok = val is [Any]
                case "object": ok = val is [String: Any]
                default: ok = true
                }
                if !ok { typeIssues.append("\(k) 应为 \(type)") }
            }
            if !typeIssues.isEmpty { missing.append(contentsOf: typeIssues) }
        }
        var out: [String] = []
        out.append(missing.isEmpty ? t("✓ 必填和类型都对", "✓ Required fields and types OK") : t("问题：", "Issues:") + "\n" + missing.joined(separator: "\n"))
        if !extra.isEmpty { out.append(t("多余字段（schema 没定义）：\(extra.joined(separator: ", "))", "Extra fields: \(extra.joined(separator: ", "))")) }
        return out.joined(separator: "\n")
    }

    static func sqlBinder(_ sql: String, _ to: String) -> String {
        let target = to.trimmingCharacters(in: .whitespaces).lowercased()
        if target.contains("name") {
            var idx = 0
            var out = ""
            for ch in sql {
                if ch == "?" { idx += 1; out += ":p\(idx)" } else { out.append(ch) }
            }
            return out
        }
        var out = ""
        var i = sql.startIndex
        while i < sql.endIndex {
            if sql[i] == ":" {
                var j = sql.index(after: i)
                while j < sql.endIndex, sql[j].isLetter || sql[j].isNumber || sql[j] == "_" {
                    j = sql.index(after: j)
                }
                out += "?"
                i = j
            } else {
                out.append(sql[i])
                i = sql.index(after: i)
            }
        }
        return out
    }

    static func ddlModel(_ ddl: String) -> String {
        let lines = ddl.components(separatedBy: "\n")
        var fields: [(String, String)] = []
        for line in lines {
            let t = line.trimmingCharacters(in: .whitespaces)
            guard !t.isEmpty, !t.uppercased().hasPrefix("CREATE"), !t.hasPrefix(")"), !t.hasPrefix("PRIMARY"),
                  !t.hasPrefix("KEY"), !t.hasPrefix("UNIQUE"), !t.hasPrefix("INDEX") else { continue }
            let parts = t.split(separator: " ", omittingEmptySubsequences: true)
            guard parts.count >= 2 else { continue }
            let name = String(parts[0]).replacingOccurrences(of: "`", with: "")
            let type = String(parts[1]).lowercased()
            let swiftType: String
            if type.contains("int") { swiftType = "Int" }
            else if type.contains("decimal") || type.contains("float") || type.contains("double") { swiftType = "Double" }
            else if type.contains("bool") { swiftType = "Bool" }
            else if type.contains("date") || type.contains("time") { swiftType = "Date" }
            else { swiftType = "String" }
            let optional = t.uppercased().contains("NOT NULL") ? "" : "?"
            fields.append((name, swiftType + optional))
        }
        guard !fields.isEmpty else { return t("没解析出字段，粘 CREATE TABLE 语句", "No fields parsed — paste a CREATE TABLE") }
        var out = ["struct Model: Codable {"]
        for f in fields { out.append("    let \(f.0): \(f.1)") }
        out.append("}")
        return out.joined(separator: "\n")
    }

    static func jsonCodable(_ json: String) -> String {
        guard let data = json.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) else {
            return t("JSON 解析失败", "Invalid JSON")
        }
        func typeName(_ v: Any) -> String {
            if v is String { return "String" }
            if let num = v as? NSNumber {
                if CFGetTypeID(num) == CFBooleanGetTypeID() { return "Bool" }
                return "Double"
            }
            if v is [Any] { return "[Any]" }
            return "Any"
        }
        var out = ["struct Model: Codable {"]
        if let dict = obj as? [String: Any] {
            for (k, v) in dict.sorted(by: { $0.key < $1.key }) {
                out.append("    let \(k): \(typeName(v))")
            }
        } else {
            out.append("    // 顶层不是对象")
        }
        out.append("}")
        out.append("")
        out.append("// 建议加 .convertFromSnakeCase 处理下划线")
        return out.joined(separator: "\n")
    }

    static func mockJson(_ fields: String, _ count: String) -> String {
        let n = max(1, min(20, Int(count.trimmingCharacters(in: .whitespaces)) ?? 3))
        let keys = fields.components(separatedBy: CharacterSet(charactersIn: ",， \n")).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !keys.isEmpty else { return t("填几个字段名，如 id,name,email", "Enter field names like id,name,email") }
        var rows: [String] = []
        for i in 0..<n {
            var pairs: [String] = []
            for k in keys {
                let lk = k.lowercased()
                let v: String
                if lk.contains("id") { v = "\(i + 1)" }
                else if lk.contains("mail") { v = "\"user\(i + 1)@example.com\"" }
                else if lk.contains("name") { v = "\"用户\(i + 1)\"" }
                else if lk.contains("phone") { v = "\"1380000000\(i)\"" }
                else if lk.contains("time") || lk.contains("date") { v = "\"2026-12-\(String(format: "%02d", i + 1))\"" }
                else if lk.contains("price") || lk.contains("amount") { v = "\(Int.random(in: 10...999))" }
                else if lk.contains("age") { v = "\(Int.random(in: 18...45))" }
                else { v = "\"\(k)_\(i + 1)\"" }
                pairs.append("\"\(k)\": \(v)")
            }
            rows.append("  { " + pairs.joined(separator: ", ") + " }")
        }
        return "[\n" + rows.joined(separator: ",\n") + "\n]"
    }

    static func qrPayload(_ text: String) -> String {
        let s = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("WIFI:") {
            return t("类型：WiFi 配置\n原串：\(s)\n提示：扫码会直接连网，注意别把密码发出去", "Type: WiFi\n\(s)")
        }
        if s.hasPrefix("BEGIN:VCARD") {
            let name = s.components(separatedBy: "\n").first { $0.hasPrefix("FN:") } ?? ""
            return t("类型：联系人名片\n\(name)\n字段数 \(s.components(separatedBy: "\n").count)", "Type: vCard\n\(name)")
        }
        if s.hasPrefix("http://") || s.hasPrefix("https://") {
            return t("类型：网址\n域名 \(URL(string: s)?.host ?? "—")\n路径 \(URL(string: s)?.path ?? "/")", "Type: URL\nHost \(URL(string: s)?.host ?? "—")")
        }
        if s.hasPrefix("mailto:") { return t("类型：邮件地址", "Type: mailto") }
        if s.hasPrefix("tel:") { return t("类型：电话号码", "Type: tel") }
        if s.allSatisfy({ $0.isNumber }) { return t("类型：纯数字（\(s.count) 位）", "Type: numeric (\(s.count) digits)") }
        return t("类型：纯文本\n字符数 \(s.count)，UTF-8 约 \(s.utf8.count) 字节\n二维码容量上限：数字 7089 / 字母 4296 / 中文约 1800",
                 "Type: text\n\(s.count) chars, \(s.utf8.count) bytes UTF-8\nQR limits: 7089 digits / 4296 alphanumeric")
    }

    // MARK: - 八、设计与排版

    static func paletteMatrix(_ colors: String) -> String {
        let list = colors.components(separatedBy: CharacterSet(charactersIn: ",， \n")).map { $0.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "") }.filter { $0.count >= 6 }
        guard list.count >= 2 else { return t("填至少两个 #RRGGBB", "Enter at least two #RRGGBB colors") }
        func rgb(_ hex: String) -> (Double, Double, Double) {
            let v = UInt32(hex.prefix(6), radix: 16) ?? 0
            return (Double((v >> 16) & 0xFF) / 255, Double((v >> 8) & 0xFF) / 255, Double(v & 0xFF) / 255)
        }
        func lum(_ hex: String) -> Double {
            let (r, g, b) = rgb(hex)
            func c(_ x: Double) -> Double { x <= 0.03928 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4) }
            return 0.2126 * c(r) + 0.7152 * c(g) + 0.0722 * c(b)
        }
        var out: [String] = []
        for i in 0..<list.count {
            for j in (i + 1)..<list.count {
                let l1 = max(lum(list[i]), lum(list[j])), l2 = min(lum(list[i]), lum(list[j]))
                let ratio = (l1 + 0.05) / (l2 + 0.05)
                let pass = ratio >= 4.5 ? "AA ✓" : "AA ✗"
                out.append("#\(list[i].prefix(6)) / #\(list[j].prefix(6))  \(String(format: "%.2f", ratio)):1  \(pass)")
            }
        }
        return out.joined(separator: "\n")
    }

    static func shadowCSS(_ x: String, _ y: String, _ blur: String, _ color: String) -> String {
        let c = color.trimmingCharacters(in: .whitespaces).isEmpty ? "rgba(0,0,0,0.18)" : color
        return """
        .card {
          box-shadow: \(x)px \(y)px \(blur)px \(c);
        }

        .card {
          .shadow(color: Color(\(c)), radius: \(blur), x: \(x), y: \(y))
        }
        """
    }

    static func radiusCSS(_ r: String) -> String {
        let v = r.trimmingCharacters(in: .whitespaces).isEmpty ? "16" : r
        return """
        .card {
          border-radius: \(v)px;
        }

        .card {
          .clipShape(RoundedRectangle(cornerRadius: \(v), style: .continuous))
        }
        """
    }

    static func spacingScale(_ base: String) -> String {
        guard let b = n(base), b > 0 else { return t("基准填 4 或 8", "Base is usually 4 or 8") }
        var out: [String] = []
        for i in 1...12 { out.append("s\(i)  \(f(b * Double(i))) pt") }
        return out.joined(separator: "\n")
    }

    static func gridMath(_ width: String, _ cols: String, _ gap: String) -> String {
        guard let w = n(width), let c = n(cols), c > 0, let g = n(gap) else { return t("填容器宽、列数、间距", "Enter width, columns and gap") }
        let item = (w - g * (c - 1)) / c
        let col = item + g
        return t("列宽 \(String(format: "%.2f", item)) pt\n栅格步进 \(String(format: "%.2f", col)) pt\n\(Int(c)) 列 × \(String(format: "%.1f", item)) + \(Int(c - 1)) × \(f(g)) = \(String(format: "%.1f", w))",
                 "Column \(String(format: "%.2f", item)) pt\nStep \(String(format: "%.2f", col)) pt")
    }

    static func opticalAlign(_ shape: String, _ size: String) -> String {
        guard let s = n(size), s > 0 else { return t("填图标尺寸", "Enter icon size") }
        let k = shape.contains("圆") ? 1.0 : (shape.contains("方") ? 1.05 : 0.96)
        return t("原始 \(f(s)) pt\n视觉修正后 \(String(format: "%.1f", s * k)) pt\n圆形图标通常加大 0–2%，不规则图形需要单独看",
                 "Original \(f(s)) pt\nOptically corrected \(String(format: "%.1f", s * k)) pt")
    }

    static func aspectAdvice(_ w: String, _ h: String) -> String {
        guard let x = n(w), let y = n(h), x > 0, y > 0 else { return t("填图片宽高", "Enter width and height") }
        let ratio = x / y
        var out = [t("原始比例 \(String(format: "%.3f", ratio))（\(Int(x))×\(Int(y))）", "Ratio \(String(format: "%.3f", ratio))")]
        let targets: [(String, Double)] = [("1:1", 1), ("4:5", 0.8), ("16:9", 16.0 / 9), ("9:16", 9.0 / 16)]
        for (name, r) in targets {
            if ratio > r {
                let newW = y * r
                out.append("\(name)  裁左右 → \(Int(newW))×\(Int(y))")
            } else {
                let newH = x / r
                out.append("\(name)  裁上下 → \(Int(x))×\(Int(newH))")
            }
        }
        return out.joined(separator: "\n")
    }

    static func fontPairing(_ q: String) -> String {
        let table: [(String, String)] = [
            ("现代黑体", "苹方 + SF Pro"), ("人文宋体", "思源宋体 + New York"),
            ("活泼", "阿里巴巴普惠体 + Poppins"), ("极简", "HarmonyOS Sans + Inter"),
            ("杂志感", "思源宋体 + Playfair Display"), ("科技", "MiSans + Space Grotesk")
        ]
        let key = q.trimmingCharacters(in: .whitespaces)
        let hits = key.isEmpty ? table : table.filter { $0.0.contains(key) }
        return (hits.isEmpty ? table : hits).map { "\($0.0)：\($0.1)" }.joined(separator: "\n")
    }

    static func unitDP(_ v: String, _ from: String, _ to: String) -> String {
        guard let x = n(v) else { return t("填个数值", "Enter a value") }
        let fromU = from.trimmingCharacters(in: .whitespaces).lowercased()
        let toU = to.trimmingCharacters(in: .whitespaces).lowercased()
        let scale: Double = fromU == "px" ? (toU == "pt" ? 1.0 / 4 : 1) : 1
        let ios = x * scale
        return t("\(f(x)) \(fromU) → \(String(format: "%.2f", ios)) \(toU)\n安卓 dp 与 iOS pt 基本 1:1；px 要除以屏幕密度（@2x 除 2，@3x 除 3）",
                 "\(f(x)) \(fromU) → \(String(format: "%.2f", ios)) \(toU)\nAndroid dp ≈ iOS pt; px depends on density")
    }

    static func safeArea(_ q: String) -> String {
        let table = [("iPhone 16 Pro", "顶 62 / 底 34"), ("iPhone 16", "顶 59 / 底 34"),
                     ("iPhone SE", "顶 20 / 底 0"), ("iPad", "顶 24 / 底 20")]
        let key = q.trimmingCharacters(in: .whitespaces)
        let hits = key.isEmpty ? table : table.filter { $0.0.lowercased().contains(key.lowercased()) }
        return (hits.isEmpty ? table : hits).map { "\($0.0)  \($0.1)" }.joined(separator: "\n")
    }

    static func motionTiming(_ kind: String) -> String {
        let k = kind.trimmingCharacters(in: .whitespaces).lowercased()
        if k.contains("弹") || k.contains("spring") {
            return t("弹性：response 0.35 / damping 0.72\n适合按钮、卡片弹出\nSwiftUI：.spring(response: 0.35, dampingFraction: 0.72)",
                     "Spring: response 0.35 / damping 0.72")
        }
        if k.contains("退") || k.contains("exit") {
            return t("退场 150–200ms，ease-in\n别超过 250ms，否则显得拖沓", "Exit 150–200 ms, ease-in")
        }
        return t("进场面 250–300ms，ease-out\n点击反馈 100ms\n页面切换 350ms\n标准曲线 cubic-bezier(0.2, 0.8, 0.2, 1)",
                 "Enter 250–300 ms ease-out\nTap 100 ms\nPage 350 ms\ncubic-bezier(0.2, 0.8, 0.2, 1)")
    }

    // MARK: - 九、数据与算法

    static func sortDemo(_ algo: String, _ data: String) -> String {
        var arr = data.components(separatedBy: CharacterSet(charactersIn: ",， \n")).compactMap { Int($0) }
        guard arr.count >= 2, arr.count <= 20 else { return t("填 2–20 个整数", "Enter 2–20 integers") }
        var steps: [String] = ["初始 \(arr)"]
        let a = algo.trimmingCharacters(in: .whitespaces).lowercased()
        if a.contains("冒泡") || a.contains("bubble") {
            for i in 0..<arr.count {
                for j in 0..<(arr.count - i - 1) where arr[j] > arr[j + 1] {
                    arr.swapAt(j, j + 1)
                    steps.append("交换 \(j)↔\(j + 1)：\(arr)")
                }
            }
        } else if a.contains("插入") || a.contains("insert") {
            for i in 1..<arr.count {
                var j = i
                while j > 0 && arr[j] < arr[j - 1] {
                    arr.swapAt(j, j - 1)
                    j -= 1
                }
                steps.append("第 \(i) 个归位：\(arr)")
            }
        } else {
            var out: [Int] = []
            while !arr.isEmpty {
                let m = arr.min()!
                out.append(m)
                arr.removeAll { $0 == m }
                steps.append("取最小 \(m)：\(out) | 剩余 \(arr)")
            }
            arr = out
        }
        if steps.count > 30 { steps = Array(steps.prefix(30)) + [t("…省略后续", "…truncated")] }
        return steps.joined(separator: "\n")
    }

    private static let bigOTable: [(String, String)] = [
        ("数组查找", "O(1) 下标 / O(n) 值查找"), ("哈希表", "平均 O(1)，最坏 O(n)"),
        ("二分查找", "O(log n)，要求有序"), ("快排", "平均 O(n log n)，最坏 O(n²)"),
        ("归并", "O(n log n)，额外 O(n) 空间"), ("堆", "插入/取出 O(log n)"),
        ("BFS/DFS", "O(V+E)"), ("动态规划", "状态数 × 转移代价"),
        ("并查集", "近似 O(1)"), ("字符串匹配 KMP", "O(n+m)")
    ]

    static func bigO(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? bigOTable : bigOTable.filter { $0.0.lowercased().contains(key) || $0.1.lowercased().contains(key) }
        return (hits.isEmpty ? bigOTable : hits).map { "\($0.0)：\($0.1)" }.joined(separator: "\n")
    }

    static func bitOps(_ aS: String, _ bS: String) -> String {
        guard let a = Int(aS.trimmingCharacters(in: .whitespaces)), let b = Int(bS.trimmingCharacters(in: .whitespaces)) else {
            return t("填两个整数", "Enter two integers")
        }
        var out: [String] = []
        out.append("a = \(a)  \(String(a, radix: 2))")
        out.append("b = \(b)  \(String(b, radix: 2))")
        out.append("a & b = \(a & b)")
        out.append("a | b = \(a | b)")
        out.append("a ^ b = \(a ^ b)")
        out.append("a << 1 = \(a << 1)")
        out.append("a >> 1 = \(a >> 1)")
        out.append("~a = \(~a)")
        return out.joined(separator: "\n")
    }

    static func ieee754(_ v: String) -> String {
        guard let x = n(v) else { return t("填一个数", "Enter a number") }
        let bits = String(x.bitPattern, radix: 2)
        let padded = String(repeating: "0", count: max(0, 64 - bits.count)) + bits
        let sign = padded.prefix(1)
        let exp = padded.dropFirst().prefix(11)
        let frac = padded.dropFirst(12)
        let expVal = Int(exp, radix: 2)! - 1023
        return t("符号位 \(sign)\n指数 \(exp)（实际 \(expVal)）\n尾数 \(frac)\n十进制 \(x)",
                 "Sign \(sign)\nExponent \(exp) (\(expVal))\nMantissa \(frac)\nDecimal \(x)")
    }

    static func crc32(_ text: String) -> String {
        let data = Array(text.utf8)
        var crc: UInt32 = 0xFFFFFFFF
        for byte in data {
            crc ^= UInt32(byte)
            for _ in 0..<8 {
                crc = (crc & 1) == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1
            }
        }
        crc ^= 0xFFFFFFFF
        // Adler-32
        var a: UInt32 = 1, b: UInt32 = 0
        for byte in data {
            a = (a + UInt32(byte)) % 65521
            b = (b + a) % 65521
        }
        let adler = (b << 16) | a
        return t("CRC32：\(String(format: "%08X", crc))\nAdler-32：\(String(format: "%08X", adler))\n字节数 \(data.count)",
                 "CRC32 \(String(format: "%08X", crc))\nAdler-32 \(String(format: "%08X", adler))\n\(data.count) bytes")
    }

    static func gzipEstimate(_ text: String) -> String {
        let raw = text.utf8.count
        var counts: [UInt8: Int] = [:]
        for b in text.utf8 { counts[b, default: 0] += 1 }
        let n = Double(max(raw, 1))
        var h = 0.0
        for (_, c) in counts {
            let p = Double(c) / n
            h -= p * log2(p)
        }
        let estimated = h * n / 8
        return t("原始 \(raw) 字节\n熵约 \(String(format: "%.2f", h)) bit/字节\n理论压缩下限 \(String(format: "%.0f", estimated)) 字节\n实际 gzip 通常在下限的 1.1–1.4 倍：\(String(format: "%.0f", estimated * 1.2)) 字节",
                 "Raw \(raw) bytes\nEntropy \(String(format: "%.2f", h)) bit/byte\nLower bound \(String(format: "%.0f", estimated)) bytes\nTypical gzip ≈ \(String(format: "%.0f", estimated * 1.2)) bytes")
    }

    static func randomDist(_ nS: String, _ bucketsS: String) -> String {
        let n = max(1, min(10000, Int(nS.trimmingCharacters(in: .whitespaces)) ?? 100))
        let b = max(2, min(20, Int(bucketsS.trimmingCharacters(in: .whitespaces)) ?? 5))
        var counts = Array(repeating: 0, count: b)
        for _ in 0..<n { counts[Int.random(in: 0..<b)] += 1 }
        let maxC = counts.max() ?? 1
        return counts.enumerated().map { i, c in
            let bar = String(repeating: "█", count: max(1, c * 20 / max(maxC, 1)))
            return String(format: "%2d–%2d  %4d  %@", i * 100 / b, (i + 1) * 100 / b, c, bar)
        }.joined(separator: "\n")
    }

    static func confidence(_ meanS: String, _ sdS: String, _ nS: String, _ levelS: String) -> String {
        guard let m = n(meanS), let s = n(sdS), let c = n(nS), c > 1 else { return t("填均值、标准差、样本量", "Enter mean, SD and sample size") }
        let level = levelS.contains("99") ? 2.576 : (levelS.contains("90") ? 1.645 : 1.96)
        let se = s / c.squareRoot()
        let margin = level * se
        return t("标准误 \(String(format: "%.3f", se))\n\(levelS.isEmpty ? "95" : levelS)% 置信区间：\(String(format: "%.2f", m - margin)) – \(String(format: "%.2f", m + margin))\n误差 ±\(String(format: "%.2f", margin))",
                 "SE \(String(format: "%.3f", se))\nCI: \(String(format: "%.2f", m - margin)) – \(String(format: "%.2f", m + margin))\nMargin ±\(String(format: "%.2f", margin))")
    }

    static func abTest(_ a1S: String, _ n1S: String, _ a2S: String, _ n2S: String) -> String {
        guard let a1 = n(a1S), let n1 = n(n1S), let a2 = n(a2S), let n2 = n(n2S), n1 > 0, n2 > 0 else {
            return t("填两组的转化数和样本量", "Enter conversions and sample sizes")
        }
        let p1 = a1 / n1, p2 = a2 / n2
        let p = (a1 + a2) / (n1 + n2)
        let se = (p * (1 - p) * (1 / n1 + 1 / n2)).squareRoot()
        let z = se == 0 ? 0 : (p2 - p1) / se
        let significant = abs(z) > 1.96
        return t("A \(String(format: "%.2f", p1 * 100))%  B \(String(format: "%.2f", p2 * 100))%\n相对提升 \(String(format: "%.1f", (p2 - p1) / max(p1, 0.0001) * 100))%\nz = \(String(format: "%.2f", z))\n\(significant ? "在 95% 水平显著" : "不显著，别急着上线")",
                 "A \(String(format: "%.2f", p1 * 100))%  B \(String(format: "%.2f", p2 * 100))%\nLift \(String(format: "%.1f", (p2 - p1) / max(p1, 0.0001) * 100))%\nz = \(String(format: "%.2f", z))\n\(significant ? "Significant at 95%" : "Not significant")")
    }

    // MARK: - 十、趣味

    static func typingResult(_ target: String, _ typed: String, _ seconds: String) -> String {
        guard let s = n(seconds), s > 0 else { return t("填用时（秒）", "Enter time in seconds") }
        let targetText = target
        let typedText = typed
        var correct = 0
        for (i, ch) in typedText.enumerated() {
            if i < targetText.count, targetText[targetText.index(targetText.startIndex, offsetBy: i)] == ch { correct += 1 } else { break }
        }
        let acc = Double(correct) / Double(max(targetText.count, 1)) * 100
        let cpm = Double(typedText.count) / s * 60
        let wpmEn = cpm / 5
        let wpmZh = cpm
        return t("用时 \(f(s)) 秒\n输入 \(typedText.count) 字符，正确 \(correct)\n准确率 \(String(format: "%.1f", acc))%\n速度 \(String(format: "%.0f", cpm)) 字符/分\n英文 WPM \(String(format: "%.0f", wpmEn))，中文 \(String(format: "%.0f", wpmZh)) 字/分",
                 "\(f(s)) s\n\(typedText.count) chars, \(correct) correct\nAccuracy \(String(format: "%.1f", acc))%\n\(String(format: "%.0f", cpm)) CPM\nWPM \(String(format: "%.0f", wpmEn)) / \(String(format: "%.0f", wpmZh))")
    }

    static func reactionBench(_ msS: String, _ ageS: String) -> String {
        guard let ms = n(msS), ms > 0 else { return t("填反应时间（毫秒）", "Enter reaction time in ms") }
        let age = n(ageS) ?? 20
        let avg = 200 + (age - 20) * 1.2
        let level: String
        if ms < 180 { level = t("极快，职业电竞水平", "Elite") }
        else if ms < 220 { level = t("很快", "Fast") }
        else if ms < 270 { level = t("正常偏好", "Above average") }
        else if ms < 330 { level = t("正常", "Average") }
        else { level = t("偏慢，注意休息", "Slow — rest up") }
        return t("\(Int(ms)) ms\n同龄参考 \(Int(avg)) ms\n水平：\(level)\n比参考\(ms < avg ? "快" : "慢") \(Int(abs(ms - avg))) ms\n人类视觉反应极限约 100 ms",
                 "\(Int(ms)) ms\nPeer average \(Int(avg)) ms\n\(level)\n\(Int(abs(ms - avg))) ms \(ms < avg ? "faster" : "slower")")
    }

    static func game2048(_ tileS: String) -> String {
        guard let tile = n(tileS), tile >= 4 else { return t("填目标方块，如 2048", "Enter a target tile like 2048") }
        let step = Int(log2(tile))
        let merges = (1 << (step - 1)) - 1
        let score = tile / 2 * Double(step) * 2
        let moves = merges * 2
        return t("合成 \(Int(tile)) 需要 \(merges) 次合并\n理论最低步数约 \(moves) 步\n理论分数约 \(score)\n4×4 棋盘能放下的最大块是 131072（几乎不可能）",
                 "To make \(Int(tile)): \(merges) merges\n≥ \(moves) moves\nScore ≈ \(score)")
    }

    static func morseCode(_ text: String, _ mode: String) -> String {
        let map: [Character: String] = [
            "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.",
            "G": "--.", "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
            "M": "--", "N": "-.", "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.",
            "S": "...", "T": "-", "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
            "Y": "-.--", "Z": "--..", "0": "-----", "1": ".----", "2": "..---",
            "3": "...--", "4": "....-", "5": ".....", "6": "-....", "7": "--...",
            "8": "---..", "9": "----."
        ]
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            var rev: [String: Character] = [:]
            for (k, v) in map { rev[v] = k }
            let words = text.components(separatedBy: "/")
            var out = ""
            for w in words {
                for code in w.split(separator: " ") {
                    if let ch = rev[String(code)] { out.append(ch) } else { out.append("?") }
                }
                out.append(" ")
            }
            return out.trimmingCharacters(in: .whitespaces)
        }
        let up = text.uppercased()
        var parts: [String] = []
        for ch in up {
            if ch == " " { parts.append("/"); continue }
            if let code = map[ch] { parts.append(code) }
        }
        let encoded = parts.joined(separator: " ")
        return t("\(encoded)\n\n字母之间一个空格，单词之间用 / 分隔", "\(encoded)\n\nSpace between letters, / between words")
    }

    // MARK: - 文本 / 文档

    static func pagination(_ text: String, _ perPage: String) -> String {
        let limit = max(50, Int(perPage.trimmingCharacters(in: .whitespaces)) ?? 800)
        let chars = Array(text)
        guard !chars.isEmpty else { return t("先粘一段文字", "Paste some text") }
        let pages = Int(ceil(Double(chars.count) / Double(limit)))
        var out = [t("共 \(chars.count) 字，每页约 \(limit) 字 → \(pages) 页", "\(chars.count) chars → \(pages) pages")]
        for i in 0..<min(pages, 8) {
            let start = i * limit
            let end = min(start + limit, chars.count)
            let preview = String(chars[start..<end]).prefix(40)
            out.append(t("第 \(i + 1) 页（\(start + 1)–\(end)）：\(preview)…", "Page \(i + 1): \(preview)…"))
        }
        return out.joined(separator: "\n")
    }

    static func markdownHTML(_ md: String) -> String {
        var out: [String] = []
        var inCode = false
        var inList = false
        for raw in md.components(separatedBy: "\n") {
            let line = raw
            if line.hasPrefix("```") {
                if inCode { out.append("</code></pre>"); inCode = false } else { out.append("<pre><code>"); inCode = true }
                continue
            }
            if inCode { out.append(line.replacingOccurrences(of: "<", with: "&lt;")); continue }
            if line.hasPrefix("#") {
                let level = min(6, line.prefix(while: { $0 == "#" }).count)
                let text = line.drop(while: { $0 == "#" }).trimmingCharacters(in: .whitespaces)
                out.append("<h\(level)>\(text)</h\(level)>")
                continue
            }
            if line.hasPrefix("- ") || line.hasPrefix("* ") {
                if !inList { out.append("<ul>"); inList = true }
                out.append("<li>\(line.dropFirst(2))</li>")
                continue
            }
            if inList {
                out.append("</ul>")
                inList = false
            }
            if line.trimmingCharacters(in: .whitespaces).isEmpty {
                out.append("")
                continue
            }
            var html = line
            html = html.replacingOccurrences(of: "**", with: "<b>")
            html = html.replacingOccurrences(of: "`", with: "<code>")
            out.append("<p>\(html)</p>")
        }
        if inList { out.append("</ul>") }
        if inCode { out.append("</code></pre>") }
        return out.joined(separator: "\n")
    }

    static func readingTime(_ text: String) -> String {
        let zh = text.filter { $0.unicodeScalars.first.map { $0.value > 0x2E80 } ?? false }.count
        let words = text.split { !$0.isLetter && !$0.isNumber }.count
        let minutes = Double(zh) / 400 + Double(words) / 220
        return t("中文 \(zh) 字 / 西文 \(words) 词\n按 400 字/分、220 词/分估算\n读完约 \(String(format: "%.1f", max(minutes, 0.3))) 分钟\n朗读约 \(String(format: "%.1f", max(minutes * 1.6, 0.4))) 分钟",
                 "\(zh) CJK / \(words) words\n≈ \(String(format: "%.1f", max(minutes, 0.3))) min to read\n≈ \(String(format: "%.1f", max(minutes * 1.6, 0.4))) min aloud")
    }

    static func jsonYaml(_ json: String, _ mode: String) -> String {
        guard let data = json.data(using: .utf8), let obj = try? JSONSerialization.jsonObject(with: data) else {
            return t("JSON 解析失败", "Invalid JSON")
        }
        var out: [String] = []
        func scalar(_ v: Any) -> String {
            if let str = v as? String { return str.contains(":") || str.isEmpty ? "\"\(str)\"" : str }
            if let b = v as? Bool { return b ? "true" : "false" }
            return "\(v)"
        }
        func emit(_ v: Any, _ indent: Int) {
            let pad = String(repeating: "  ", count: indent)
            if let dict = v as? [String: Any] {
                for (k, val) in dict.sorted(by: { $0.key < $1.key }) {
                    if val is [String: Any] || val is [Any] {
                        out.append("\(pad)\(k):")
                        emit(val, indent + 1)
                    } else {
                        out.append("\(pad)\(k): \(scalar(val))")
                    }
                }
            } else if let arr = v as? [Any] {
                for item in arr {
                    if item is [String: Any] {
                        out.append("\(pad)-")
                        emit(item, indent + 1)
                    } else {
                        out.append("\(pad)- \(scalar(item))")
                    }
                }
            }
        }
        emit(obj, 0)
        return t("YAML（简易转换，结构化场景够用）\n\n", "YAML (simple conversion)\n\n") + out.joined(separator: "\n")
    }

    static func jsonXml(_ json: String) -> String {
        guard let data = json.data(using: .utf8), let obj = try? JSONSerialization.jsonObject(with: data) else {
            return t("JSON 解析失败", "Invalid JSON")
        }
        var out: [String] = ["<?xml version=\"1.0\" encoding=\"UTF-8\"?>", "<root>"]
        func emit(_ v: Any, _ name: String, _ indent: Int) {
            let pad = String(repeating: "  ", count: indent)
            if let dict = v as? [String: Any] {
                out.append("\(pad)<\(name)>")
                for (k, val) in dict { emit(val, k, indent + 1) }
                out.append("\(pad)</\(name)>")
            } else if let arr = v as? [Any] {
                for item in arr { emit(item, "item", indent) }
            } else {
                let s = "\(v)".replacingOccurrences(of: "&", with: "&amp;").replacingOccurrences(of: "<", with: "&lt;")
                out.append("\(pad)<\(name)>\(s)</\(name)>")
            }
        }
        if let dict = obj as? [String: Any] {
            for (k, v) in dict { emit(v, k, 1) }
        } else {
            emit(obj, "value", 1)
        }
        out.append("</root>")
        return out.joined(separator: "\n")
    }

    static func tomlRead(_ text: String) -> String {
        var out: [String] = []
        var section = ""
        for raw in text.components(separatedBy: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") { continue }
            if line.hasPrefix("[") {
                section = line.trimmingCharacters(in: CharacterSet(charactersIn: "[]"))
                out.append("\n[\(section)]")
                continue
            }
            let kv = line.split(separator: "=", maxSplits: 1)
            if kv.count == 2 {
                let k = kv[0].trimmingCharacters(in: .whitespaces)
                let v = kv[1].trimmingCharacters(in: .whitespaces)
                out.append("\(section.isEmpty ? "" : section + ".")\(k) = \(v)")
            }
        }
        guard !out.isEmpty else { return t("没解析出键值，粘 TOML 配置试试", "Nothing parsed — paste TOML") }
        return out.joined(separator: "\n")
    }

    static func renamePreview(_ pattern: String, _ names: String) -> String {
        let list = names.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !list.isEmpty else { return t("每行一个文件名", "One file name per line") }
        var out: [String] = []
        for (i, name) in list.prefix(30).enumerated() {
            let ext = (name as NSString).pathExtension
            let base = (name as NSString).deletingPathExtension
            var newName = pattern
                .replacingOccurrences(of: "{n}", with: String(format: "%02d", i + 1))
                .replacingOccurrences(of: "{name}", with: base)
                .replacingOccurrences(of: "{ext}", with: ext)
                .replacingOccurrences(of: "{date}", with: "20261213")
            if !ext.isEmpty && !pattern.contains("{ext}") { newName += "." + ext }
            out.append("\(name)  →  \(newName)")
        }
        return out.joined(separator: "\n")
    }
}