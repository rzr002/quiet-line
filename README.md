<p align="center">
  <img src="docs/assets/hero.svg" alt="Quiet Line：屏幕上，只留一条线" width="1200" />
</p>

<p align="center">
  <a href="https://github.com/rzr002/quiet-line/releases/latest">下载 Mac 版</a> ·
  <a href="README.en.md">English</a> ·
  <a href="docs/DEVELOPMENT.md">开发说明</a> ·
  <a href="https://github.com/rzr002/quiet-line/issues">反馈问题</a>
</p>

# Quiet Line

**屏幕上，只留一条线。**

勾选想看的标的，把几条透明曲线放到桌面不同位置。黄金＋白银、QQQ＋BTC，都可以自由组合。每条可以只留线条和小圆点，也可以让一句话或小说文字沿着真实走势滚动。需要收起某一条时，双击它所在的区域。

适合已经知道自己在看什么、只想偶尔扫一眼走势的 Mac 用户。

**macOS 14+ · Apple Silicon / Intel 通用版 · 下载版无需开发环境。设置界面为中文。**

## 选好、摆好，继续手头的事

<p align="center">
  <img src="docs/assets/interaction.gif" alt="交互示意：显示一条透明曲线，双击隐藏，再从设置恢复" width="960" />
</p>

*展示图是交互示意，使用示例走势；不是桌面截图或实时行情。*

| 你要做的事 | 操作 |
| --- | --- |
| 组合行情 | 在设置页勾选多个标的，取消勾选即可移除 |
| 调整某一条 | 点击左侧名称，调整该条的颜色、尺寸、文字与时间范围 |
| 摆放曲线 | 分别拖动每条曲线所在区域，位置会各自保存 |
| 临时隐藏 | 双击某条曲线，只隐藏这一条 |
| 再次显示 | 在设置中选择该标的，点「显示本条」 |
| 一起收起或恢复 | 点「全部隐藏 / 全部显示」，菜单栏也有同样操作 |
| 让文字组成走势 | 显示方式选「文字曲线」，输入文案或导入 TXT |
| 阅读速度 | 调整滚动速度，设为 0 可暂停文字移动 |
| 调整外观 | 设置颜色、不透明度、线宽和窗口宽高 |
| 打开设置或退出 | 点击 macOS 菜单栏的曲线图标 |

曲线保持置顶，设置窗口可以单独收起。浮窗不显示标的名称、数字或坐标。线条模式右端的小点在行情新鲜、连接正常时轻微呼吸，新成交到来时平滑移动。

每个标的有自己的浮窗、行情更新和外观设置，一条暂时不可用不会让其他曲线消失。组合会在重启后恢复。每条曲线独立归一化，高低不能用于比较不同标的的绝对涨跌幅。

## 把走势写成一段文字

在设置里切换到「文字曲线」，文字会保持正向，沿真实价格的高低排布，并从右往左循环滚动。浮窗只显示文字；行情更新会改变文字组成的形状。

- 输入一句话、座右铭，或使用内置文案和原创小说片段。
- 内置贺铸《青玉案·凌波不过横塘路》，点击「青玉案」即可使用全文。
- 导入本地 TXT 阅读长文本，支持 UTF-8、UTF-16（带 BOM）及 GB18030，单文件不超过 5 MB。
- 调整滚动速度（0–100 px/s）和字号（9–24 pt）。行情刷新和切换标的保留当前阅读位置；改换文字或字号会从头开始。
- 文字沿曲线匀速行进，陡处自动放慢横向移动，保留完整的价格走势。

文字与设置仅保存在本机。内置天气文案是示例，不提供实时天气。文字滚动与价格更新是两件事：文字在移动，不代表出现了新成交。

## 在 Mac 上启动

### 下载 DMG（推荐）

**[下载 Quiet Line 0.5.3 for Mac](https://github.com/rzr002/quiet-line/releases/download/v0.5.3/Quiet-Line-0.5.3-macOS-universal.dmg)** · [ZIP 备用下载](https://github.com/rzr002/quiet-line/releases/download/v0.5.3/Quiet-Line-0.5.3-macOS-universal.zip)

1. 打开 DMG，把 `Quiet Line.app` 拖到旁边的 **Applications（应用程序）**。
2. 从「应用程序」打开 Quiet Line；已有旧版时，先从菜单栏退出旧版。
3. 在左侧勾选想看的标的，分别拖动曲线定位，然后点「收起设置」。

安装包已经编译好，运行时不需要 Swift、Xcode 或 Python。支持 macOS 14+，Universal 包含 Apple Silicon 和 Intel 两种架构。

当前 demo 使用 ad-hoc 签名，**尚未经过 Apple Developer ID 签名与公证**。首次启动可能遇到系统安全提示；请核对 Releases 来源及校验文件，如决定信任此版本，请按 [Apple 官方指引](https://support.apple.com/en-us/102445) 处理该应用的提示。更多说明见 [INSTALL.txt](docs/INSTALL.txt)。

### 从源码运行

本地构建需要 Swift 6 工具链：

```bash
git clone https://github.com/rzr002/quiet-line.git
cd quiet-line
bash scripts/build.sh
open "dist/Quiet Line.app"
```

已有项目文件夹时，也可双击 `启动.command`。更新源码后，请重新运行构建脚本。

## 原油、黄金、白银、纳指、美股映射与加密货币

| 行情类型 | 内置示例 | 实际价格来源 |
| --- | --- | --- |
| 贵金属 | 黄金 XAUUSDT、白银 XAGUSDT | Binance USDⓈ-M 永续合约 |
| 原油 | WTI 原油 CLUSDT、布伦特原油 BZUSDT | Binance USDⓈ-M 永续合约 |
| 纳指 / 标普 ETF 映射 | QQQUSDT、SPYUSDT | Binance USDⓈ-M 永续合约 |
| 美股映射 | NVDAUSDT、AAPLUSDT、TSLAUSDT、MSFTUSDT、GOOGLUSDT、AMZNUSDT、METAUSDT | Binance USDⓈ-M 永续合约 |
| 加密货币 | BTC、ETH、SOL、BNB、XRP、DOGE、ADA、AVAX、UNI、KAITO 的 USDT 交易对 | Binance 现货 |

默认打开 QQQUSDT。还可以在设置页选择「永续 / 现货」，手动添加代码。

查看黄金和白银，在左侧同时勾选「黄金 · XAU」与「白银 · XAG」即可。也可选「永续」，输入 `XAU` 或 `XAG`。两者显示币安永续合约价格，可能与金银现货报价不同；普通线条和文字曲线均可使用。

原油可勾选「WTI 原油 · CL」和「布伦特原油 · BZ」，也可选择「永续」输入 `CL` / `CLUSDT` 或 `BZ` / `BZUSDT`。这里是币安 USDT 永续价格，可能与原油现货及有到期日的原油期货报价不同。

**这里的 QQQUSDT 是币安永续合约，其价格可能与 QQQ ETF 现货和纳斯达克指数不同。** 标的可用性以源站和当前网络返回为准。

## 更新方式

- 曲线范围可以选最近 1 小时、4 小时或 24 小时。
- 首次读取历史 K 线，之后以每 2 秒为目标间隔请求最新聚合成交。
- 新价格更新当前时间段的末端，进入下一个时间段后向前滚动。
- 隐藏或移除某条曲线后暂停它的定时请求；其他标的继续更新。数据过期时小点停止呼吸，请求失败时只隐藏对应曲线，并在设置页提示。

实际更新速度包含网络和接口处理时间；全天交易也可能暂时没有新的成交。曲线按可见价格范围归一化，高度不能用来比较不同标的的绝对涨跌幅。

## 常见问题

**Windows 能用吗？** 目前只实现了 macOS 版本。

**曲线隐藏后怎么找回来？** 点菜单栏曲线图标，打开设置，选中对应标的后点「显示本条」；也可以「全部显示」。关闭设置窗口会继续保留菜单栏入口。

**为什么没有行情？** 先查看设置页的错误提示。公开接口可能延迟、限流或因网络及地区不可用；合约连接说明见[网络配置](docs/DEVELOPMENT.md#网络配置)。

**需要登录或 API Key 吗？** 使用公开行情即可。应用只展示行情，不接入交易账户。

**我想看多条曲线？** 左侧可以勾选多个标的，分别放到桌面不同位置。点击名称调整对应曲线；自定义交易对也能加入组合。

## 开发与反馈

使用原生 SwiftUI 和 AppKit；应用没有第三方运行时依赖。[开发说明](docs/DEVELOPMENT.md)包含构建、测试和数据口径。

反馈问题时，请附上 macOS 版本、标的代码、现货或永续类型，以及设置页的错误信息。
