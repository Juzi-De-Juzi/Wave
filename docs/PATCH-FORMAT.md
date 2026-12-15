# Wave 补丁包（.wpt）格式规范 v1

> 适用范围：Android 2.2 Beta 起，设置 → 补丁包更新。
> 定位：只做**数据层覆盖**（文案、参数、列表），不改 dex、不动签名、不需要重装。
> 底线：完全离线。App 不下载任何东西，不申请网络权限，补丁包由用户自己选择本地文件。

---

## 1. 文件结构

`.wpt` 本质是一个 zip（只是改了后缀，让用户在文件管理器里能一眼分辨）：

```
wave-patch.json      必需。清单，放在 zip 第一个位置
wave-patch.sig       必需。对 wave-patch.json 原始字节的 RSA 签名（Base64 文本）
payload/             可选但通常有。真正会被落盘的覆盖文件
  strings.json       文案覆盖表
  ...                其它数据文件（由清单声明）
```

约束（App 端会强制检查，不是建议）：

| 项目 | 限制 |
|---|---|
| zip 解压后总大小 | ≤ 8 MB |
| 条目数 | ≤ 300 |
| 单文件 | ≤ 4 MB |
| 路径 | 不能含 `..`、不能以 `/` 开头、不能含 `\` |
| 落盘范围 | 只有 `payload/` 下的文件会写入，其它条目被忽略并提示 |
| 重复条目 | 直接判为无效 |

---

## 2. wave-patch.json

```json
{
  "magic": "WAVEPATCH",
  "format": 1,
  "id": "wave-2.2.1-copyfix",
  "name": "2.2.1 文案修正",
  "version": "2.2.1",
  "type": "overlay",
  "notes": "修正设置页一处文案",
  "createdAt": "2026-12-15T23:18:51+0800",
  "minAppVersionCode": 35,
  "maxAppVersionCode": 2147483647,
  "stringsEntry": "payload/strings.json",
  "stringCount": 3,
  "files": [
    {
      "path": "payload/strings.json",
      "sha256": "35a5d44df7e0925e...",
      "size": 99
    }
  ]
}
```

| 字段 | 必需 | 说明 |
|---|---|---|
| `magic` | 是 | 固定 `WAVEPATCH`，防止选错文件 |
| `format` | 是 | 格式版本，当前只接受 `1` |
| `id` | 是 | 补丁唯一标识，建议 `应用-版本-内容` 形式 |
| `version` | 是 | 补丁自身版本，套用时显示在设置页 |
| `name` / `notes` | 否 | 展示用名称与更新说明 |
| `type` | 否 | 逗号分隔的能力标记，默认 `overlay`；不含 `overlay` 会被拒绝 |
| `minAppVersionCode` | 否 | 低于此 versionCode 的 App 拒绝安装 |
| `maxAppVersionCode` | 否 | 高于此 versionCode 的 App 拒绝安装（防新版本装旧补丁） |
| `stringsEntry` | 否 | 文案表路径，默认 `payload/strings.json` |
| `files` | 是 | **白名单**：只有列在这里的 `payload/` 文件会被写入，且逐个比对 sha256 |

`files` 是白名单 + 哈希双保险，所以补丁包里塞多余文件不会生效，也不会被落地。

---

## 3. 文案覆盖表 strings.json

扁平对象，键是 `语言标签 + 分隔符 + 原文`，值是替换后的文案。

```json
{
  "ZH|震动": "触感反馈",
  "EN|Vibration": "Haptics",
  "EN@Settings": "Preferences"
}
```

### 语言标签

取值为代码里 `T.pick()` 的返回值：

| 标签 | 对应语言 |
|---|---|
| `ZH` | 简体中文（含未匹配到语言时的默认） |
| `TW` | 繁体中文（台湾 / 香港 / 澳门都归到这里） |
| `EN` `JA` `KO` `FR` `RU` `ES` | 英文 / 日文 / 韩文 / 法文 / 俄文 / 西班牙文 |

### 三种键形态

| 写法 | 匹配对象 | 什么时候用 |
|---|---|---|
| `TAG\|原文` | 源码里传给 `T.of("…")` 的**简体中文原文** | 一次改掉所有语言的同一句话 |
| `TAG@界面文案` | 某语言**界面上实际显示的文字** | 只想改某一个语言 |
| `*@界面文案` | 任意语言下界面上显示这句文字 | **改资源文案（`@string/…`）就用这个**，写一条不用管语言 |

举例：
- `EN|震动` → 改英文界面里那句（源码原文是「震动」时）
- `TW@震動` → 只改港澳台的繁体显示
- `*@震动` → 不管什么语言，界面上出现「震动」就替换

### 两类文案来源，两条通道

App 的界面文字有两条路，补丁分别接管：

| 来源 | 例子 | 接管方式 |
|---|---|---|
| 代码层本地化，约 1172 处 | `T.of("震动")`，工具名、结果提示 | `T.of()` 内部直接查补丁，即时生效 |
| Android 资源，约 90 处 | 布局 XML 的 `android:text="@string/item_vibration"`、`setText(R.string.x)` | 页面 `onResume` 时遍历视图树，按**当前显示的文案**回填 |

也就是说：设置页那种卡片标题走的是**资源**，补丁必须用 `*@震动` 或 `ZH@震动` 才命中，
用 `ZH|震动` 是不生效的（源码原文里没有这一条 `T.of("震动")`）。踩过一次，记在这里。

### 覆盖不到的地方

- 对话框里的文字（`AlertDialog.setMessage(R.string.x)`）不在 Activity 视图树里，暂不处理
- 页面加载完之后才动态 `addView` 出来的文字（比如工具执行结果），当次不生效
- 图片、图标、布局结构——补丁改不了，只能发完整安装包

> `TAG|` 里的原文必须和源码里**逐字一致**，包括标点；写错了不报错，只是那条不生效。
> 建议先改一条，装上看效果，再批量做。

---

## 4. 签名

`wave-patch.sig` = `Base64( RSA-PKCS1v15-SHA256( wave-patch.json 的原始字节 ) )`

- App 内硬编码了发布方公钥（2048 位），只认这一把私钥签出来的补丁。
- **私钥不进仓库**，放在本地 `patch-keys/private.pem`，`.gitignore` 已排除 `patch-keys/`。
- 任何人改一个字节（清单或 payload），要么签名失效，要么哈希对不上，都会被拒绝。
- 与 APK 签名相互独立：换 keystore 不影响补丁密钥，但**丢私钥就无法再发补丁**（只能换公钥重发 App）。请把 `private.pem` 另存一份到自己的加密 U 盘或密码管理器。

---

## 5. 打包

```bash
# 快速做文案补丁
python3 tools/make_patch.py quick \
  --id wave-2.2.1-copyfix \
  --name "2.2.1 文案修正" \
  --version 2.2.1 \
  --min-code 35 \
  --notes "修正设置页一处文案" \
  --zh "震动=触感反馈" \
  --en "Vibration=Haptics" \
  --any "震动=触感反馈" \
  -o Wave-2.2.1-copyfix.wpt
```

参数说明：

- `--zh/--en/--ja/...` 生成 `TAG|原文` 键（源码原文）
- `--zh-at/--en-at/...` 生成 `TAG@界面文案` 键（某语言界面文案）
- `--any` 生成 `*@界面文案` 键（任意语言，改资源文案用它）
- `--hk` 与 `--tw` 都落到 `TW` 标签。
- `--min-code` 建议填当前发布的 versionCode（2.2 Beta 是 `35`）。

也可以写一份 spec.json 走完整格式（附带任意 payload 文件）：

```bash
python3 tools/make_patch.py build spec.json out.wpt
python3 tools/make_patch.py verify out.wpt     # 校验任一已有补丁包
```

打包脚本自带签名自检；另外还有一层 JVM 回归测试，用与 App 相同的公钥验签：

```bash
javac -encoding UTF-8 -d build/selftest tools/selftest/PatchSelfTest.java
java -cp build/selftest PatchSelfTest Wave-2.2.1-copyfix.wpt
```

---

## 6. 发布与安装流程

1. 本地改文案 / 参数 → 打包 `.wpt` → `verify` 通过。
2. 把 `.wpt` 传到 QQ 频道「下载与安装」或 GitHub Release，附一句「适用于 2.2 Beta（versionCode 35）」和文件大小。
3. 用户下载到手机 → 打开 Wave → 设置 → 补丁包更新 → 选择补丁包 → 看到校验结果（名称、版本、文件数、`RSA-2048 ✓`）→ 应用。
4. 应用成功后重启 App，部分文案才会全部刷新（本地化有内存缓存）。

移除：同一页面 →「移除补丁」，回到安装包内置内容。

---

## 7. App 端实现要点（给以后的自己）

- `PatchManager`：校验、原子安装（`.staging` → 全部通过才 `rename` 成 `active`）、状态持久化、字典加载。
- 安装目录：`filesDir/patches/active/`，状态：`filesDir/patches/state.json`，旧补丁保留一份在 `patches/backup/`。
- 读取入口：`PatchManager.overlay(tag, zh)`（`TAG|原文`）与 `overlayText(tag, text)`（`TAG@界面`），由 `T.of()` 前置调用。
- 应用 / 移除后必须调 `T.clearCache()`，否则旧文案还在内存里。
- 暂不支持：改 dex、改图片资源、改布局。这些走完整安装包。

---

## 8. 备选格式横向对比

已实现的 v1 只是其中一种。下面这些是同一问题的不同解法，按「能不能改代码」和「实现成本」排序。

| 方案 | 形态 | 能改的 | 需重装 | 实现成本 | 主要风险 |
|---|---|---|---|---|---|
| **A. .wpt 覆盖包**（已实现） | zip + JSON 清单 + RSA 签名 | 文案、参数、数据文件 | 否 | 低 | 改不了代码逻辑 |
| **B. 裸 zip 覆盖** | 直接解压到私有目录 | 同上 | 否 | 极低 | 无签名、无版本校验、无哈希，谁都能塞包 |
| **C. 单文件签名 JSON（.wjson）** | 一个签名过的 JSON | 文案、开关、参数 | 否 | 低 | 装不下二进制资源；适合纯配置 |
| **D. JSON 工具包（数据驱动工具）** | 同 A，payload 放 tools.json | 新增/修改"表达式类"小工具 | 否 | 中 | 需要内置表达式引擎白名单，能力受限于引擎 |
| **E. APK 差分包（bsdiff/bspatch）** | old.apk → new.apk 的二进制差分 | 任何东西（等于换包） | 是（走系统安装） | 中高 | 需要 native 库；用户仍要点确认；签名必须一致 |
| **F. DEX 热补丁（Tinker 式）** | 外部 dex + ClassLoader 分发 | 代码逻辑 | 否 | 高 | targetSdk 35 上受限、要先埋接口、崩溃面大，不建议自研 |
| **G. 资源包覆盖（res/）** | 试图替换 drawable/arsc | 图片、布局 | — | — | **不可行**：resources.arsc 无法局部替换，直接排除 |

### 建议路线

- **2.2 用 A**：已经跑通，够修 Bug、改文案、调参数。
- **下一个迭代加 D**：把 `payload/tools.json` 接上，补丁就能"加工具"而不改 dex——这才是你这个 App 最值钱的补丁能力，因为 264 个工具里很大一部分是纯文本/数值处理，完全可以用"输入字段 + 表达式"描述。
- **C 作为轻量补充**：只想改一句话时，连 zip 都不用打。
- **E 留给完整版本更新**：走 GitHub Release + 覆盖安装，比差分包省事，用户也不差那 1.4 MB。
- **F 不做**：收益和风险不成比例，且会破坏"不联网、干净"的定位。
- **B 不单独存在**：它其实就是 A 去掉校验的版本，没必要为了省一点代码放弃防伪。
