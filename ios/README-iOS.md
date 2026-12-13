# 滚木 iOS 版 · 2.1 For iOS Beta

这是滚木的第一个 iOS 测试版工程。它不是一个"转换"出来的 App——iOS 和安卓的运行时就不同，源代码是**用 SwiftUI 重新写的**，界面重新做成了 iOS 的形态，并在 iOS 26 及以上使用系统的液态玻璃材质。

## 第一批包含什么

30 个纯计算 / 文本类工具，全部离线，不联网、无账号：

| 分类 | 工具 |
| --- | --- |
| 换算与算术 | 科学计算器、单位换算、进制转换、百分比、房贷车贷、小费与 AA、折扣叠加 |
| 文本处理 | JSON 格式化、正则试验台、大小写转换、字数统计、行处理、摩斯电码 |
| 编码与安全 | 哈希（MD5/SHA1/SHA256）、Base64、URL 编解码、HTML 实体、UUID、随机密码 |
| 图片与色彩 | 颜色代码转换、二维码生成 |
| 时间 | 时间戳转换、日期计算、倒数日、年龄计算、番茄钟 |
| 健康与生活 | BMI、待办清单、日记本 |
| 随手玩 | 随机抽奖 |

**没有搬过来的**：缓存清理、已装应用清单、传感器总览、分贝计、屏幕尺子、水平仪、指南针、计步、电池曲线、GPS 坐标、文件保险箱等依赖安卓系统接口的工具——iOS 沙盒不提供这些能力，硬做只会变成一个假按钮。

## 界面

- 三列卡片墙 + 顶部搜索框，跟安卓 2.1 一致
- iOS 26+：卡片、搜索框走系统液态玻璃（`glassEffect`），底部 TabBar 自动是悬浮玻璃条
- iOS 16–25：自动退回"毛玻璃 + 高光描边"的同款观感，不会白屏也不会缺角
- 深色模式跟随系统

## 怎么打出 IPA

工程里带了 `.github/workflows/ios.yml`，不需要你有 Mac：

1. 在 GitHub 新建一个仓库（建议就叫 `Gun-Mu-iOS`），把这个文件夹里的内容全部推上去；
2. 打开仓库的 **Actions** 页，左侧选 `Build iOS IPA`，点 **Run workflow**；
3. 等 3–6 分钟，构建完成后在该次运行的页面底部下载 **Artifacts → Gunmu-2.1-iOS-Beta**；
4. 解压得到 `Gunmu-2.1-iOS-Beta.ipa`。

> 这是**未签名**的 IPA。iOS 不允许安装未签名应用，所以还需要用自己的 Apple ID 签一次。

## 怎么装到 iPhone

用电脑（Windows 也行）装 [Sideloadly](https://sideloadly.io)：

1. 手机连电脑，Sideloadly 里选择刚才的 ipa；
2. Apple ID 填你自己的，点 Start，按提示输入密码；
3. 手机上到 **设置 → 通用 → VPN 与设备管理**，信任你的开发者证书；
4. 打开 App。

注意事项：

- 免费 Apple ID 签的证书 **7 天过期**，到期重签一次即可，数据不会丢；
- 免费账号最多同时签 3 个 App；
- 想长期用可以买开发者账号（99 美元/年，一年有效），或用 TrollStore（只对特定系统版本有效）。

## 如果云端构建报错

第一次云端构建有可能卡在液态玻璃那一行（`glassEffect`，苹果在 Xcode 26 才提供这个 API，不同 Xcode 版本的写法偶有差别）。处理办法：打开 `Gunmu/Theme.swift`，找到 `if #available(iOS 26.0, *)` 下面那行 `.glassEffect(...)`，把它删掉，让下面的 `else` 分支（毛玻璃）接管，然后重新跑一次 Action。其余代码不依赖它。

## 本地开发

需要 macOS + Xcode 15 以上（想吃到液态玻璃要 Xcode 26）：

```bash
brew install xcodegen
xcodegen generate
open Gunmu.xcodeproj
```

## 目录

```
Gunmu/
  GunmuApp.swift        App 入口、TabView
  Theme.swift           配色、背景、glass 修饰器（含 iOS 26 分支）
  Model/
    Tool.swift          工具模型与 30 个工具的注册表
    Engines.swift       所有计算逻辑（表达式求值、单位表、日期、编码…）
  Views/
    HomeView.swift      卡片墙 + 搜索
    ToolDetailView.swift 表单工具、二维码
    ListViews.swift     待办、日记（UserDefaults 持久化）
    ViewsExtra.swift    番茄钟、设置页
  Assets.xcassets       图标与强调色
project.yml             XcodeGen 工程描述
.github/workflows/ios.yml  云端构建出 IPA
```

## 已知限制

- 这一版没有做多语言，界面是中文；安卓版的 8 语言表没有搬过来。
- 日记没有独立密码（安卓版有），iOS 版先用系统锁屏兜底。
- 深色模式、液态玻璃依赖系统版本，iOS 16 以下不支持（deployment target 16）。
- 30 个工具是第一批，剩下 200 多个纯计算工具会按批次继续搬。