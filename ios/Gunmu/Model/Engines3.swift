import Foundation

/// 第三批：日常 / iOS 开发 / 通用开发 / 设计 / 数据 / 趣味。全部纯本地。
enum E3 {

    // MARK: - 基础
    static func n(_ s: String) -> Double? { Engines.num(s) }
    static func f(_ v: Double) -> String { Engines.fmt(v) }
    static func tt(_ zh: String, _ en: String) -> String { L.t(zh, en) }

    static func numList(_ s: String) -> [Double] {
        s.components(separatedBy: CharacterSet(charactersIn: ",，、;； \n\t"))
            .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }
    }

    static func strList(_ s: String) -> [String] {
        s.components(separatedBy: CharacterSet(charactersIn: ",，、;；\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    static func need(_ v: Double?) -> String {
        L.t("数字填得不对", "Check the number")
    }

    // MARK: - 一、iOS 用户日常

    static func screenTime(_ h: String, _ m: String) -> String {
        guard let hh = n(h), let mm = n(m) else { return need(nil) }
        let total = hh * 60 + mm
        let week = total * 7 / 60
        return tt("每天 \(Int(total)) 分钟\n占清醒时间（16h）的 \(String(format: "%.1f", total / 960 * 100))%\n一周合计 \(String(format: "%.1f", week)) 小时\n一年 \(String(format: "%.0f", week * 52)) 小时 ≈ \(String(format: "%.0f", week * 52 / 24)) 天",
                  "\(Int(total)) min a day\n\(String(format: "%.1f", total / 960 * 100))% of 16 waking hours\n\(String(format: "%.1f", week)) h a week\n\(String(format: "%.0f", week * 52)) h a year ≈ \(String(format: "%.0f", week * 52 / 24)) days")
    }

    static func batteryRuntime(_ mah: String, _ watts: String) -> String {
        guard let c = n(mah), let w = n(watts), w > 0 else { return need(nil) }
        // 3.85V 标称，留 10% 余量
        let wh = c / 1000 * 3.85 * 0.9
        let hours = wh / w
        return tt("可用能量约 \(String(format: "%.2f", wh)) Wh\n按 \(f(w)) W 功耗 ≈ \(String(format: "%.1f", hours)) 小时\n重度使用按 70% 折算 ≈ \(String(format: "%.1f", hours * 0.7)) 小时",
                  "≈ \(String(format: "%.2f", wh)) Wh usable\nAt \(f(w)) W ≈ \(String(format: "%.1f", hours)) h\nHeavy use (70%) ≈ \(String(format: "%.1f", hours * 0.7)) h")
    }

    static func chargeTime(_ mah: String, _ watts: String, _ from: String) -> String {
        guard let c = n(mah), let w = n(watts), w > 0, let p = n(from) else { return need(nil) }
        let wh = c / 1000 * 3.85
        let need = wh * (1 - min(max(p, 0), 100) / 100)
        let h80 = wh * 0.8 / w
        let full = need / w / 0.85
        return tt("从 \(Int(p))% 充满约 \(String(format: "%.0f", full * 60)) 分钟\n充到 80% 约 \(String(format: "%.0f", h80 * 60)) 分钟\n（按 85% 转换效率估算，快充后段会自动降速）",
                  "\(Int(p))% → full ≈ \(String(format: "%.0f", full * 60)) min\nTo 80% ≈ \(String(format: "%.0f", h80 * 60)) min\n(assumes 85% efficiency; charging slows near full)")
    }

    static func icloud(_ photos: String, _ videos: String, _ backup: String, _ docs: String) -> String {
        guard let p = n(photos), let v = n(videos), let b = n(backup), let d = n(docs) else { return need(nil) }
        let total = p * 0.002 + v * 0.15 + b + d // 照片 2MB/张，视频 150MB/个
        var plan = "5 GB"
        if total > 5 { plan = "50 GB" }
        if total > 50 { plan = "200 GB" }
        if total > 200 { plan = "2 TB" }
        return tt("估算占用 \(String(format: "%.1f", total)) GB\n（照片 \(f(p)) 张 / 视频 \(f(v)) 个 / 备份 \(f(b)) MB / 文档 \(f(d)) MB）\n建议 \(plan) 套餐",
                  "Estimated \(String(format: "%.1f", total)) GB\n(\(f(p)) photos, \(f(v)) videos, \(f(b)) MB backup, \(f(d)) MB docs)\nSuggested plan: \(plan)")
    }

    static func storage(_ gb: String) -> String {
        guard let g = n(gb), g > 0 else { return need(nil) }
        let gib = g * 1_000_000_000 / 1_073_741_824
        return tt("标称 \(f(g)) GB\n实际 \(String(format: "%.1f", gib)) GiB\n差 \(String(format: "%.1f", g - gib)) GB（约 \(String(format: "%.1f", (g - gib) / g * 100))%）\n再扣系统占用，实际可用约 \(String(format: "%.1f", gib * 0.93)) GiB",
                  "Claimed \(f(g)) GB\nActual \(String(format: "%.1f", gib)) GiB\nGap \(String(format: "%.1f", g - gib)) GB\nAfter OS overhead ≈ \(String(format: "%.1f", gib * 0.93)) GiB free")
    }

    static func dataPlan(_ gb: String, _ days: String, _ used: String) -> String {
        guard let g = n(gb), let d = n(days), d > 0, let u = n(used) else { return need(nil) }
        let left = max(0, g - u)
        let perDay = left / d
        return tt("剩余 \(String(format: "%.1f", left)) GB\n剩 \(Int(d)) 天，每天可用 \(String(format: "%.2f", perDay)) GB\n每天 ≈ \(Int(perDay * 1024)) MB\n超量 1GB/5 元的话，超 \(String(format: "%.1f", max(0, u - g))) GB 要多花 \(String(format: "%.0f", max(0, u - g) * 5)) 元",
                  "\(String(format: "%.1f", left)) GB left\n\(Int(d)) days → \(String(format: "%.2f", perDay)) GB/day\n≈ \(Int(perDay * 1024)) MB a day")
    }

    static func tariff(_ r1: String, _ d1: String, _ r2: String, _ d2: String) -> String {
        guard let a1 = n(r1), let b1 = n(d1), let a2 = n(r2), let b2 = n(d2) else { return need(nil) }
        let c1 = a1 * 12, c2 = a2 * 12
        let better = c1 <= c2 ? L.t("第一个", "the first") : L.t("第二个", "the second")
        return tt("方案一：\(f(a1)) 元 × 12 = \(f(c1)) 元，共 \(f(b1)) GB\n方案二：\(f(a2)) 元 × 12 = \(f(c2)) 元，共 \(f(b2)) GB\n每年差 \(f(abs(c1 - c2))) 元\n更省的是\(better)\n每 GB 单价：\(String(format: "%.2f", a1 / max(b1, 0.01))) vs \(String(format: "%.2f", a2 / max(b2, 0.01))) 元",
                  "Plan A: \(f(a1))×12 = \(f(c1)), \(f(b1)) GB\nPlan B: \(f(a2))×12 = \(f(c2)), \(f(b2)) GB\nDifference \(f(abs(c1 - c2)))\nCheaper: \(better)")
    }

    static func installment(_ price: String, _ months: String, _ fee: String) -> String {
        guard let p = n(price), let m = n(months), m > 0, let fee = n(fee) else { return need(nil) }
        let total = p * (1 + fee / 100)
        let per = total / m
        // 手续费均摊的近似年化：2×月费率×12/(期数+1)
        let monthlyRate = fee / 100 / m
        let apr = monthlyRate * 24 / (m + 1) * 100 * 2
        return tt("每期 \(String(format: "%.2f", per)) 元\n总还款 \(String(format: "%.2f", total)) 元\n手续总额 \(String(format: "%.2f", total - p)) 元\n近似年化约 \(String(format: "%.1f", apr))%",
                  "\(String(format: "%.2f", per)) per month\nTotal \(String(format: "%.2f", total))\nFees \(String(format: "%.2f", total - p))\nApprox APR \(String(format: "%.1f", apr))%")
    }

    static func subs(_ text: String) -> String {
        let items = text.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        var sum = 0.0
        var lines: [String] = []
        for item in items {
            let parts = item.replacingOccurrences(of: "：", with: ":").split(separator: ":")
            let price = Double(parts.last.map(String.init)?.trimmingCharacters(in: .whitespaces) ?? "") ?? 0
            sum += price
            lines.append("\(parts.first.map(String.init) ?? item)  \(f(price))")
        }
        return tt("月支出 \(f(sum)) 元\n年支出 \(f(sum * 12)) 元\n共 \(items.count) 项\n\n", "Monthly \(f(sum))\nYearly \(f(sum * 12))\n\(items.count) items\n\n") + lines.joined(separator: "\n")
    }

    static func stackPrice(_ price: String, _ disc: String, _ threshold: String, _ minus: String) -> String {
        guard let p = n(price), let d = n(disc), let t = n(threshold), let m = n(minus) else { return need(nil) }
        let a = p * (1 - d / 100)
        let aCoupon = a >= t ? a - m : a
        let b = p >= t ? p - m : p
        let bCoupon = b * (1 - d / 100)
        let best = min(aCoupon, bCoupon)
        return tt("先打折再用券：\(String(format: "%.2f", aCoupon)) 元\n先用券再打折：\(String(format: "%.2f", bCoupon)) 元\n最省 \(String(format: "%.2f", best)) 元，省 \(String(format: "%.2f", p - best)) 元\n建议：\(aCoupon <= bCoupon ? "先打折" : "先凑满减")",
                  "Discount then coupon: \(String(format: "%.2f", aCoupon))\nCoupon then discount: \(String(format: "%.2f", bCoupon))\nBest \(String(format: "%.2f", best)), saved \(String(format: "%.2f", p - best))")
    }

    static func taxTip(_ price: String, _ tax: String, _ tip: String) -> String {
        guard let p = n(price), let t = n(tax), let r = n(tip) else { return need(nil) }
        let pre = p / (1 + t / 100)
        let tipAmount = pre * r / 100
        return tt("税前 \(String(format: "%.2f", pre))\n税额 \(String(format: "%.2f", p - pre))\n小费（按税前）\(String(format: "%.2f", tipAmount))\n合计 \(String(format: "%.2f", p + tipAmount))",
                  "Pre-tax \(String(format: "%.2f", pre))\nTax \(String(format: "%.2f", p - pre))\nTip \(String(format: "%.2f", tipAmount))\nTotal \(String(format: "%.2f", p + tipAmount))")
    }

    static func fx(_ amount: String, _ rate: String) -> String {
        guard let a = n(amount), let r = n(rate) else { return need(nil) }
        return tt("\(f(a)) × \(f(r)) = \(String(format: "%.2f", a * r))\n反向：1 单位 = \(String(format: "%.4f", 1 / r))",
                  "\(f(a)) × \(f(r)) = \(String(format: "%.2f", a * r))\nReverse: 1 unit = \(String(format: "%.4f", 1 / r))")
    }

    static func meeting(_ hour: String, _ offsets: String) -> String {
        guard let h = n(hour) else { return need(nil) }
        let list = numList(offsets)
        guard !list.isEmpty else { return tt("填几个时区偏移，比如 8,0,-5", "Enter offsets like 8,0,-5") }
        var lines: [String] = [tt("基准 \(Int(h)):00（UTC+8 计）", "Base \(Int(h)):00 from UTC+8")]
        for off in list {
            let local = (h + (off - 8) + 48).truncatingRemainder(dividingBy: 24)
            let status = (local >= 9 && local <= 18) ? L.t("工作时段 ✓", "work hours ✓") : L.t("休息 ✗", "off hours ✗")
            lines.append("UTC\(off >= 0 ? "+" : "")\(Int(off))  \(String(format: "%02d:00", Int(local)))  \(status)")
        }
        return lines.joined(separator: "\n")
    }

    static func jetlag(_ from: String, _ to: String, _ days: String) -> String {
        guard let a = n(from), let b = n(to), let d = n(days), d > 0 else { return need(nil) }
        let diff = Int(b - a)
        let shift = diff > 0 ? 1 : -1
        let absDiff = abs(diff)
        return tt("时差 \(absDiff) 小时（\(shift > 0 ? "往东飞" : "往西飞")）\n每天建议调整 \(min(1, absDiff)) 小时作息\n大约 \(max(1, absDiff / 2)) 天适应\n出发前 \(Int(d)) 天开始，每天\(shift > 0 ? "提前" : "推后") 30 分钟睡觉",
                  "\(absDiff) h jet lag (\(shift > 0 ? "eastbound" : "westbound"))\nShift bedtime ~1 h/day\nAbout \(max(1, absDiff / 2)) days to adapt")
    }

    static func dose(_ amount: String, _ per: String, _ weight: String, _ doseKg: String) -> String {
        guard let a = n(amount), let p = n(per), p > 0, let w = n(weight), let dk = n(doseKg) else { return need(nil) }
        let conc = a / p
        let needDose = w * dk
        let volume = needDose / conc
        return tt("浓度 \(String(format: "%.3f", conc)) mg/ml\n按 \(f(dk)) mg/kg × \(f(w)) kg = \(String(format: "%.1f", needDose)) mg\n需要 \(String(format: "%.2f", volume)) ml\n⚠️ 仅供参考，实际用药遵医嘱",
                  "Concentration \(String(format: "%.3f", conc)) mg/ml\nDose \(f(dk)) mg/kg × \(f(w)) kg = \(String(format: "%.1f", needDose)) mg\nVolume \(String(format: "%.2f", volume)) ml\n⚠️ Reference only — follow your doctor")
    }

    static func unitPrice(_ p1: String, _ a1: String, _ p2: String, _ a2: String) -> String {
        guard let x = n(p1), let y = n(a1), y > 0, let u = n(p2), let v = n(a2), v > 0 else { return need(nil) }
        let u1 = x / y, u2 = u / v
        return tt("A：\(String(format: "%.3f", u1)) 元/单位\nB：\(String(format: "%.3f", u2)) 元/单位\n\(u1 <= u2 ? "A" : "B") 更便宜，每单位省 \(String(format: "%.3f", abs(u1 - u2))) 元",
                  "A: \(String(format: "%.3f", u1)) per unit\nB: \(String(format: "%.3f", u2)) per unit\n\(u1 <= u2 ? "A" : "B") is cheaper by \(String(format: "%.3f", abs(u1 - u2)))")
    }

    static func coffee(_ grams: String, _ ratio: String) -> String {
        guard let g = n(grams), let r = n(ratio), r > 0 else { return need(nil) }
        let water = g * r
        let cups = water / 240
        return tt("粉 \(f(g)) g\n水 \(String(format: "%.0f", water)) ml（比例 1:\(f(r))）\n约 \(String(format: "%.1f", cups)) 杯\n萃取时间参考 2:30–3:30",
                  "Coffee \(f(g)) g\nWater \(String(format: "%.0f", water)) ml (1:\(f(r)))\n≈ \(String(format: "%.1f", cups)) cups\nBrew 2:30–3:30")
    }

    static func baking(_ flour: String, _ hydration: String, _ yeast: String) -> String {
        guard let fl = n(flour), let h = n(hydration), let y = n(yeast) else { return need(nil) }
        let water = fl * h / 100
        let yeastG = fl * y / 100
        let salt = fl * 0.02
        return tt("面粉 100%（\(f(fl)) g）\n水 \(f(h))% = \(String(format: "%.0f", water)) g\n酵母 \(f(y))% = \(String(format: "%.1f", yeastG)) g\n盐 2% = \(String(format: "%.1f", salt)) g\n总面团 \(String(format: "%.0f", fl + water + yeastG + salt)) g",
                  "Flour 100% (\(f(fl)) g)\nWater \(f(h))% = \(String(format: "%.0f", water)) g\nYeast \(f(y))% = \(String(format: "%.1f", yeastG)) g\nSalt 2% = \(String(format: "%.1f", salt)) g\nDough \(String(format: "%.0f", fl + water + yeastG + salt)) g")
    }

    private static let careTable: [(String, String)] = [
        ("水洗", "30°C 常规水洗"), ("手洗", "手洗，不超过 40°C"),
        ("漂白", "允许氧漂，不可氯漂"), ("烘干", "低温滚筒烘干"),
        ("熨烫", "中温熨烫（150°C）"), ("干洗", "仅干洗"),
        ("不可", "禁止该项处理")
    ]

    static func careLabel(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces)
        if key.isEmpty {
            return careTable.map { "\($0.0)：\($0.1)" }.joined(separator: "\n")
        }
        let hits = careTable.filter { $0.0.contains(key) || $0.1.contains(key) }
        return hits.isEmpty ? L.t("没查到这个符号，试试：水洗 / 漂白 / 烘干 / 熨烫 / 干洗", "Not found — try wash, bleach, dry, iron, dry-clean") : hits.map { "\($0.0)：\($0.1)" }.joined(separator: "\n")
    }

    static func sizeConv(_ cn: String, _ kind: String) -> String {
        guard let c = n(cn) else { return need(nil) }
        if kind.contains("鞋") || kind.lowercased().contains("shoe") {
            let eu = c
            let us = eu - 33
            let uk = eu - 33.5
            let cm = (eu + 10) / 2 * 0.65 + 3.5
            return tt("欧码 \(f(eu))\n美码 \(String(format: "%.1f", us))\n英码 \(String(format: "%.1f", uk))\n脚长 ≈ \(String(format: "%.1f", cm)) cm",
                      "EU \(f(eu))\nUS \(String(format: "%.1f", us))\nUK \(String(format: "%.1f", uk))\nFoot ≈ \(String(format: "%.1f", cm)) cm")
        }
        let table: [(String, Double, Double)] = [("XS", 155, 78), ("S", 160, 84), ("M", 168, 90), ("L", 175, 96), ("XL", 182, 102)]
        let hit = table.min { abs($0.1 - c) < abs($1.1 - c) }!
        return tt("身高 \(f(c)) cm → 建议 \(hit.0)\n参考：\(hit.0) 对应 \(Int(hit.1)) cm / 胸围 \(Int(hit.2)) cm",
                  "Height \(f(c)) cm → \(hit.0)\n\(hit.0): \(Int(hit.1)) cm / chest \(Int(hit.2)) cm")
    }

    static func roomArea(_ l: String, _ w: String, _ tw: String, _ th: String) -> String {
        guard let a = n(l), let b = n(w), let c = n(tw), let d = n(th), c > 0, d > 0 else { return need(nil) }
        let area = a * b
        let tileArea = c * d / 10000 // cm² → m²
        let count = area / tileArea * 1.05
        return tt("面积 \(String(format: "%.2f", area)) m²\n单块 \(f(c))×\(f(d)) cm = \(String(format: "%.4f", tileArea)) m²\n需要 \(Int(ceil(count))) 块（含 5% 损耗）\n约 \(Int(ceil(count / 10)) * 10) 块整箱",
                  "Area \(String(format: "%.2f", area)) m²\nTile \(f(c))×\(f(d)) cm\nNeed \(Int(ceil(count))) tiles (+5%)\nAbout \(Int(ceil(count / 10)) * 10) in boxes")
    }

    static func paint(_ area: String, _ coverage: String, _ coats: String) -> String {
        guard let a = n(area), let c = n(coverage), c > 0, let k = n(coats) else { return need(nil) }
        let liters = a * k / c
        return tt("涂刷面积 \(f(a)) m² × \(f(k)) 遍\n每升涂布 \(f(c)) m²\n需要 \(String(format: "%.1f", liters)) L\n按 5L 一桶 ≈ \(Int(ceil(liters / 5))) 桶",
                  "\(f(a)) m² × \(f(k)) coats\n\(f(c)) m²/L\nNeed \(String(format: "%.1f", liters)) L\n≈ \(Int(ceil(liters / 5))) cans of 5 L")
    }

    // MARK: - 六、iOS 开发专用

    private static let devices: [(String, String, String)] = [
        ("iPhone 16 Pro Max", "1320×2868", "@3x · 440×956pt"),
        ("iPhone 16 Pro", "1206×2622", "@3x · 402×874pt"),
        ("iPhone 16 / 15", "1179×2556", "@3x · 393×852pt"),
        ("iPhone 16 Plus", "1290×2796", "@3x · 430×932pt"),
        ("iPhone SE 3", "750×1334", "@2x · 375×667pt"),
        ("iPhone 14", "1170×2532", "@3x · 390×844pt"),
        ("iPad Pro 13", "2064×2752", "@2x · 1032×1376pt"),
        ("iPad mini", "1488×2266", "@2x · 744×1133pt")
    ]

    static func deviceSpecs(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? devices : devices.filter { $0.0.lowercased().contains(key) }
        guard !hits.isEmpty else { return tt("没这个机型，试试 iPhone 16 / iPad", "Model not found — try iPhone 16 / iPad") }
        return hits.map { "\($0.0)\n  \($0.1)  \($0.2)" }.joined(separator: "\n")
    }

    static func ptpx(_ v: String, _ scale: String) -> String {
        guard let x = n(v), let s = n(scale), s > 0 else { return need(nil) }
        return tt("\(f(x)) pt = \(f(x * s)) px @\(f(s))x\n反算 \(f(x)) px = \(String(format: "%.1f", x / s)) pt",
                  "\(f(x)) pt = \(f(x * s)) px @\(f(s))x\n\(f(x)) px = \(String(format: "%.1f", x / s)) pt")
    }

    static func layoutMath(_ total: String, _ count: String, _ gap: String) -> String {
        guard let t = n(total), let c = n(count), c > 0, let g = n(gap) else { return need(nil) }
        let item = (t - g * (c - 1)) / c
        return tt("容器 \(f(t)) pt，\(Int(c)) 列，间距 \(f(g)) pt\n每项宽度 \(String(format: "%.2f", item)) pt\n占比 \(String(format: "%.1f", item / t * 100))%\n检查：\(String(format: "%.2f", item)) × \(Int(c)) + \(f(g)) × \(Int(c - 1)) = \(f(t))",
                  "\(f(t)) pt, \(Int(c)) columns, \(f(g)) pt gap\nItem width \(String(format: "%.2f", item)) pt\n\(String(format: "%.1f", item / t * 100))% of container")
    }

    static func hexSwift(_ hex: String) -> String {
        let clean = hex.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        guard clean.count >= 6, let v = UInt32(clean.prefix(6), radix: 16) else { return need(nil) }
        let r = Double((v >> 16) & 0xFF) / 255
        let g = Double((v >> 8) & 0xFF) / 255
        let b = Double(v & 0xFF) / 255
        return """
        Color(red: \(String(format: "%.3f", r)), green: \(String(format: "%.3f", g)), blue: \(String(format: "%.3f", b)))

        Color(uiColor: UIColor(red: \(String(format: "%.3f", r)), green: \(String(format: "%.3f", g)), blue: \(String(format: "%.3f", b)), alpha: 1))

        #\(clean.uppercased().prefix(6))
        """
    }

    static func uiColor(_ hex: String) -> String {
        let clean = hex.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        guard clean.count >= 6, let v = UInt32(clean.prefix(6), radix: 16) else { return need(nil) }
        return tt("R \(Int((v >> 16) & 0xFF))  G \(Int((v >> 8) & 0xFF))  B \(Int(v & 0xFF))\nUIColor(red: \(String(format: "%.3f", Double((v >> 16) & 0xFF) / 255)), green: \(String(format: "%.3f", Double((v >> 8) & 0xFF) / 255)), blue: \(String(format: "%.3f", Double(v & 0xFF) / 255)), alpha: 1)",
                  "R \(Int((v >> 16) & 0xFF))  G \(Int((v >> 8) & 0xFF))  B \(Int(v & 0xFF))")
    }

    private static let symbols: [(String, String)] = [
        ("house", "首页"), ("gearshape", "设置"), ("magnifyingglass", "搜索"),
        ("person", "用户"), ("bell", "通知"), ("heart", "喜欢"),
        ("star", "收藏"), ("trash", "删除"), ("square.and.arrow.up", "分享"),
        ("plus", "新增"), ("checkmark", "对勾"), ("xmark", "关闭"),
        ("chevron.right", "右箭头"), ("arrow.clockwise", "刷新"), ("camera", "相机"),
        ("photo", "照片"), ("doc", "文档"), ("folder", "文件夹"),
        ("lock", "锁"), ("key", "钥匙"), ("creditcard", "卡片"),
        ("cart", "购物车"), ("bag", "购物袋"), ("map", "地图"),
        ("clock", "时钟"), ("calendar", "日历"), ("envelope", "邮件"),
        ("message", "消息"), ("phone", "电话"), ("wifi", "WiFi")
    ]

    static func sfSymbols(_ q: String) -> String {
        let key = q.trimmingCharacters(in: .whitespaces).lowercased()
        let hits = key.isEmpty ? symbols : symbols.filter { $0.0.contains(key) || $0.1.contains(key) }
        guard !hits.isEmpty else { return tt("没匹配到，试试 house / photo / lock", "No match — try house / photo / lock") }
        return hits.map { "\($0.0)  —  \($0.1)" }.joined(separator: "\n")
    }

    static func typeScale(_ base: String, _ ratio: String) -> String {
        guard let b = n(base), b > 0, let r = n(ratio), r > 1 else { return need(nil) }
        var lines: [String] = []
        for i in -2...5 {
            let size = b * pow(r, Double(i))
            lines.append("Lv\(i + 3)  \(String(format: "%.1f", size)) pt")
        }
        return lines.joined(separator: "\n")
    }

    static func iconSizes(_ q: String) -> String {
        let list = ["20×20 @2x @3x", "29×29 @2x @3x", "40×40 @2x @3x", "60×60 @2x @3x",
                    "76×76 @1x @2x", "83.5×83.5 @2x", "1024×1024 @1x"]
        if q.trimmingCharacters(in: .whitespaces).isEmpty { return list.joined(separator: "\n") }
        return list.filter { $0.contains(q.trimmingCharacters(in: .whitespaces)) }.joined(separator: "\n")
    }

    static func launchSizes() -> String {
        return ["1170×2532", "1179×2556", "1206×2622", "1290×2796", "1320×2868",
                "1488×2266（iPad mini）", "2064×2752（iPad Pro 13）"].joined(separator: "\n")
    }

    static func bundleID(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespaces)
        let parts = t.split(separator: ".")
        var issues: [String] = []
        if parts.count < 2 { issues.append(L.t("至少要两段，如 com.company.app", "Need at least two segments")) }
        if t.range(of: "^[A-Za-z][A-Za-z0-9.]*$", options: .regularExpression) == nil {
            issues.append(L.t("只能字母开头，含字母数字和点", "Must start with a letter; letters, digits, dots only"))
        }
        if t.contains("..") { issues.append(L.t("不能有连续的点", "No consecutive dots")) }
        if t.count > 155 { issues.append(L.t("超过 155 字符", "Over 155 characters")) }
        return issues.isEmpty ? L.t("✓ 格式看起来没问题\n\(t)", "✓ Looks valid\n\(t)") : issues.joined(separator: "\n")
    }

    static func semver(_ a: String, _ b: String) -> String {
        func parse(_ s: String) -> [Int] {
            s.trimmingCharacters(in: .whitespaces).split(separator: ".").map { Int($0.prefix(while: { $0.isNumber })) ?? 0 }
        }
        let x = parse(a), y = parse(b)
        var result = L.t("相同", "equal")
        for i in 0..<3 {
            let l = i < x.count ? x[i] : 0
            let r = i < y.count ? y[i] : 0
            if l != r { result = l > r ? L.t("\(a) 更新", "\(a) is newer") : L.t("\(b) 更新", "\(b) is newer"); break }
        }
        return L.t("比较结果：\(result)\n下一版建议：\(x[0]).\(x[1]).\((x.count > 2 ? x[2] : 0) + 1)\n大版本：\(x[0] + 1).0.0",
                  "Result: \(result)\nNext patch: \(x[0]).\(x[1]).\((x.count > 2 ? x[2] : 0) + 1)\nNext major: \(x[0] + 1).0.0")
    }

    static func asoLimits(_ title: String, _ sub: String, _ keywords: String) -> String {
        let t = title.count, s = sub.count, k = keywords.count
        return L.t("标题 \(t)/30 \(t <= 30 ? "✓" : "✗ 超了") \n副标题 \(s)/30 \(s <= 30 ? "✓" : "✗ 超了") \n关键词 \(k)/100 \(k <= 100 ? "✓" : "✗ 超了") \n关键词不要空格分隔，用英文逗号，能省字符",
                   "Title \(t)/30 \(t <= 30 ? "✓" : "✗ over")\nSubtitle \(s)/30 \(s <= 30 ? "✓" : "✗ over")\nKeywords \(k)/100 \(k <= 100 ? "✓" : "✗ over")\nSeparate keywords with commas, not spaces")
    }

    static func screenshotSpec(_ q: String) -> String {
        let list = [("6.9\"", "1320×2868 或 2868×1320"),
                    ("6.5\"", "1284×2778 或 2778×1284"),
                    ("5.5\"", "1242×2208 或 2208×1242"),
                    ("iPad 13\"", "2064×2752 或 2752×2064")]
        let key = q.trimmingCharacters(in: .whitespaces)
        let hits = key.isEmpty ? list : list.filter { $0.0.contains(key) }
        return hits.map { "\($0.0)  \($0.1)" }.joined(separator: "\n")
    }

    static func privacyManifest(_ q: String) -> String {
        let apis: [(String, String)] = [
            ("相册", "NSPrivacyAccessedAPICategoryPhotoLibrary"),
            ("文件", "NSPrivacyAccessedAPICategoryFileTimestamp"),
            ("磁盘", "NSPrivacyAccessedAPICategoryDiskSpace"),
            ("开机时间", "NSPrivacyAccessedAPICategorySystemBootTime"),
            ("用户默认", "NSPrivacyAccessedAPICategoryUserDefaults")
        ]
        let hit = apis.filter { q.contains($0.0) || q.lowercased().contains($0.1.lowercased()) }
        let chosen = hit.isEmpty ? apis : hit
        var out = ["<key>NSPrivacyAccessedAPITypes</key>", "<array>"]
        for a in chosen {
            out.append("  <dict><key>NSPrivacyAccessedAPIType</key><string>\(a.1)</string>")
            out.append("  <key>NSPrivacyAccessedAPITypeReasons</key><array><string>CA92.1</string></array></dict>")
        }
        out.append("</array>")
        out.append(L.t("// 原因码按实际用途改，CA92.1 是「仅本 App 内使用」", "// Replace reason codes with your real use case"))
        return out.joined(separator: "\n")
    }

    static func plistSnippets(_ q: String) -> String {
        let table: [(String, String)] = [
            ("相机", "NSCameraUsageDescription"),
            ("相册", "NSPhotoLibraryUsageDescription"),
            ("相册写入", "NSPhotoLibraryAddUsageDescription"),
            ("麦克风", "NSMicrophoneUsageDescription"),
            ("定位", "NSLocationWhenInUseUsageDescription"),
            ("通知", "无需 plist，运行时申请"),
            ("通讯录", "NSContactsUsageDescription"),
            ("日历", "NSCalendarsUsageDescription"),
            ("运动", "NSMotionUsageDescription"),
            ("本地网络", "NSLocalNetworkUsageDescription")
        ]
        let hits = q.trimmingCharacters(in: .whitespaces).isEmpty ? table : table.filter { $0.0.contains(q) || $0.1.lowercased().contains(q.lowercased()) }
        guard !hits.isEmpty else { return L.t("试试：相机 / 相册 / 麦克风 / 定位", "Try camera / photos / mic / location") }
        var out: [String] = []
        for h in hits {
            out.append("<key>\(h.1)</key>")
            out.append("<string>\(L.t("用于\(h.0)功能所需的必要处理", "Required to provide \(h.1) functionality"))</string>")
        }
        return out.joined(separator: "\n")
    }

    static func usageLint(_ text: String) -> String {
        let t = text
        var issues: [String] = []
        if t.count < 10 { issues.append(L.t("太短，审核会问用途", "Too short — review may reject")) }
        if t.contains("需要权限") || t.contains("permission") { issues.append(L.t("别写「需要权限」这种空话", "Avoid generic 'needs permission' wording")) }
        if !t.contains("用于") && !t.contains("to ") { issues.append(L.t("建议写清「用于做什么」", "State what it is used for")) }
        return issues.isEmpty ? L.t("✓ 文案看起来够具体", "✓ Looks specific enough") : issues.joined(separator: "\n")
    }

    static func deepLink(_ url: String) -> String {
        guard let u = URLComponents(string: url.trimmingCharacters(in: .whitespaces)) else { return need(nil) }
        let items = u.queryItems ?? []
        var out = [L.t("scheme：\(u.scheme ?? "—")", "scheme: \(u.scheme ?? "—")"),
                   L.t("host：\(u.host ?? "—")", "host: \(u.host ?? "—")"),
                   L.t("path：\(u.path)", "path: \(u.path)")]
        if items.isEmpty { out.append(L.t("无参数", "No query")) }
        for i in items { out.append("  \(i.name) = \(i.value ?? "")") }
        return out.joined(separator: "\n")
    }

    static func aasa(_ path: String, _ rules: String) -> String {
        let p = path.trimmingCharacters(in: .whitespaces)
        let rs = rules
        let covered = rs.contains(p) || rs.contains("*") || (p.hasPrefix("/") && rs.contains(p.split(separator: "/").dropLast().joined(separator: "/")))
        return L.t("目标路径 \(p)\n规则 \(rs.isEmpty ? "（空）" : rs)\n\(covered ? "✓ 看起来能覆盖" : "✗ 规则没覆盖这个路径，链接会掉到 Safari")",
                   "Path \(p)\nRules \(rs.isEmpty ? "(empty)" : rs)\n\(covered ? "✓ likely covered" : "✗ not covered — link falls back to Safari")")
    }

    static func buildCompare(_ a: String, _ b: String) -> String {
        func parse(_ s: String) -> (Int, Int) {
            let parts = s.trimmingCharacters(in: .whitespaces).split(separator: "(").map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "() ")) }
            let v = parts.first?.split(separator: ".").compactMap { Int($0) } ?? []
            let build = parts.count > 1 ? (Int(parts[1]) ?? 0) : 0
            return (v.prefix(3).reduce(0) { $0 * 1000 + $1 }, build)
        }
        let x = parse(a), y = parse(b)
        let result = x.0 == y.0 ? (x.1 == y.1 ? L.t("一样", "same") : (x.1 > y.1 ? L.t("前者 build 更大", "first has higher build") : L.t("后者 build 更大", "second has higher build")))
            : (x.0 > y.0 ? L.t("前者版本更高", "first is newer") : L.t("后者版本更高", "second is newer"))
        return L.t("\(result)\n前者 \(a)\n后者 \(b)", "\(result)\nA \(a)\nB \(b)")
    }

    static func udid(_ s: String) -> String {
        let clean = s.filter { $0.isHexDigit }.uppercased()
        guard clean.count >= 24 else { return L.t("UDID 一般 25 位十六进制（或 40 位）", "UDIDs are usually 24–40 hex chars") }
        let formatted = clean.count == 25 ? String(clean.prefix(8)) + "-" + String(clean.dropFirst(8)) : clean
        return L.t("\(clean)\n长度 \(clean.count)\n\(formatted)", "\(clean)\nLength \(clean.count)\n\(formatted)")
    }

    static func derivedData(_ modules: String) -> String {
        guard let m = n(modules), m > 0 else { return need(nil) }
        let per = 40.0 // MB/模块 经验值
        return L.t("\(Int(m)) 个模块 ≈ \(String(format: "%.1f", m * per / 1024)) GB\n清理后首次编译会慢 2–5 分钟\n建议保留最近 3 天：约 \(String(format: "%.1f", m * per * 0.4 / 1024)) GB",
                   "\(Int(m)) modules ≈ \(String(format: "%.1f", m * per / 1024)) GB\nFirst build after cleaning takes 2–5 min\nKeeping 3 days ≈ \(String(format: "%.1f", m * per * 0.4 / 1024)) GB")
    }

    static func locCount(_ text: String) -> String {
        let lines = text.components(separatedBy: "\n")
        var code = 0, comment = 0, blank = 0
        for l in lines {
            let t = l.trimmingCharacters(in: .whitespaces)
            if t.isEmpty { blank += 1 }
            else if t.hasPrefix("//") || t.hasPrefix("/*") || t.hasPrefix("*") { comment += 1 }
            else { code += 1 }
        }
        let ratio = code + comment > 0 ? Double(comment) / Double(code + comment) * 100 : 0
        return L.t("总行 \(lines.count)\n代码 \(code)\n注释 \(comment)（\(String(format: "%.0f", ratio))%）\n空行 \(blank)",
                   "Total \(lines.count)\nCode \(code)\nComments \(comment) (\(String(format: "%.0f", ratio))%)\nBlank \(blank)")
    }

    static func swiftLintLite(_ text: String) -> String {
        var issues: [String] = []
        if text.contains("!") && text.contains(" as!") { issues.append(L.t("有强制转换 as!，崩了就是崩了", "Force casts (as!) can crash")) }
        if text.range(of: "\\btry!", options: .regularExpression) != nil { issues.append(L.t("有 try!，建议改 do/catch", "try! — prefer do/catch")) }
        if text.contains("TODO") || text.contains("FIXME") { issues.append(L.t("还有 TODO/FIXME", "TODO/FIXME left")) }
        let longLines = text.components(separatedBy: "\n").filter { $0.count > 120 }.count
        if longLines > 0 { issues.append(L.t("\(longLines) 行超过 120 字符", "\(longLines) lines over 120 chars")) }
        let shortNames = text.range(of: "\\b(let|var) [a-z]\\b", options: .regularExpression) != nil
        if shortNames { issues.append(L.t("有单字母变量名", "Single-letter variable names")) }
        return issues.isEmpty ? L.t("✓ 没扫出常见问题", "✓ No common issues found") : issues.joined(separator: "\n")
    }

    static func regexSwift(_ pattern: String) -> String {
        let escaped = pattern.replacingOccurrences(of: "\\", with: "\\\\").replacingOccurrences(of: "\"", with: "\\\"")
        return """
        let pattern = "\(escaped)"
        let regex = try NSRegularExpression(pattern: pattern)
        let range = NSRange(text.startIndex..., in: text)
        let matches = regex.matches(in: text, range: range)
        for m in matches {
            if let r = Range(m.range, in: text) { print(text[r]) }
        }
        """
    }

    static func crashLog(_ text: String) -> String {
        let lines = text.components(separatedBy: "\n")
        var out: [String] = []
        for line in lines.prefix(40) {
            for key in ["Exception Type", "Termination Reason", "Triggered by Thread", "Incident Identifier", "Hardware Model", "OS Version"] {
                if line.contains(key) { out.append(line.trimmingCharacters(in: .whitespaces)) }
            }
        }
        if out.isEmpty { return L.t("没读到关键字段，粘一份完整的 .ips 头部试试", "No key fields found — paste the .ips header") }
        out.append(L.t("下一步：把第 0 帧的镜像名 + 偏移丢给 atos 或 Xcode 符号化", "Next: symbolicate the frame 0 image + offset"))
        return out.joined(separator: "\n")
    }
}