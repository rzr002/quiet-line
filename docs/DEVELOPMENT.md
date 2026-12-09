# 开发与数据说明

## 环境与构建

- macOS 14 或更新版本。
- Swift 6 工具链；原生 SwiftUI、AppKit 和 Foundation。
- 应用运行时没有第三方依赖。

```bash
bash scripts/build.sh
open "dist/Quiet Line.app"
```

默认生成当前机器架构的 `dist/Quiet Line.app` 与 `dist/Quiet-Line-macOS.zip`。`VERSION` 管理版本号，`Resources/AppIcon.icns` 随包复制。构建脚本进行本地临时签名，没有 Apple Developer ID 签名或公证。`dist` 和 Swift 构建缓存不进入 Git。

普通使用者可从 [Releases](https://github.com/rzr002/quiet-line/releases/latest) 下载预编译 DMG，无须开发环境。`启动.command` 只会在本地 `.app` 不存在时构建，更新源码后请重新运行 `bash scripts/build.sh`。

### 制作发布包

```bash
bash scripts/package-release.sh
```

脚本分别编译 `arm64-apple-macosx14.0` 和 `x86_64-apple-macosx14.0`，通过 `lipo` 合并，生成 Universal 应用、包含 Applications 入口的 DMG、ZIP、安装说明和 SHA-256 文件。输出位于 `dist/releases/<VERSION>/`，与当前运行的开发版分开。

发布前检查应用签名、两种架构、最低系统版本、只读挂载内容和从安装包取出的应用。Intel 为交叉编译，尚未实机验证。

## 测试

```bash
CLANG_MODULE_CACHE_PATH="$PWD/.build/module-cache" \
SWIFTPM_MODULECACHE_OVERRIDE="$PWD/.build/module-cache" \
swift test --disable-sandbox
```

单元测试不请求网络。覆盖范围包括：交易对输入、现货/永续路由、行情错误、成交时间、滚动时间桶、曲线归一化、数据过期、文字循环布局、长文本定位及 TXT 编码，以及多曲线组合增删、独立偏好、旧设置迁移、独立错误、隐藏恢复和取消请求后的晚到响应。

成交量测试覆盖 K 线量与价格时间对齐、重复快照不累加、已结束时间段修正、实时成交更新保留整段量且不倒退价格、线宽范围、异常量与关闭效果，以及线条/文字模式的独立轮询策略。

有网络时可手动验证内置 QQQUSDT、SPYUSDT、NVDAUSDT 的历史曲线和最新成交：

```bash
"dist/Quiet Line.app/Contents/MacOS/QuietLine" --check-feeds
```

这项检查只能证明检查时刻和当前网络下接口可用。

内置贵金属为 `XAUUSDT`（黄金）与 `XAGUSDT`（白银），使用同一永续客户端和成交时间口径。它们显示币安永续合约价格，可能与金银现货报价不同。2026-12-07 验证了两个标的的 1/4/24 小时历史、最新成交及设置页选择，离线测试覆盖默认代码到永续市场的路由。

## 网络配置

| 市场 | 公开行情入口 |
| --- | --- |
| 现货 | `https://data-api.binance.vision/api/v3/` |
| 永续 | `https://www.binance.com/fapi/v1/` |

永续客户端首先尝试本机 HTTP 代理 `127.0.0.1:7897`，连接异常时尝试直连。代码没有修改系统代理、代理节点或网络安全设置。这个默认端口来自最初 demo 的本机环境，其他设备可能需要调整。

设置其他端口并直接运行可执行文件：

```bash
QUIETLINE_PROXY_PORT=7890 "dist/Quiet Line.app/Contents/MacOS/QuietLine"
```

从 Finder 双击 `.app` 通常不会继承终端变量。若已有应用实例，先从菜单栏退出，再通过以上命令启动。

公开网页接口可能变化、限流或返回地区不可用错误。当前实现不会承诺跨网络可用，也不会把不可用的永续合约替换为另一种资产。

## 价格与时间口径

- `1 小时 / 4 小时` 使用 `1m` K 线，分别保留 60 / 240 个点。
- `24 小时` 使用 `5m` K 线，保留 288 个点。
- 最新聚合成交按交易所时间戳更新最后一个时间桶，旧成交不会将序列倒退。
- 每条曲线的目标请求周期为 2 秒；同一标的请求串行进行，多个标的独立运行，网络耗时会延长实际间隔。
- 线条模式只显示曲线、末端点和轻微光晕；文字模式只显示沿价格形状排布的正向字符。设置页显示来源与成交时间。
- 纵轴为当前可见价格的最小值到最大值，不能通过曲线高度比较绝对收益。
- 永续合约、股票现货与指数是不同的价格序列。

## 本地状态

标的、外观、位置及自定义文字保存在 `dev.quietline.demo` 偏好域。`desktopCurves` 保存桌面组合，`desktopSelected` 保存设置页焦点；`curve.<venue:symbol>.*` 保存各条的外观、时间范围、文字、位置和隐藏状态。首次升级继承旧版偏好和原标的位置。导入 TXT 后保存的是文本内容，不会在后台继续读取源文件，也不会上传文本。应用不读取交易账户。桌面显示的公开标的及手动打开预览的标的会发往对应行情源。

## 多曲线

`AppModel` 管理组合、设置焦点和 `CurveModel` 缓存。每个 `CurveModel` 仅对应一个固定标的，拥有自己的请求任务、轮询任务、失败重试状态和取消令牌；隐藏会取消未完成请求，移除还会停止轮询。晚到响应不得写回已取消状态。`MarketFeed` 协议用于在离线测试中独立控制每个行情源。

`DesktopOverlayController` 按标的 ID 管理多个 `OverlayController`。新增浮窗自动错开，拖动坐标按标的保存，双击只修改当前模型的隐藏状态。颜色、尺寸、时间范围、显示模式和文字都只影响设置页当前选中的那一条；全部隐藏/显示明确作用于整个组合。

## 文字曲线

`TextCurveFlow` 以字形宽度前缀和定位当前阅读位置，再对归一化价格曲线进行线性插值。每帧仅布局可见字形，不遍历整本小说；字形宽度在文字或字号变化时缓存。中文和组合 emoji 按 Swift Character 拆分，换行与连续空白合并为空格。

滚动速度为 0–100 px/s，字号为 9–24 pt。隐藏浮窗停止动画和定时行情请求；文字滚动本身不表示市场产生了新成交。设置预览与悬浮窗共用 `CurveView`，预览不响应拖动或双击隐藏。TXT 导入限制 5 MB，支持 UTF-8、带 BOM 的 UTF-16 和 GB18030。

文字以沿曲线的实际路程推进，每帧根据屏幕上的折线弧长定位字形，避免恒定横向速度导致文字在陡处突然加速上下移动。文字保持正向，按字形尺寸留出间距；价格曲线的高低与峰谷保留完整。核心布局保留横向定位用于兼容，浮窗与预览均启用 `alongCurve`。

## 成交量线宽

`Observation.volume` 保存对应 K 线数组索引 5 的成交量，缺失或非法值为 nil；最新 `aggTrades.q` 仅是单笔聚合成交量，不用作整根 K 线的量。价格和量使用同一时间桶，1/4 小时为 60 秒，24 小时为 300 秒。

线条模式开启功能后，每次轮询取最近 3 根 K 线再取最新成交。`PriceSeries.merging` 按时间桶替换累计量，并修正刚结束的 K 线；重叠快照不重复相加，当前桶保留时间更晚的成交价格。`applying` 的同桶最新价格更新保留已有累计量，新桶在获得快照前量为 nil。关闭后恢复原有的最新成交轮询，文字模式也不增加快照请求。

`VolumeLineWidth` 以可见窗口正成交量的中位数为参照，使用受限对数缩放；最大效果下宽度为基础线宽的 0.5–3.5 倍，实际效果由 0–1 的强弱插值。缺失量或全零量窗口使用基础线宽。绘制时在透明层内使用不透明圆头分段，再统一合成不透明度，避免接头反复叠加变深。价格坐标和文字排字不参与量的缩放。

每条独立保存 `volumeWidthEnabled`（默认 false）与 `volumeStrength`（默认 0.65）。开启、关闭及切换相关显示模式时刷新历史，防止沿用缺少成交量的旧桶。


## 目录

| 路径 | 内容 |
| --- | --- |
| `Sources/QuietLineCore` | 行情请求、解析、时间桶更新、曲线与活动状态 |
| `Sources/QuietLine` | 设置界面、菜单栏、透明窗口 |
| `Tests/QuietLineCoreTests` | 离线单元测试 |
| `Tests/QuietLineAppTests` | 组合状态、偏好迁移、独立行情生命周期测试 |
| `scripts/build.sh` | 本机应用和 ZIP 打包 |
| `scripts/make-showcase.py` | 生成 README 示意素材与应用图标，需 Pillow |
| `scripts/package-release.sh` | Universal 应用、DMG、ZIP 和校验文件 |
| `.agents/product-marketing.md` | 产品定位、文案边界与证据 |
| `docs/MARKETING.md` | 仓库描述与可复制介绍草稿 |

## 参考

- [Binance TradFi 永续合约](https://www.binance.com/en/academy/articles/tradfi-assets-you-can-trade-on-binance-futures)
- [Binance 合约行情接口](https://developers.binance.com/docs/derivatives/usds-margined-futures/market-data/rest-api/Compressed-Aggregate-Trades-List)
- [Binance 现货 K 线与成交数据](https://developers.binance.com/docs/binance-spot-api-docs/rest-api/market-data-endpoints)
- [Apple 透明窗口](https://developer.apple.com/documentation/appkit/nswindow/isopaque)
