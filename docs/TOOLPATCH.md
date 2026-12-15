# 给某个工具打逻辑补丁

> 适用：Android 2.2 Beta（versionCode 36）起。
> 一句话：补丁包里带一个 `patch.dex`，里面写一个实现 `ToolPatch` 的类，装上去就能给指定工具加按钮、加功能、修 Bug，不重装 App。
> 现成例子：`toolpatch/qrimage/` —— 把图片本身编进二维码，扫码还原成图。

---

## 1. 补丁的三层能力

| 层级 | 补丁里放什么 | 能改什么 | 生效方式 |
|---|---|---|---|
| 文案层 | `payload/strings.json` | 任意界面文字 | `T.of()` 直接命中；资源文案在页面 `onResume` 回填 |
| 数据层 | 任意 `payload/*.json` | 参数、列表、开关 | 由读取它的代码决定 |
| **逻辑层** | `payload/patch.dex` + `payload/patches.json` | **给工具加功能、修 Bug** | 工具页 `onResume` 时挂载 |

三层可以放在同一个 `.wpt` 里，清单 `type` 写 `"overlay,dex"`。

---

## 2. 接口只有两个

### `ToolPatch`（你要实现的）

```java
public interface ToolPatch {
    String id();              // 补丁标识，如 "qr-logo"
    String[] tools();         // 接管哪些工具 id，如 {"19"}
    String version();         // 补丁版本，显示在管理页
    String describe();        // 一句话说明
    void attach(PatchHost host);  // 往工具页注入界面
}
```

### `PatchHost`（你能用的）

```java
Activity activity();                                   // 当前工具页
String toolId();                                       // 当前工具 id
LinearLayout container();                              // 内容容器，可自己 addView
int dp(int v);                                         // dp 转 px
TextView addButton(String text, OnClickListener l);    // 追加原生风格按钮
String inputText();                                    // 第一个输入框的内容
void showPreview(Bitmap bmp);                          // 复用原生预览区
void setResult(String text);                           // 复用原生结果区
void toast(String msg);
String saveImage(Bitmap bmp, String prefix);           // 存相册
void pickImage(PickCallback cb);                       // 选图，回调给你
```

**只允许用这些。** 不要反射去摸工具页的私有字段——那些字段随时会改名，而且一旦改名你的补丁就崩。

---

## 3. 完整例子：把图片编进二维码

源码在 `toolpatch/qrimage/src/com/wave/patch/qrimage/QrImagePatch.java`，它同时接管两个工具：

```java
public class QrImagePatch implements ToolPatch {

    public String[] tools() { return new String[]{"19", "20"}; }   // 19 生成，20 扫描

    public void attach(final PatchHost h) {
        this.host = h;
        if ("19".equals(h.toolId())) {
            // 生成端：选图 → 自适应压缩 → base64 → 编进二维码
            h.addButton("把图片编进二维码", v -> encodeFlow());
        } else if ("20".equals(h.toolId())) {
            // 识别端：扫到 WAVEIMG1: 前缀就还原成图片
            h.addButton("扫图片二维码（还原出图）", v -> decodeFlow());
        }
    }
}
```

**压缩是自适应的**：从 96×96 起往下试，依次 88 / 80 / 72 / 64 / 56 / 48 / 40 / 32，
每档再试 72 / 58 / 44 / 32 四个 WebP 质量，取第一个能让 base64 长度 ≤ 1500 的组合。
全都超了就取体积最小的那个，还超就明确告诉用户「这张图塞不进去」。

**为什么要卡 1500**：二维码 Version 40 / L 级纠错的理论上限是 2953 字节，
base64 还要膨胀 4/3，所以原图最多 1.5–2 KB。实测数据（同一张图，WebP 编码后）：

| 图片内容 | 尺寸 | 原始字节 | base64 字符 | 能否塞进二维码 |
|---|---|---|---|---|
| 照片（细节多） | 96×96 q70 | 3272 | 4364 | 不行 |
| 照片 | 80×80 q50 | 1672 | 2232 | 勉强 |
| 照片 | 64×64 q50 | 1008 | 1344 | 可以，好扫 |
| 照片 | 48×48 q50 | 492 | 656 | 很稳 |
| 插画 / 图标 | 96×96 q70 | 528 | 704 | 可以 |

结论：**照片型内容只能到 48–64 像素见方，插画和图标能到 96**。这是二维码的物理容量，
不是实现问题——想放更大的图，只有「上传图床 + 二维码里存 URL」这条路，那就必须联网了。

**内容格式**：`WAVEIMG1:<base64>`，前缀用来和普通文本二维码区分。
别的扫码器（微信、系统相机）扫到只会显示一串 base64 文本，不会自动出图——
这是所有离线方案的共同限制，除非内容是个真实 URL。

## 4. 编译与打包

```bash
# 0) 先构建一次 App，保证 build/classes 里有 ToolPatch / PatchHost
bash build.sh

# 1) 编译补丁：Java -> patch.dex -> 签名过的 .wpt
bash tools/build_toolpatch.sh toolpatch/qrlogo Wave-2.2-qrlogo.wpt
```

补丁目录约定：

```
toolpatch/qrlogo/
├── src/com/wave/patch/qrlogo/QrLogoPatch.java   必填
└── meta.json                                    可选，清单字段 + 文案覆盖
```

`meta.json`：

```json
{
  "id": "qr-logo",
  "name": "二维码中心图片",
  "version": "1.0",
  "type": "overlay,dex",
  "notes": "给「二维码生成」新增「以图片创建二维码」",
  "minAppVersionCode": 36,
  "strings": { "*@震动": "触感反馈" }
}
```

`minAppVersionCode` 务必填真实值：补丁 dex 引用 App 的接口，**App 改了接口老补丁就会崩**，这个字段是唯一的护栏。

---

## 5. 七个必须知道的坑

**① 类名不能和 App 里的重名。**
`DexClassLoader` 走双亲委派：先问 App 的 ClassLoader，App 里有同名类就直接用 App 的，你的补丁类根本没加载。所以补丁类一律放 `com.wave.patch.*` 这种独立包名下。

**② 补丁不能替换已有的类。**
它只能"新增类 + 通过接口挂载"，不能改 `ImageToolActivity` 里已经编译进去的方法。想改原逻辑，只能用自己的按钮走自己的流程。

**③ dex 不能放在可写目录里。**
targetSdk 34 起，ART 直接拒绝加载可写目录中的 dex，报
`Writable dex file '...' is not allowed`，而 App 私有目录恰好是可写的。
解法是 `InMemoryDexClassLoader`：把 dex 读成 ByteBuffer 再加载，不经过文件系统校验。
App 侧已经这么做了（API 26+ 走内存，24/25 走文件）。**踩过一次，别再改回去。**

**④ 某些 ROM 可能拦截动态加载 dex。**
MIUI / HyperOS 对 `DexClassLoader` 有风险提示。App 侧已经做了完整降级：加载失败时工具页完全不出现新按钮，补丁管理页会显示「代码补丁：不可用：<原因>」。真遇到拦截，截图那行字发我。

**⑤ 补丁与 App 版本强绑定。**
补丁 dex 里的方法引用要指向 App 中真实存在的接口。App 升版改了 `PatchHost`，老补丁就得重编。

**⑥ 只有 `attach()` 能改界面。**
工具页原生按钮（「生成」「生成并保存」）的行为你改不了，只能加自己的按钮。这是有意的设计——保证卸载补丁后一切回到原样。

**⑦ 要给别的工具打补丁，先确认它有没有暴露入口。**
- 想读输入框 → 目标工具页需要 `editText.setId(R.id.patch_input)`
- 想用结果区 / 预览区 → 需要 `setId(R.id.patch_result)` / `R.id.patch_preview`

目前已经接好的：工具 19（输入框、结果区、预览区齐全）、Doc/File/Media/Security 四个工具页（只有结果区）。

---

## 6. 怎么确认补丁真的挂上了

装好补丁后进「补丁包更新」页，状态卡会显示：

```
代码补丁：1 个
· qr-image v2.0 把图片压进二维码本身，扫出来直接还原成图
```

然后进工具 19，会多出一个蓝色按钮「把图片编进二维码」：选图 → 自动压缩 → 生成 → 存相册。
再进工具 20「二维码/条码扫描」，会多出「扫图片二维码（还原出图）」：选中刚生成的那张 →
直接把图还原出来预览。

出问题时优先看状态卡那行字，它会直接告诉你 dex 加载失败在哪一步。
