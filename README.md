# Wave 工具箱 · iOS 版

Wave 是一个**纯本地**的手机工具箱：不联网、不登录、不上传，所有计算都在设备上完成。
这个分支（`ios`）是它的 iOS 版本，SwiftUI 原生重写；安卓版在 `main` 分支。

| 项目 | 值 |
| --- | --- |
| 当前版本 | **2.2 Beta 3**（构建号 40） |
| 工具数量 | 247 个，全部离线 |
| 系统要求 | iOS 16.0 及以上 |
| 界面 | 中文 / English，深色 / 浅色 / 跟随系统 |
| 分发方式 | 未签名 IPA（GitHub Actions 云端编译），自行签名安装 |
| Bundle ID | `com.jzh.wave`（标识已由旧 `com.jzh.gunmu` 更换，需先卸载旧版再安装，旧数据清空） |

> 2.1 起，App 名称由「滚木 Gunmu」统一改为「Wave 工具箱」，图标换成深蓝底上的一条白色波浪。

## 一、怎么装到 iPhone

iOS 不允许安装未签名应用，所以要走一次自签。**不需要 Mac，也不需要开发者账号。**

1. 到 [Releases](../../releases) 下载 `Wave-2.1.ipa`；
2. 电脑装 [Sideloadly](https://sideloadly.io)（Windows 可用），手机连数据线；
3. Sideloadly 里选中 ipa，Apple ID 填自己的，点 Start，按提示输密码；
4. 手机上 **设置 → 通用 → VPN 与设备管理**，信任刚生成的证书；
5. 回桌面打开 Wave。

必须知道的几点：

- 免费 Apple ID 的证书 **7 天过期**，到期重签一次即可，App 内数据不会丢；
- 免费账号同时最多签 3 个 App；
- 想长期用可以买开发者账号（99 美元/年），或 TrollStore（仅特定系统版本有效）。

## 二、2.1 正式版带来了什么

- **五页启动介绍**：第一次打开走一遍品牌介绍，液态玻璃卡片 + 缓慢漂移的背景光斑，可左右滑、可跳过，最后一页「开始使用」进工具箱。设置里保留「重看启动介绍」。
- **切换语言不再跳出设置**：以前切语言会把整个界面重建回首页，现在只重建页面内容，切换后仍停在设置页，文案立刻生效。
- **全新外观**：Wave 波浪标志、深蓝底白浪图标，设置页顶部同步换品牌字样。
- **247 个工具**，中英双语、深浅色全量适配。

## 三、工具清单（247 个）

全部离线、全部中英双语。设置页能看到实时数量。

### 1. iOS 日常与消费（22）

屏幕使用时间换算、电池续航估算、充电时间估算、iCloud 空间估算、存储容量换算、流量套餐计量、套餐比价、分期真实年化、订阅账本、满减叠加、含税价反推、离线汇率换算、跨时区会议、倒时差作息、剂量单位换算、单价比价、咖啡粉水比、烘焙百分比、洗标符号解读、尺码换算、装修面积用量、油漆用量。

### 2. 图片处理（20）

从相册选图，结果可一键存回相册。

图片压缩（按目标 KB）、尺寸批量改、九宫格切图、长图拼接、批量水印、图片裁剪、旋转翻转、格式转换、图片信息、EXIF 清除、取色器、配色方案、渐变生成、对比度检查、色盲模拟、像素风放大、图片转字符画、马赛克打码、圆角头像、压缩前后对比。

### 3. PDF 与文档（12）

基于系统 PDFKit 与 Vision，不走在线接口。

图片转 PDF、PDF 合并、PDF 拆分、PDF 页面整理、PDF 压缩、PDF 转图片、PDF 加水印、扫描件 OCR（中英识别）、扫描件去灰底、长文分页预览、Markdown 转 HTML、阅读时长估算。

### 4. 文件与格式（12）

文件哈希（SHA256/MD5/SHA1）、重命名规则预览、压缩包目录、ZIP 打包、编码侦探、文本编码转换（含 GB18030）、CSV 查看器、JSON ↔ YAML、JSON → XML、TOML 查看、plist 查看、包信息查看（IPA/APK 内部结构）。

### 5. iOS 开发（25）

机型规格表、pt/px 换算、Auto Layout 速算、Hex → SwiftUI、UIColor 分量、SF Symbols 速查、字号阶梯、AppIcon 尺寸、启动图尺寸、Bundle ID 检查、版本号管理、App Store 字数、截图规格、Privacy Manifest、权限描述模板、权限文案体检、Deep Link 解析、Universal Link 检查、版本 build 对比、UDID 格式化、Xcode 缓存估算、代码行数统计、SwiftLint 轻检、Swift 正则写法、崩溃日志速读。

### 6. 通用开发（24）

正则测试、正则速查、时间格式转换、Cron 生成器、Git 命令小抄、提交信息规范、分支名规范、gitignore 生成、许可证对比、HTTP 状态码、HTTP 头速查、MIME 反查、端口对照、CIDR 拆子网、MAC 地址格式、UUID 批量、Base64 体积、URL 参数编辑、JSON Schema 校验、SQL 占位符转换、DDL 转 Swift 模型、JSON 转 Codable、Mock 数据生成、二维码内容解析。

### 7. 设计排版（12）

配色对比矩阵、阴影生成、圆角生成、间距系统、栅格计算、图标视觉对齐、比例适配建议、字体搭配、dp/sp/pt 换算、安全区数值、动效时长、描边宽度。

### 8. 数据与算法（9）

排序过程演示、复杂度速查、位运算、IEEE 754 拆解、CRC32 校验、压缩率估算、随机分布、置信区间、A/B 显著性。

### 9. 趣味（4）

打字测速、反应力评估、2048 分数推算、摩斯电码进阶。

### 10. 计算、文本、编码、时间、健康与生活（141）

科学计算器、单位与进制换算、百分比、房贷车贷、小费 AA、折扣叠加、一元二次方程、最大公约数、质因数、排列组合、阶乘、涨跌幅、复利；大数、分数、三角、矩阵、统计、正态分布、相关与回归、信息熵；JSON 格式化与互转、正则试验台、大小写、字数、行处理、查找替换、文本去重、全半角、文本差异、表格互转、占位文本、排版清理、命名规范、假数据、脱敏；哈希、Base64/32/58、URL 编解码与解析、HTML 实体、UUID、随机密码、JWT、对称加密、TOTP；IPv4 网段、Cron、SQL 美化、HTTP 报文、UA、MIME、端口；时间戳、日期计算、倒数日、年龄、时长、星期、工作日、世界时钟、时区、工时、周数、时间账本、睡眠周期、生日；BMI、体脂、基础代谢、卡路里、三大营养素、饮水、心率、配速、菜谱换算、咖啡因、酒精、尺寸对照；待办、日记、番茄钟、随机抽奖、骰子、抛硬币、分组、轮值、名字生成、每日一签、今天吃什么、摸鱼日历、颜色代码、二维码生成等。

## 四、界面与适配

- 启动介绍五页，玻璃卡片 + 光斑漂移，滑动与按钮都带弹簧动画；
- 卡片墙 + 顶部搜索，深浅色跟随系统，也可在设置里锁定；
- iOS 26 及以上用系统液态玻璃（`glassEffect`），iOS 16–25 自动退回毛玻璃 + 高光描边；
- 中英切换只重建页面内容，不再把用户踢回首页；
- 震动反馈默认开启（`UIImpactFeedbackGenerator`），可关闭。

## 五、自己构建

### 云端（推荐，不需要 Mac）

仓库自带 `.github/workflows/ios.yml`：

1. **Actions** → `Build iOS IPA` → **Run workflow**；
2. 等 3–6 分钟；
3. 该次运行页面底部下载 **Artifacts → Wave-2.1**。

流程用 XcodeGen 生成工程、`xcodebuild` 编译 arm64，产物为未签名包。

### 本地

需要 macOS + Xcode 15 以上（想用液态玻璃要 Xcode 26）：

```bash
brew install xcodegen
xcodegen generate
open Gunmu.xcodeproj
```

## 六、目录结构

```
ios/
  project.yml                    XcodeGen 工程描述（版本、权限、显示名 Wave）
  Gunmu/
    GunmuApp.swift               入口、TabView、启动页门控、语言与主题注入
    Theme.swift                  配色、背景、glass 修饰器、Haptics
    Model/
      Tool.swift                 工具模型 + 基础工具注册表（52）
      Engines.swift              基础计算逻辑
      Engines2.swift             第二批计算逻辑（54）
      Engines3.swift             日常 / 消费 / 设计类逻辑
      Engines4.swift             开发 / 数据 / 趣味类逻辑
      ImageKit.swift             20 个图片工具（CoreImage + CoreGraphics）
      DocKit.swift               PDF、OCR、哈希、ZIP、编码、包解析
      L10n.swift                 双语与外观枚举
      Tools2.swift               第二批注册表（54）
      Tools3.swift               第三批 A（54）
      Tools3B.swift              第三批 B（38）
      Tools3C.swift              第三批 C（49）
    Views/
      OnboardingView.swift       五页启动介绍 + WaveMark 波浪标志
      HomeView.swift             卡片墙 + 搜索
      ToolDetailView.swift       表单类工具 / 分发到媒体界面
      MediaToolView.swift        图片、文件类通用界面
      ListViews.swift            待办、日记
      ViewsExtra.swift           番茄钟、设置页
    Assets.xcassets              Wave 图标与强调色
.github/workflows/ios.yml        云端打包
```

## 七、已知限制（如实说明）

- **音视频编解码类没做**：音频裁剪、变速变调、转码、视频抽帧、转 GIF、压缩、静音、波形、音量标准化共 9 个，需要 AVFoundation 导出管线，留到后续版本。
- **沙盒做不到的永久不做**：缓存清理、已装应用清单、传感器总览、分贝计、屏幕尺子、水平仪、指南针、计步、电池曲线、全盘文件遍历、文件保险箱。
- **文件类只能处理手动选中的文件**，不能扫描整个存储。
- **切语言时页面会回到顶部**：为了让所有文案立刻刷新，内容会重建一次，这是已知取舍。
- **日记没有独立密码**（安卓版有），暂用系统锁屏兜底。

## 八、更新记录

见 [CHANGELOG.md](CHANGELOG.md)。

## 关于

作者：桔子の桔子（[@Juzi-De-Juzi](https://github.com/Juzi-De-Juzi)）
安卓版：`main` 分支
本仓库的 iOS 产物均为未签名包，仅供自签自用。