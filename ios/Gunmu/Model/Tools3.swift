import SwiftUI

/// 第三批工具注册表（Beta 3）。分三个部分写，避免单个文件过长。
enum Tools3 {
    static var all: [Tool] { first + second + third }

    // MARK: - 一、iOS 用户日常（22）
    static var first: [Tool] {
        [
            Tool("screentime", "屏幕使用时间换算", "Screen Time", .health, "hourglass.badge.plus",
                 fields: [ToolField("小时", "Hours", def: "3"), ToolField("分钟", "Minutes", def: "42")],
                 run: { v in E3.screenTime(v[0], v[1]) }),

            Tool("battery", "电池续航估算", "Battery Runtime", .calc, "battery.75",
                 fields: [ToolField("电池容量 mAh", "Capacity mAh", def: "4400"),
                          ToolField("平均功耗 W", "Average watts", def: "2.5")],
                 run: { v in E3.batteryRuntime(v[0], v[1]) }),

            Tool("charge", "充电时间估算", "Charge Time", .calc, "bolt.batteryblock",
                 fields: [ToolField("电池容量 mAh", "Capacity mAh", def: "4400"),
                          ToolField("充电功率 W", "Charger watts", def: "20"),
                          ToolField("当前电量 %", "Current %", def: "20")],
                 run: { v in E3.chargeTime(v[0], v[1], v[2]) }),

            Tool("icloud", "iCloud 空间估算", "iCloud Planner", .calc, "icloud",
                 fields: [ToolField("照片张数", "Photos", def: "4000"),
                          ToolField("视频个数", "Videos", def: "80"),
                          ToolField("备份 MB", "Backup MB", def: "3000"),
                          ToolField("文档 MB", "Docs MB", def: "500")],
                 run: { v in E3.icloud(v[0], v[1], v[2], v[3]) }),

            Tool("storage", "存储容量换算", "Storage Capacity", .calc, "internaldrive",
                 fields: [ToolField("标称容量 GB", "Claimed GB", def: "256")],
                 run: { v in E3.storage(v[0]) }),

            Tool("dataplan", "流量套餐计量", "Data Plan", .calc, "antenna.radiowaves.left.and.right",
                 fields: [ToolField("套餐 GB", "Plan GB", def: "30"),
                          ToolField("剩余天数", "Days left", def: "12"),
                          ToolField("已用 GB", "Used GB", def: "8.5")],
                 run: { v in E3.dataPlan(v[0], v[1], v[2]) }),

            Tool("tariff", "套餐比价", "Tariff Compare", .calc, "chart.bar.xaxis",
                 fields: [ToolField("方案一月租", "Plan A monthly", def: "39"),
                          ToolField("方案一流量 GB", "Plan A data", def: "30"),
                          ToolField("方案二月租", "Plan B monthly", def: "59"),
                          ToolField("方案二流量 GB", "Plan B data", def: "60")],
                 run: { v in E3.tariff(v[0], v[1], v[2], v[3]) }),

            Tool("installment", "分期真实年化", "Installment APR", .calc, "creditcard",
                 fields: [ToolField("商品价格", "Price", def: "6999"),
                          ToolField("期数", "Months", def: "12"),
                          ToolField("手续费率 %", "Fee %", def: "6")],
                 run: { v in E3.installment(v[0], v[1], v[2]) }),

            Tool("subs", "订阅账本", "Subscriptions", .health, "repeat",
                 fields: [ToolField("每行：名称:月费", "One per line: name:price", def: "iCloud:21\n音乐:11\n视频:25", multiline: true)],
                 run: { v in E3.subs(v[0]) }),

            Tool("stackprice", "满减叠加", "Discount Stack", .calc, "tag",
                 fields: [ToolField("原价", "Price", def: "299"),
                          ToolField("折扣 %", "Discount %", def: "20"),
                          ToolField("满减门槛", "Threshold", def: "200"),
                          ToolField("减多少", "Minus", def: "30")],
                 run: { v in E3.stackPrice(v[0], v[1], v[2], v[3]) }),

            Tool("taxtip", "含税价反推", "Tax & Tip", .calc, "percent",
                 fields: [ToolField("含税总额", "Total", def: "113"),
                          ToolField("税率 %", "Tax %", def: "13"),
                          ToolField("小费 %", "Tip %", def: "15")],
                 run: { v in E3.taxTip(v[0], v[1], v[2]) }),

            Tool("fx", "离线汇率换算", "FX Converter", .calc, "dollarsign.arrow.circlepath",
                 fields: [ToolField("金额", "Amount", def: "100"),
                          ToolField("汇率（1 外币 = ? 本币）", "Rate", def: "7.18")],
                 run: { v in E3.fx(v[0], v[1]) }),

            Tool("meeting", "跨时区会议", "Meeting Across Zones", .time, "person.2.wave.2",
                 fields: [ToolField("北京时间 HH", "Beijing hour", def: "15"),
                          ToolField("对方时区偏移，逗号分隔", "Offsets", def: "0,-5,1")],
                 run: { v in E3.meeting(v[0], v[1]) }),

            Tool("jetlag", "倒时差作息", "Jet Lag Plan", .time, "airplane",
                 fields: [ToolField("出发时区偏移", "From offset", def: "8"),
                          ToolField("到达时区偏移", "To offset", def: "1"),
                          ToolField("提前几天", "Days ahead", def: "3")],
                 run: { v in E3.jetlag(v[0], v[1], v[2]) }),

            Tool("dose", "剂量单位换算", "Dose Converter", .health, "pills",
                 fields: [ToolField("药量 mg", "Drug mg", def: "500"),
                          ToolField("溶液 ml", "Volume ml", def: "5"),
                          ToolField("体重 kg", "Weight kg", def: "16"),
                          ToolField("每 kg 剂量 mg", "mg per kg", def: "12.5")],
                 run: { v in E3.dose(v[0], v[1], v[2], v[3]) }),

            Tool("unitprice", "单价比价", "Unit Price", .calc, "scalemass",
                 fields: [ToolField("A 价", "A price", def: "12.9"),
                          ToolField("A 量", "A amount", def: "500"),
                          ToolField("B 价", "B price", def: "19.9"),
                          ToolField("B 量", "B amount", def: "1000")],
                 run: { v in E3.unitPrice(v[0], v[1], v[2], v[3]) }),

            Tool("coffee", "咖啡粉水比", "Coffee Ratio", .health, "cup.and.saucer",
                 fields: [ToolField("粉量 g", "Coffee g", def: "15"),
                          ToolField("比例 1:N", "Ratio 1:N", def: "16")],
                 run: { v in E3.coffee(v[0], v[1]) }),

            Tool("baking", "烘焙百分比", "Baking Ratio", .health, "birthday.cake",
                 fields: [ToolField("面粉 g", "Flour g", def: "500"),
                          ToolField("含水量 %", "Hydration %", def: "70"),
                          ToolField("酵母 %", "Yeast %", def: "1")],
                 run: { v in E3.baking(v[0], v[1], v[2]) }),

            Tool("carelabel", "洗标符号解读", "Care Labels", .health, "tshirt",
                 fields: [ToolField("符号或关键词，留空看全部", "Symbol or keyword", def: "")],
                 run: { v in E3.careLabel(v[0]) }),

            Tool("sizeconv", "尺码换算", "Size Converter", .health, "ruler",
                 fields: [ToolField("数值（鞋码填欧码，衣服自身高）", "Value", def: "42"),
                          ToolField("鞋 / 衣服", "Shoes / clothes", def: "鞋")],
                 run: { v in E3.sizeConv(v[0], v[1]) }),

            Tool("roomarea", "装修面积用量", "Room & Tiles", .calc, "square.dashed",
                 fields: [ToolField("房间长 m", "Length m", def: "4.2"),
                          ToolField("房间宽 m", "Width m", def: "3.6"),
                          ToolField("瓷砖长 cm", "Tile length cm", def: "60"),
                          ToolField("瓷砖宽 cm", "Tile width cm", def: "60")],
                 run: { v in E3.roomArea(v[0], v[1], v[2], v[3]) }),

            Tool("paintest", "油漆用量", "Paint Estimate", .calc, "paintbrush",
                 fields: [ToolField("墙面面积 m²", "Wall area m²", def: "60"),
                          ToolField("每升涂布 m²", "Coverage m²/L", def: "10"),
                          ToolField("涂几遍", "Coats", def: "2")],
                 run: { v in E3.paint(v[0], v[1], v[2]) }),

            // MARK: - 二、图片与相机（20）
            Tool("imgcompress", "图片压缩", "Image Compress", .image, "arrow.down.right.and.arrow.up.left",
                 kind: .image, fields: [ToolField("目标大小 KB", "Target KB", def: "300")],
                 mediaRun: { p, i, _ in ImageKit.compress(i, p) }),

            Tool("imgresize", "尺寸批量改", "Resize", .image, "arrow.up.left.and.arrow.down.right",
                 kind: .image, fields: [ToolField("长边像素", "Long edge px", def: "1280")],
                 mediaRun: { p, i, _ in ImageKit.resize(i, p) }),

            Tool("imgsplit", "九宫格切图", "Grid Slice", .image, "square.grid.3x3",
                 kind: .image, fields: [ToolField("几等分（2 或 3）", "Split (2 or 3)", def: "3")],
                 mediaRun: { p, i, _ in ImageKit.slice(i, p) }),

            Tool("imgstitch", "长图拼接", "Stitch", .image, "rectangle.portrait.on.rectangle.portrait",
                 kind: .image, fields: [ToolField("间隔像素", "Gap px", def: "0")],
                 mediaRun: { p, i, _ in ImageKit.stitch(i, p) }, maxPick: 9),

            Tool("imgwatermark", "批量水印", "Watermark", .image, "textformat",
                 kind: .image, fields: [ToolField("水印文字", "Text", def: "Gunmu"),
                          ToolField("不透明度 0–1", "Opacity", def: "0.5"),
                          ToolField("位置：左上/右上/左下/右下/居中", "Position", def: "右下")],
                 mediaRun: { p, i, _ in ImageKit.watermark(i, p) }, maxPick: 9),

            Tool("imgcrop", "图片裁剪", "Crop", .image, "crop",
                 kind: .image, fields: [ToolField("比例，如 1:1 / 4:5 / 16:9", "Ratio", def: "1:1")],
                 mediaRun: { p, i, _ in ImageKit.crop(i, p) }),

            Tool("imgrotate", "旋转翻转", "Rotate & Flip", .image, "rotate.right",
                 kind: .image, fields: [ToolField("角度 90 / 180 / 270", "Degrees", def: "90"),
                          ToolField("翻转：无/水平/垂直", "Flip", def: "无")],
                 mediaRun: { p, i, _ in ImageKit.rotate(i, p) }),

            Tool("imgformat", "格式转换", "Format Convert", .image, "arrow.2.squarepath",
                 kind: .image, fields: [ToolField("目标：png / jpeg", "Target", def: "png"),
                          ToolField("JPEG 质量 0.1–1", "JPEG quality", def: "0.9")],
                 mediaRun: { p, i, _ in ImageKit.format(i, p) }),

            Tool("imgexif", "图片信息", "EXIF Viewer", .image, "info.circle",
                 kind: .image, fields: [],
                 mediaRun: { _, i, _ in ImageKit.exif(i, []) }),

            Tool("imgstrip", "EXIF 清除", "Strip EXIF", .image, "eye.slash",
                 kind: .image, fields: [],
                 mediaRun: { _, i, _ in ImageKit.strip(i, []) }),

            Tool("imgpick", "取色器", "Color Picker", .image, "eyedropper",
                 kind: .image, fields: [ToolField("横向位置 %", "X %", def: "50"),
                          ToolField("纵向位置 %", "Y %", def: "50")],
                 mediaRun: { p, i, _ in ImageKit.pickColor(i, p) }),

            Tool("imgpalette", "配色方案", "Palette", .image, "paintpalette",
                 kind: .image, fields: [],
                 mediaRun: { _, i, _ in ImageKit.palette(i, []) }),

            Tool("imggradient", "渐变生成", "Gradient", .image, "circle.lefthalf.filled",
                 kind: .image, fields: [ToolField("起始色 #RRGGBB", "Start color", def: "#3A6FF7"),
                          ToolField("结束色 #RRGGBB", "End color", def: "#8E44FF"),
                          ToolField("方向：垂直/水平", "Direction", def: "垂直")],
                 mediaRun: { p, _, _ in ImageKit.gradient([], p) }),

            Tool("imgcontrast", "对比度检查", "Contrast Check", .calc, "circle.righthalf.filled",
                 fields: [ToolField("文字色", "Text color", def: "#FFFFFF"),
                          ToolField("背景色", "Background", def: "#111111")],
                 run: { v in ImageKit.contrastPair(v).text }),

            Tool("imgblind", "色盲模拟", "Color Blindness", .image, "eye",
                 kind: .image, fields: [ToolField("类型：红绿/蓝黄/全色盲", "Type", def: "红绿")],
                 mediaRun: { p, i, _ in ImageKit.colorBlind(i, p) }),

            Tool("imgpixel", "像素风放大", "Pixel Upscale", .image, "square.grid.2x2",
                 kind: .image, fields: [ToolField("放大倍率", "Factor", def: "4")],
                 mediaRun: { p, i, _ in ImageKit.upscaleNearest(i, p) }),

            Tool("imgascii", "图片转字符画", "ASCII Art", .image, "text.alignleft",
                 kind: .image, fields: [ToolField("宽度（字符数）", "Width", def: "64")],
                 mediaRun: { p, i, _ in ImageKit.ascii(i, p) }),

            Tool("imgmosaic", "马赛克打码", "Mosaic", .image, "checkerboard.rectangle",
                 kind: .image, fields: [ToolField("像素块大小", "Block size", def: "12")],
                 mediaRun: { p, i, _ in ImageKit.pixelStyle(i, p) }),

            Tool("imgavatar", "圆角头像", "Round Avatar", .image, "person.crop.circle",
                 kind: .image, fields: [],
                 mediaRun: { _, i, _ in ImageKit.roundAvatar(i, []) }),

            Tool("imgcompare", "压缩前后对比", "Compare Size", .image, "arrow.left.arrow.right",
                 kind: .image, fields: [ToolField("对比质量 0.1–1", "Quality", def: "0.6")],
                 mediaRun: { p, i, _ in ImageKit.compareSize(i, p) }),

            // MARK: - 三、PDF 与文档（12）
            Tool("img2pdf", "图片转 PDF", "Images to PDF", .codec, "doc.richtext",
                 kind: .file, fields: [],
                 mediaRun: { _, i, _ in DocKit.imagesToPDF(i, []) }, maxPick: 20),

            Tool("pdfmerge", "PDF 合并", "Merge PDF", .codec, "doc.on.doc",
                 kind: .file, fields: [],
                 mediaRun: { _, _, f in DocKit.mergePDF(f, []) }, maxPick: 9),

            Tool("pdfsplit", "PDF 拆分", "Split PDF", .codec, "scissors",
                 kind: .file, fields: [ToolField("页码范围，如 2-5", "Page range", def: "1-3")],
                 mediaRun: { p, _, f in DocKit.splitPDF(f, p) }),

            Tool("pdforganize", "PDF 页面整理", "Organize PDF", .codec, "rectangle.stack",
                 kind: .file, fields: [ToolField("旋转角度 0/90/180/270", "Rotate", def: "90"),
                          ToolField("删除页码，逗号分隔", "Delete pages", def: "")],
                 mediaRun: { p, _, f in DocKit.organizePDF(f, p) }),

            Tool("pdfcompress", "PDF 压缩", "Compress PDF", .codec, "arrow.down.doc",
                 kind: .file, fields: [ToolField("渲染倍率 0.6–2", "Scale", def: "1.2")],
                 mediaRun: { p, _, f in DocKit.compressPDF(f, p) }),

            Tool("pdf2img", "PDF 转图片", "PDF to Images", .codec, "photo.stack",
                 kind: .file, fields: [ToolField("倍率 1–3", "Scale", def: "2")],
                 mediaRun: { p, _, f in DocKit.pdfToImages(f, p) }),

            Tool("pdfwatermark", "PDF 加水印", "PDF Watermark", .codec, "drop.triangle",
                 kind: .file, fields: [ToolField("水印文字", "Text", def: "内部资料")],
                 mediaRun: { p, _, f in DocKit.watermarkPDF(f, p) }),

            Tool("ocr", "扫描件 OCR", "OCR", .codec, "text.viewfinder",
                 kind: .file, fields: [],
                 mediaRun: { _, i, f in DocKit.ocr(i, f, []) }, maxPick: 3),

            Tool("scanclean", "扫描件去灰底", "Scan Clean", .image, "doc.viewfinder",
                 kind: .image, fields: [],
                 mediaRun: { p, i, _ in DocKit.scanClean(i, p) }),

            Tool("pagination", "长文分页预览", "Pagination", .text, "doc.plaintext",
                 fields: [ToolField("每页字数", "Chars per page", def: "800"),
                          ToolField("正文", "Text", def: "粘贴一篇长文试试", multiline: true)],
                 run: { v in E4.pagination(v[1], v[0]) }),

            Tool("mdhtml", "Markdown 转 HTML", "Markdown to HTML", .text, "text.badge.checkmark",
                 fields: [ToolField("Markdown", "Markdown", def: "# 标题\n- 一\n- 二\n\n正文 **加粗**", multiline: true)],
                 run: { v in E4.markdownHTML(v[0]) }),

            Tool("readingtime", "阅读时长估算", "Reading Time", .text, "book",
                 fields: [ToolField("正文", "Text", def: "把一篇文章粘进来", multiline: true)],
                 run: { v in E4.readingTime(v[0]) })
        ]
    }
}