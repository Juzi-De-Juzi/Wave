import Foundation
import CryptoKit

enum Engines {

    // MARK: - 通用

    static func fmt(_ v: Double) -> String {
        if v.isNaN || v.isInfinite { return L.t("结果无效", "Invalid result") }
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
        guard let v = Expr.eval(expr) else {
            return L.t("算式看不懂，检查括号和运算符", "Can't parse that expression — check brackets and operators")
        }
        return fmt(v)
    }

    // MARK: - 进制

    static func base(_ value: String, _ from: String, _ to: String) -> String {
        guard let f = Int(from.trimmingCharacters(in: .whitespaces)), let t = Int(to.trimmingCharacters(in: .whitespaces)),
              (2...36).contains(f), (2...36).contains(t) else {
            return L.t("进制要填 2 到 36 之间的整数", "Base must be an integer between 2 and 36")
        }
        let s = value.trimmingCharacters(in: .whitespaces).uppercased()
        guard let n = Int64(s, radix: f) else {
            return L.t("这个数在 \(f) 进制下不合法", "Not a valid base-\(f) number")
        }
        var out = String(n, radix: t, uppercase: true)
        if t == 2 {
            out = String(n, radix: 2)
        }
        return L.t("\(f) 进制 \(s)\n= \(t) 进制 \(out)\n= 十进制 \(n)",
                   "base \(f): \(s)\n= base \(t): \(out)\n= decimal: \(n)")
    }

    // MARK: - 百分比

    static func percent(_ totalS: String, _ pS: String) -> String {
        guard let total = need(totalS), let p = need(pS) else { return L.t("请填数字", "Please enter numbers") }
        let part = total * p / 100
        return L.t("\(pS)% 的 \(totalS) = \(fmt(part))\n加上它 = \(fmt(total + part))\n减去它 = \(fmt(total - part))",
                   "\(pS)% of \(totalS) = \(fmt(part))\nplus it = \(fmt(total + part))\nminus it = \(fmt(total - part))")
    }

    // MARK: - 贷款

    static func loan(_ amountS: String, _ yearsS: String, _ rateS: String) -> String {
        guard let amount = need(amountS), let years = need(yearsS), let rate = need(rateS), years > 0 else {
            return L.t("请填贷款金额、年限和年利率", "Please enter amount, years and annual rate")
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
        return L.t("等额本息\n每月还款 \(fmt(monthly)) 元\n利息合计 \(fmt(totalPay - amount)) 元\n还款总额 \(fmt(totalPay)) 元\n共 \(Int(n)) 期",
                   "Equal installment\nMonthly: \(fmt(monthly))\nTotal interest: \(fmt(totalPay - amount))\nTotal payable: \(fmt(totalPay))\n\(Int(n)) payments")
    }

    // MARK: - 小费

    static func tip(_ billS: String, _ peopleS: String, _ pctS: String) -> String {
        guard let bill = need(billS), let people = need(peopleS), let pct = need(pctS), people >= 1 else {
            return L.t("请填账单、人数和小费比例", "Please enter bill, people and tip percent")
        }
        let tip = bill * pct / 100
        let total = bill + tip
        return L.t("小费 \(fmt(tip)) 元\n合计 \(fmt(total)) 元\n每人 \(fmt(total / people)) 元（\(Int(people)) 人）",
                   "Tip: \(fmt(tip))\nTotal: \(fmt(total))\nEach: \(fmt(total / people)) (\(Int(people)) people)")
    }

    // MARK: - 折扣

    static func discount(_ priceS: String, _ offS: String, _ couponS: String) -> String {
        guard let price = need(priceS), let off = need(offS) else {
            return L.t("请填原价和折扣", "Please enter price and discount")
        }
        let coupon = need(couponS) ?? 0
        let afterOff = price * (1 - off / 100)
        let final = max(0, afterOff - coupon)
        return L.t("原价 \(fmt(price)) 元\n打 \(fmt(off))% 折 = \(fmt(afterOff)) 元\n再用券 \(fmt(coupon)) 元\n实付 \(fmt(final)) 元，省了 \(fmt(price - final)) 元",
                   "Price: \(fmt(price))\nAfter \(fmt(off))% off = \(fmt(afterOff))\nCoupon: \(fmt(coupon))\nPay: \(fmt(final)), saved \(fmt(price - final))")
    }

    // MARK: - 一元二次方程

    static func quadratic(_ aS: String, _ bS: String, _ cS: String) -> String {
        guard let a = need(aS), let b = need(bS), let c = need(cS) else {
            return L.t("请填 a、b、c", "Please enter a, b and c")
        }
        guard a != 0 else {
            guard b != 0 else {
                return L.t("a 和 b 都是 0，不是二次方程", "a and b are both 0 — not a quadratic equation")
            }
            return L.t("a=0 是一次方程\nx = \(fmt(-c / b))", "a=0, linear equation\nx = \(fmt(-c / b))")
        }
        let d = b * b - 4 * a * c
        if d > 0 {
            let r1 = (-b + d.squareRoot()) / (2 * a)
            let r2 = (-b - d.squareRoot()) / (2 * a)
            return L.t("判别式 Δ = \(fmt(d)) > 0，两个不等实根\nx₁ = \(fmt(r1))\nx₂ = \(fmt(r2))",
                       "Δ = \(fmt(d)) > 0, two real roots\nx₁ = \(fmt(r1))\nx₂ = \(fmt(r2))")
        } else if d == 0 {
            return L.t("判别式 Δ = 0，两个相等实根\nx₁ = x₂ = \(fmt(-b / (2 * a)))",
                       "Δ = 0, one repeated root\nx₁ = x₂ = \(fmt(-b / (2 * a)))")
        } else {
            let re = -b / (2 * a)
            let im = (-d).squareRoot() / (2 * a)
            return L.t("判别式 Δ = \(fmt(d)) < 0，一对共轭复根\nx₁ = \(fmt(re)) + \(fmt(abs(im)))i\nx₂ = \(fmt(re)) − \(fmt(abs(im)))i",
                       "Δ = \(fmt(d)) < 0, complex roots\nx₁ = \(fmt(re)) + \(fmt(abs(im)))i\nx₂ = \(fmt(re)) − \(fmt(abs(im)))i")
        }
    }

    // MARK: - 最大公约数

    static func gcdLcm(_ aS: String, _ bS: String) -> String {
        guard let a0 = Int(aS.trimmingCharacters(in: .whitespaces)),
              let b0 = Int(bS.trimmingCharacters(in: .whitespaces)),
              a0 > 0, b0 > 0 else {
            return L.t("填两个正整数", "Enter two positive integers")
        }
        var a = a0, b = b0
        while b != 0 { let t = a % b; a = b; b = t }
        let g = a
        let l = a0 / g * b0
        return L.t("最大公约数 \(g)\n最小公倍数 \(fmt(Double(l)))",
                   "GCD: \(g)\nLCM: \(fmt(Double(l)))")
    }

    // MARK: - 质因数分解

    static func primeFactors(_ s: String) -> String {
        guard let n0 = Int(s.trimmingCharacters(in: .whitespaces)), n0 >= 2, n0 <= 100_000_000 else {
            return L.t("填 2 到 1 亿之间的整数", "Enter an integer between 2 and 100,000,000")
        }
        var n = n0
        var factors: [Int] = []
        var d = 2
        while d * d <= n {
            while n % d == 0 {
                factors.append(d)
                n /= d
            }
            d += (d == 2 ? 1 : 2)
        }
        if n > 1 { factors.append(n) }

        if factors.count == 1 {
            return L.t("\(n0) 是质数", "\(n0) is prime")
        }
        var counts: [(Int, Int)] = []
        for f in factors {
            if let last = counts.last, last.0 == f {
                counts[counts.count - 1].1 += 1
            } else {
                counts.append((f, 1))
            }
        }
        let expr = counts.map { $0.1 == 1 ? "\($0.0)" : "\($0.0)^\($0.1)" }.joined(separator: " × ")
        return L.t("\(n0) = \(expr)\n共 \(factors.count) 个质因子", "\(n0) = \(expr)\n\(factors.count) prime factors")
    }

    // MARK: - 排列组合

    static func combination(_ nS: String, _ kS: String) -> String {
        guard let n = Int(nS.trimmingCharacters(in: .whitespaces)),
              let k0 = Int(kS.trimmingCharacters(in: .whitespaces)),
              n >= 0, k0 >= 0, k0 <= n, n <= 170 else {
            return L.t("n 要 ≥ k ≥ 0，且 n ≤ 170", "Need n ≥ k ≥ 0 and n ≤ 170")
        }
        func perm(_ n: Int, _ k: Int) -> Double {
            var r = 1.0
            if k == 0 { return 1 }
            for i in 0..<k { r *= Double(n - i) }
            return r
        }
        let c = perm(n, k0) / perm(k0, k0)
        return L.t("C(\(n), \(k0)) = \(fmt(c.rounded()))\nA(\(n), \(k0)) = \(fmt(perm(n, k0)))",
                   "C(\(n), \(k0)) = \(fmt(c.rounded()))\nP(\(n), \(k0)) = \(fmt(perm(n, k0)))")
    }

    // MARK: - 阶乘

    static func factorial(_ s: String) -> String {
        guard let n = Int(s.trimmingCharacters(in: .whitespaces)), n >= 0, n <= 20 else {
            return L.t("n 要在 0 到 20 之间", "n must be between 0 and 20")
        }
        var r = 1.0
        if n > 1 { for i in 2...n { r *= Double(i) } }
        return "\(n)! = \(fmt(r))"
    }

    // MARK: - 涨跌幅

    static func pctChange(_ oldS: String, _ newS: String) -> String {
        guard let o = need(oldS), let n = need(newS), o != 0 else {
            return L.t("请填原值和非零的原值", "Please enter a non-zero old value and a new value")
        }
        let change = (n - o) / abs(o) * 100
        let arrow = change > 0 ? "↑" : (change < 0 ? "↓" : "→")
        return L.t("\(arrow) \(fmt(abs(change)))%\n变化量 \(fmt(n - o))\n\(fmt(o)) → \(fmt(n))",
                   "\(arrow) \(fmt(abs(change)))%\nChange: \(fmt(n - o))\n\(fmt(o)) → \(fmt(n))")
    }

    // MARK: - 复利

    static func compound(_ principalS: String, _ rateS: String, _ yearsS: String) -> String {
        guard let p = need(principalS), let r0 = need(rateS), let y = need(yearsS), y > 0 else {
            return L.t("请填本金、年利率和年数", "Please enter principal, rate and years")
        }
        let r = r0 / 100
        let total = p * pow(1 + r, y)
        return L.t("终值 \(fmt(total)) 元\n利息 \(fmt(total - p)) 元\n本金 \(fmt(p)) 元 · 年利率 \(fmt(r0))% · \(fmt(y)) 年",
                   "Future value: \(fmt(total))\nInterest: \(fmt(total - p))\nPrincipal \(fmt(p)) · rate \(fmt(r0))% · \(fmt(y)) years")
    }

    // MARK: - 随机整数

    static func randomInts(_ minS: String, _ maxS: String, _ countS: String) -> String {
        guard let lo = Int(minS.trimmingCharacters(in: .whitespaces)),
              let hi = Int(maxS.trimmingCharacters(in: .whitespaces)),
              lo < hi else {
            return L.t("最小值要小于最大值", "Min must be less than max")
        }
        let n = max(1, min(200, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 1))
        let list = (0..<n).map { _ in Int.random(in: lo...hi) }
        return list.map(String.init).joined(separator: " ")
    }

    // MARK: - BMI

    static func bmi(_ hS: String, _ wS: String) -> String {
        guard let h = need(hS), let w = need(wS), h > 0 else {
            return L.t("请填身高和体重", "Please enter height and weight")
        }
        let m = h / 100
        let v = w / (m * m)
        var tag = L.t("正常", "Normal")
        if v < 18.5 { tag = L.t("偏瘦", "Underweight") }
        else if v < 24 { tag = L.t("正常", "Normal") }
        else if v < 28 { tag = L.t("偏胖", "Overweight") }
        else { tag = L.t("肥胖", "Obese") }
        let idealLow = 18.5 * m * m
        let idealHigh = 24 * m * m
        return L.t("BMI \(String(format: "%.1f", v))（\(tag)）\n健康体重范围 \(String(format: "%.1f", idealLow)) – \(String(format: "%.1f", idealHigh)) kg\n当前体重 \(wS) kg",
                   "BMI \(String(format: "%.1f", v)) (\(tag))\nHealthy weight \(String(format: "%.1f", idealLow)) – \(String(format: "%.1f", idealHigh)) kg\nCurrent \(wS) kg")
    }

    // MARK: - 基础代谢

    static func bmr(_ gender: String, _ hS: String, _ wS: String, _ ageS: String) -> String {
        guard let h = need(hS), let w = need(wS), let age = need(ageS), h > 0, w > 0, age > 0 else {
            return L.t("请填性别、身高、体重和年龄", "Please enter gender, height, weight and age")
        }
        let g = gender.trimmingCharacters(in: .whitespaces).lowercased()
        let male = g.hasPrefix("男") || g.hasPrefix("m")
        let base = 10 * w + 6.25 * h - 5 * age
        let v = male ? base + 5 : base - 161
        return L.t("基础代谢 BMR ≈ \(fmt(v.rounded())) kcal/天\n久坐 \(fmt((v * 1.2).rounded())) kcal\n轻度活动 \(fmt((v * 1.375).rounded())) kcal\n中度活动 \(fmt((v * 1.55).rounded())) kcal",
                   "BMR ≈ \(fmt(v.rounded())) kcal/day\nSedentary \(fmt((v * 1.2).rounded())) kcal\nLight activity \(fmt((v * 1.375).rounded())) kcal\nModerate \(fmt((v * 1.55).rounded())) kcal")
    }

    // MARK: - 配速

    static func pace(_ distS: String, _ timeS: String) -> String {
        guard let dist = need(distS), dist > 0 else {
            return L.t("距离要填正数", "Distance must be positive")
        }
        let parts = timeS.split(separator: ":").compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
        let seconds: Int
        if parts.count == 2 {
            seconds = parts[0] * 60 + parts[1]
        } else if parts.count == 1 {
            seconds = parts[0] * 60
        } else {
            return L.t("用时写成 25:30 这样（分:秒）", "Write the time like 25:30 (mm:ss)")
        }
        guard seconds > 0 else { return L.t("用时要是正数", "Time must be positive") }
        let perKm = Double(seconds) / dist
        let speed = dist / (Double(seconds) / 3600)
        return L.t("配速 \(String(format: "%d'%02d\"", Int(perKm) / 60, Int(perKm) % 60)) / 公里\n时速 \(String(format: "%.2f", speed)) km/h\n总用时 \(seconds / 60) 分 \(seconds % 60) 秒",
                   "Pace \(String(format: "%d'%02d\"", Int(perKm) / 60, Int(perKm) % 60)) / km\nSpeed \(String(format: "%.2f", speed)) km/h\nTotal \(seconds / 60)m \(seconds % 60)s")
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

    private static func weekdayName(_ date: Date) -> String {
        let idx = Calendar.current.component(.weekday, from: date) // 1 = Sunday
        let zh = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]
        let en = ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"]
        return L.t(zh[idx - 1], en[idx - 1])
    }

    static func timestamp(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        if let n = Double(t), n > 1000000 {
            let sec = n > 1e12 ? n / 1000 : n
            let d = Date(timeIntervalSince1970: sec)
            return L.t("\(dateTimeFmt.string(from: d))\n秒级 \(Int(sec))\n毫秒级 \(Int(sec * 1000))",
                       "\(dateTimeFmt.string(from: d))\nSeconds: \(Int(sec))\nMillis: \(Int(sec * 1000))")
        }
        if let d = dateTimeFmt.date(from: t) ?? dateFmt.date(from: t) {
            let sec = d.timeIntervalSince1970
            return L.t("秒级 \(Int(sec))\n毫秒级 \(Int(sec * 1000))\n\(dateTimeFmt.string(from: d))",
                       "Seconds: \(Int(sec))\nMillis: \(Int(sec * 1000))\n\(dateTimeFmt.string(from: d))")
        }
        return L.t("填 10 位/13 位时间戳，或 2026-12-13 这样的日期",
                   "Enter a 10/13-digit timestamp or a date like 2026-12-13")
    }

    static func dateCalc(_ a: String, _ b: String) -> String {
        guard let d1 = dateFmt.date(from: a.trimmingCharacters(in: .whitespaces)),
              let d2 = dateFmt.date(from: b.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2026-12-13 这样", "Write dates like 2026-12-13")
        }
        let days = Int((d2.timeIntervalSince1970 - d1.timeIntervalSince1970) / 86400)
        let absDays = abs(days)
        return L.t("相差 \(absDays) 天\n约 \(absDays / 7) 周 \(absDays % 7) 天\n约 \(absDays / 30) 个月\n\(days >= 0 ? "后者在后" : "后者在前")",
                   "\(absDays) days apart\n≈ \(absDays / 7) weeks \(absDays % 7) days\n≈ \(absDays / 30) months\n\(days >= 0 ? "end is later" : "end is earlier")")
    }

    static func countdown(_ s: String) -> String {
        guard let d = dateFmt.date(from: s.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2027-01-01 这样", "Write the date like 2027-01-01")
        }
        let cal = Calendar.current
        let start = cal.startOfDay(for: Date())
        let end = cal.startOfDay(for: d)
        let days = cal.dateComponents([.day], from: start, to: end).day ?? 0
        if days == 0 { return L.t("就是今天", "It's today") }
        if days > 0 { return L.t("还有 \(days) 天\n约 \(days / 7) 周", "\(days) days to go\n≈ \(days / 7) weeks") }
        return L.t("已经过去 \(-days) 天", "\(-days) days ago")
    }

    static func age(_ s: String) -> String {
        guard let d = dateFmt.date(from: s.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2008-05-20 这样", "Write the date like 2008-05-20")
        }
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
        return L.t("\(c.year ?? 0) 岁 \(c.month ?? 0) 个月 \(c.day ?? 0) 天\n一共 \(totalDays) 天\n距下次生日 \(toBirthday) 天",
                   "\(c.year ?? 0) years \(c.month ?? 0) months \(c.day ?? 0) days\n\(totalDays) days in total\n\(toBirthday) days to next birthday")
    }

    static func duration(_ s: String) -> String {
        guard let v = need(s), v >= 0 else { return L.t("填一个非负秒数", "Enter a non-negative number of seconds") }
        let total = Int(v.rounded())
        let d = total / 86400
        let h = (total % 86400) / 3600
        let m = (total % 3600) / 60
        let sec = total % 60
        return L.t("\(d) 天 \(h) 时 \(m) 分 \(sec) 秒\n合计 \(d * 24 + h) 小时 / \(total / 60) 分钟",
                   "\(d)d \(h)h \(m)m \(sec)s\n= \(d * 24 + h) hours / \(total / 60) minutes")
    }

    static func dateAdd(_ dateS: String, _ daysS: String) -> String {
        guard let d = dateFmt.date(from: dateS.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2026-12-13 这样", "Write the date like 2026-12-13")
        }
        guard let days = Int(daysS.trimmingCharacters(in: .whitespaces)) else {
            return L.t("天数要填整数", "Days must be an integer")
        }
        guard let target = Calendar.current.date(byAdding: .day, value: days, to: d) else {
            return L.t("算不出来", "Calculation failed")
        }
        return L.t("\(dateFmt.string(from: target)) \(weekdayName(target))\n原日期 \(dateFmt.string(from: d)) \(weekdayName(d))，\(days >= 0 ? "顺推" : "倒推") \(abs(days)) 天",
                   "\(dateFmt.string(from: target)) \(weekdayName(target))\nFrom \(dateFmt.string(from: d)) \(weekdayName(d)), \(days >= 0 ? "+" : "−")\(abs(days)) days")
    }

    static func weekday(_ s: String) -> String {
        guard let d = dateFmt.date(from: s.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2026-12-13 这样", "Write the date like 2026-12-13")
        }
        let cal = Calendar.current
        let day = cal.component(.day, from: d)
        let week = cal.component(.weekOfYear, from: d)
        return L.t("\(dateFmt.string(from: d)) 是 \(weekdayName(d))\n当年第 \(week) 周", "\(dateFmt.string(from: d)) is \(weekdayName(d))\nWeek \(week) of the year")
    }

    static func workdays(_ a: String, _ b: String) -> String {
        guard let d1 = dateFmt.date(from: a.trimmingCharacters(in: .whitespaces)),
              let d2 = dateFmt.date(from: b.trimmingCharacters(in: .whitespaces)) else {
            return L.t("日期写成 2026-12-13 这样", "Write dates like 2026-12-13")
        }
        let cal = Calendar.current
        let start = min(d1, d2), end = max(d1, d2)
        var work = 0, total = 0
        var cur = start
        while cur < end {
            total += 1
            let wd = cal.component(.weekday, from: cur)
            if wd != 1 && wd != 7 { work += 1 }
            guard let next = cal.date(byAdding: .day, value: 1, to: cur) else { break }
            cur = next
        }
        return L.t("工作日 \(work) 天\n自然日 \(total) 天\n周末 \(total - work) 天",
                   "\(work) workdays\n\(total) calendar days\n\(total - work) weekend days")
    }

    // MARK: - 编码

    static func hash(_ text: String, _ algo: String) -> String {
        guard let data = text.data(using: .utf8) else { return L.t("文本编码失败", "Text encoding failed") }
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
            return L.t("算法只支持 md5 / sha1 / sha256", "Supported: md5 / sha1 / sha256")
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }

    static func base64(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            guard let d = Data(base64Encoded: text.trimmingCharacters(in: .whitespacesAndNewlines)),
                  let s = String(data: d, encoding: .utf8) else {
                return L.t("不是合法的 Base64", "Not valid Base64")
            }
            return s
        }
        return Data(text.utf8).base64EncodedString()
    }

    static func urlCode(_ text: String, _ mode: String) -> String {
        if mode.trimmingCharacters(in: .whitespaces).lowercased() == "dec" {
            return text.removingPercentEncoding ?? L.t("不是合法的 URL 编码", "Not valid percent-encoding")
        }
        var allowed = CharacterSet.urlQueryAllowed
        allowed.remove(charactersIn: "&=?+/#")
        return text.addingPercentEncoding(withAllowedCharacters: allowed) ?? text
    }

    static func urlParse(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let c = URLComponents(string: t), let scheme = c.scheme else {
            return L.t("链接要带协议，比如 https://example.com", "URL needs a scheme, e.g. https://example.com")
        }
        var lines: [String] = []
        lines.append("scheme: \(scheme)")
        lines.append("host: \(c.host ?? "-")")
        if let port = c.port { lines.append("port: \(port)") }
        lines.append("path: \(c.path.isEmpty ? "/" : c.path)")
        if let items = c.queryItems, !items.isEmpty {
            lines.append(L.t("参数 \(items.count) 个：", "\(items.count) query items:"))
            for it in items {
                lines.append("  \(it.name) = \(it.value ?? "")")
            }
        } else {
            lines.append(L.t("没有查询参数", "No query items"))
        }
        if let frag = c.fragment { lines.append("fragment: \(frag)") }
        return lines.joined(separator: "\n")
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

    static func validate(_ kind: String, _ value: String) -> String {
        let v = value.trimmingCharacters(in: .whitespacesAndNewlines)
        let k = kind.trimmingCharacters(in: .whitespaces).lowercased()

        func check(_ pattern: String) -> Bool {
            v.range(of: pattern, options: .regularExpression) != nil
        }
        func ok(_ name: String, _ pass: Bool, _ hint: String) -> String {
            return pass
                ? L.t("✓ \(name)格式正确", "✓ Valid \(name)")
                : L.t("✗ \(name)格式不对\n\(hint)", "✗ Invalid \(name)\n\(hint)")
        }

        if k.contains("邮") || k.contains("mail") {
            return ok(L.t("邮箱", "email"), check("^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"),
                      L.t("例子：someone@example.com", "e.g. someone@example.com"))
        }
        if k.contains("手机") || k.contains("phone") {
            return ok(L.t("手机号", "phone"), check("^1[3-9]\\d{9}$"),
                      L.t("11 位，1 开头", "11 digits starting with 1"))
        }
        if k.contains("身份") || k.contains("id") {
            return ok(L.t("身份证", "ID card"), check("^\\d{17}[\\dXx]$"),
                      L.t("18 位，最后一位可以是 X", "18 characters, last may be X"))
        }
        if k.contains("银行") || k.contains("card") {
            let digits = v.filter { $0.isNumber }
            return ok(L.t("银行卡", "card"), luhnOK(digits),
                      L.t("12–19 位数字，且需通过 Luhn 校验", "12–19 digits, must pass Luhn check"))
        }
        if k.contains("url") || k.contains("链接") {
            let pass = URLComponents(string: v)?.host != nil
            return ok(L.t("网址", "URL"), pass, L.t("例子：https://example.com", "e.g. https://example.com"))
        }
        return L.t("类型填：邮箱 / 手机号 / 身份证 / 银行卡 / URL", "Type: email / phone / id / card / url")
    }

    private static func luhnOK(_ digits: String) -> Bool {
        guard digits.count >= 12, digits.count <= 19 else { return false }
        var sum = 0
        let reversed = digits.reversed().map { Int(String($0)) ?? 0 }
        for (i, d) in reversed.enumerated() {
            if i % 2 == 1 {
                let x = d * 2
                sum += x > 9 ? x - 9 : x
            } else {
                sum += d
            }
        }
        return sum % 10 == 0
    }

    // MARK: - 文本

    static func json(_ text: String) -> String {
        guard let data = text.data(using: .utf8) else { return L.t("文本编码失败", "Text encoding failed") }
        guard let obj = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) else {
            return L.t("不是合法 JSON", "Not valid JSON")
        }
        guard let pretty = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys, .fragmentsAllowed]),
              let s = String(data: pretty, encoding: .utf8) else {
            return L.t("格式化失败", "Formatting failed")
        }
        return s
    }

    static func jsonToCSV(_ text: String) -> String {
        guard let data = text.data(using: .utf8),
              let arr = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]],
              !arr.isEmpty else {
            return L.t("需要一个对象数组，比如 [{\"a\":1},{\"a\":2}]", "Needs an array of objects, e.g. [{\"a\":1},{\"a\":2}]")
        }
        var keys: [String] = []
        for obj in arr {
            for k in obj.keys.sorted() where !keys.contains(k) { keys.append(k) }
        }
        func esc(_ s: String) -> String {
            if s.contains(",") || s.contains("\"") || s.contains("\n") {
                return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
            }
            return s
        }
        func cell(_ v: Any?) -> String {
            switch v {
            case let s as String: return esc(s)
            case let n as NSNumber: return n.stringValue
            case .none: return ""
            default: return esc("\(v!)")
            }
        }
        var lines = [keys.map(esc).joined(separator: ",")]
        for obj in arr {
            lines.append(keys.map { cell(obj[$0]) }.joined(separator: ","))
        }
        return lines.joined(separator: "\n")
    }

    static func csvToJSON(_ text: String) -> String {
        let raw = text.replacingOccurrences(of: "\r\n", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: true)
            .map(String.init)
        guard raw.count >= 2 else {
            return L.t("至少要有表头加一行数据", "Need a header row and at least one data row")
        }
        let header = raw[0].split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        var rows: [[String: Any]] = []
        for line in raw.dropFirst() {
            let cells = line.split(separator: ",", omittingEmptySubsequences: false).map { $0.trimmingCharacters(in: .whitespaces) }
            var obj: [String: Any] = [:]
            for (i, key) in header.enumerated() {
                let v = i < cells.count ? cells[i] : ""
                if let d = Double(v), !v.isEmpty {
                    obj[key] = d
                } else {
                    obj[key] = v
                }
            }
            rows.append(obj)
        }
        guard let data = try? JSONSerialization.data(withJSONObject: rows, options: [.prettyPrinted, .sortedKeys]),
              let s = String(data: data, encoding: .utf8) else {
            return L.t("转换失败", "Conversion failed")
        }
        return s
    }

    static func replace(_ text: String, _ find: String, _ repl: String) -> String {
        guard !find.isEmpty else { return L.t("查找内容不能为空", "Find text can't be empty") }
        return text.replacingOccurrences(of: find, with: repl)
    }

    static func regex(_ pattern: String, _ text: String) -> String {
        guard let re = try? NSRegularExpression(pattern: pattern) else {
            return L.t("正则写错了", "Invalid regular expression")
        }
        let ns = text as NSString
        let all = re.matches(in: text, range: NSRange(location: 0, length: ns.length))
        if all.isEmpty { return L.t("没有匹配", "No matches") }
        var lines = [L.t("共 \(all.count) 处匹配", "\(all.count) matches")]
        for (i, m) in all.prefix(20).enumerated() {
            lines.append("\(i + 1). \(ns.substring(with: m.range))  @\(m.range.location)")
        }
        if all.count > 20 { lines.append(L.t("…只列前 20 条", "…showing first 20")) }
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
        return L.t("字符 \(chars)\n不计空格 \(noSpace)\n行数 \(lines)\n词数 \(words)\n汉字 \(cjk)",
                   "Characters \(chars)\nNo spaces \(noSpace)\nLines \(lines)\nWords \(words)\nCJK \(cjk)")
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

    // MARK: - 罗马数字

    static func roman(_ s: String) -> String {
        guard let n = Int(s.trimmingCharacters(in: .whitespaces)), n >= 1, n <= 3999 else {
            return L.t("只能转 1 到 3999", "Only 1 to 3999 is supported")
        }
        let table: [(Int, String)] = [
            (1000, "M"), (900, "CM"), (500, "D"), (400, "CD"),
            (100, "C"), (90, "XC"), (50, "L"), (40, "XL"),
            (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")
        ]
        var rest = n
        var out = ""
        for (v, sym) in table {
            while rest >= v {
                out += sym
                rest -= v
            }
        }
        return "\(n) = \(out)"
    }

    // MARK: - 人民币大写

    private static let rmbDigits = ["零", "壹", "贰", "叁", "肆", "伍", "陆", "柒", "捌", "玖"]
    private static let rmbUnits = ["", "拾", "佰", "仟"]
    private static let rmbGroups = ["", "万", "亿", "万亿"]

    private static func rmbGroup(_ g: Int) -> String {
        var s = ""
        var zero = false
        let bases = [1000, 100, 10, 1]
        for (i, base) in bases.enumerated() {
            let d = (g / base) % 10
            if d == 0 {
                if !s.isEmpty { zero = true }
            } else {
                if zero { s += "零"; zero = false }
                s += rmbDigits[d] + rmbUnits[3 - i]
            }
        }
        return s
    }

    static func rmbWords(_ s: String) -> String {
        guard let v = num(s), v >= 0, v < 1e12 else {
            return L.t("金额要在 0 到 1 万亿之间", "Amount must be between 0 and 1 trillion")
        }
        let cents = Int((v * 100).rounded())
        let yuan = cents / 100
        let jiao = (cents / 10) % 10
        let fen = cents % 10

        var intPart = ""
        if yuan == 0 {
            intPart = "零元"
        } else {
            var groups: [Int] = []
            var n = yuan
            while n > 0 {
                groups.append(n % 10000)
                n /= 10000
            }
            var out = ""
            var needZero = false
            for i in stride(from: groups.count - 1, through: 0, by: -1) {
                let g = groups[i]
                if g == 0 {
                    if !out.isEmpty { needZero = true }
                    continue
                }
                if needZero || (!out.isEmpty && g < 1000) { out += "零" }
                out += rmbGroup(g) + rmbGroups[i]
                needZero = false
            }
            intPart = out + "元"
        }

        if jiao == 0 && fen == 0 { return intPart + "整" }
        var out = intPart
        if jiao > 0 {
            out += rmbDigits[jiao] + "角"
        } else if yuan > 0 {
            out += "零"
        }
        if fen > 0 { out += rmbDigits[fen] + "分" }
        return out
    }

    // MARK: - 颜色

    private static func rgb(_ s: String) -> (Int, Int, Int)? {
        var t = s.trimmingCharacters(in: .whitespaces).uppercased()
        if t.hasPrefix("#") { t.removeFirst() }
        if t.count == 3 {
            t = t.map { "\($0)\($0)" }.joined()
        }
        guard t.count == 6, let n = Int(t, radix: 16) else { return nil }
        return ((n >> 16) & 0xFF, (n >> 8) & 0xFF, n & 0xFF)
    }

    static func color(_ s: String) -> String {
        guard let (r, g, b) = rgb(s) else {
            return L.t("写成 #14367C 这样", "Write it like #14367C")
        }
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

    static func contrast(_ fg: String, _ bg: String) -> String {
        guard let (r1, g1, b1) = rgb(fg), let (r2, g2, b2) = rgb(bg) else {
            return L.t("颜色写成 #14181F 这样", "Write colors like #14181F")
        }
        func lum(_ r: Int, _ g: Int, _ b: Int) -> Double {
            func ch(_ v: Int) -> Double {
                let s = Double(v) / 255
                return s <= 0.03928 ? s / 12.92 : pow((s + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * ch(r) + 0.7152 * ch(g) + 0.0722 * ch(b)
        }
        let l1 = lum(r1, g1, b1), l2 = lum(r2, g2, b2)
        let ratio = (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
        let aa = ratio >= 4.5
        let aaa = ratio >= 7
        return L.t("对比度 \(String(format: "%.2f", ratio)) : 1\n正文 AA（≥4.5）\(aa ? "✓ 通过" : "✗ 不通过")\n正文 AAA（≥7）\(aaa ? "✓ 通过" : "✗ 不通过")\n大字 AA（≥3）\(ratio >= 3 ? "✓ 通过" : "✗ 不通过")",
                   "Ratio \(String(format: "%.2f", ratio)) : 1\nAA normal (≥4.5) \(aa ? "✓ pass" : "✗ fail")\nAAA normal (≥7) \(aaa ? "✓ pass" : "✗ fail")\nAA large (≥3) \(ratio >= 3 ? "✓ pass" : "✗ fail")")
    }

    // MARK: - 抽奖

    static func draw(_ list: String, _ countS: String) -> String {
        let items = list.components(separatedBy: CharacterSet(charactersIn: ",，、\n"))
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard !items.isEmpty else {
            return L.t("先填几个候选，用逗号隔开", "Enter some candidates, separated by commas")
        }
        let n = max(1, min(items.count, Int(countS.trimmingCharacters(in: .whitespaces)) ?? 1))
        let picked = items.shuffled().prefix(n)
        return L.t("抽中：\n", "Picked:\n") + picked.joined(separator: "\n")
    }

    // MARK: - 单位

    private static let unitTables: [String: [String: Double]] = [
        "长度": ["米": 1, "千米": 1000, "厘米": 0.01, "毫米": 0.001, "英寸": 0.0254, "英尺": 0.3048, "英里": 1609.344, "码": 0.9144],
        "重量": ["千克": 1, "克": 0.001, "吨": 1000, "磅": 0.45359237, "盎司": 0.028349523125],
        "数据": ["B": 1, "KB": 1024, "MB": 1048576, "GB": 1073741824, "TB": 1099511627776],
        "速度": ["米/秒": 1, "千米/时": 0.2777778, "英里/时": 0.44704]
    ]

    /// 中英别名 → 表内规范名
    private static let unitAliases: [String: String] = [
        "m": "米", "meter": "米", "metre": "米", "km": "千米", "kilometer": "千米", "公里": "千米",
        "cm": "厘米", "mm": "毫米", "in": "英寸", "inch": "英寸", "ft": "英尺", "foot": "英尺", "feet": "英尺",
        "mi": "英里", "mile": "英里", "yd": "码", "yard": "码",
        "kg": "千克", "kilogram": "千克", "g": "克", "gram": "克", "t": "吨", "ton": "吨",
        "lb": "磅", "lbs": "磅", "pound": "磅", "oz": "盎司", "ounce": "盎司",
        "b": "B", "byte": "B", "kb": "KB", "mb": "MB", "gb": "GB", "tb": "TB",
        "m/s": "米/秒", "km/h": "千米/时", "kph": "千米/时", "mph": "英里/时",
        "c": "摄氏度", "celsius": "摄氏度", "f": "华氏度", "fahrenheit": "华氏度",
        "k": "开尔文", "kelvin": "开尔文",
        "length": "长度", "重量": "重量", "weight": "重量", "mass": "重量",
        "data": "数据", "speed": "速度", "temperature": "温度", "temp": "温度", "长度": "长度",
        "数据": "数据", "速度": "速度", "温度": "温度"
    ]

    private static func canonical(_ s: String) -> String {
        let t = s.trimmingCharacters(in: .whitespaces)
        if unitTables[t] != nil { return t }
        for (_, table) in unitTables where table[t] != nil { return t }
        let lower = t.lowercased()
        return unitAliases[lower] ?? t
    }

    static func unit(_ cat: String, _ valueS: String, _ from: String, _ to: String) -> String {
        guard let v = need(valueS) else { return L.t("数值要填数字", "Value must be a number") }
        let c = canonical(cat)
        let f = canonical(from)
        let t = canonical(to)

        if c == "温度" {
            var celsius: Double
            switch f {
            case "摄氏度": celsius = v
            case "华氏度": celsius = (v - 32) * 5 / 9
            case "开尔文": celsius = v - 273.15
            default: return L.t("温度支持 摄氏度 / 华氏度 / 开尔文", "Temperature supports C / F / K")
            }
            var out: Double
            switch t {
            case "摄氏度": out = celsius
            case "华氏度": out = celsius * 9 / 5 + 32
            case "开尔文": out = celsius + 273.15
            default: return L.t("温度支持 摄氏度 / 华氏度 / 开尔文", "Temperature supports C / F / K")
            }
            return "\(valueS) \(f) = \(fmt(out)) \(t)"
        }

        guard let table = unitTables[c] else {
            return L.t("类别支持：长度 / 重量 / 数据 / 速度 / 温度", "Category: length / weight / data / speed / temperature")
        }
        guard let uf = table[f], let ut = table[t] else {
            return L.t("\(c) 的单位有：\(table.keys.sorted().joined(separator: " / "))",
                       "Units for \(c): \(table.keys.sorted().joined(separator: " / "))")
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