<p align="center">
  <img src="docs/assets/hero.svg" alt="Quiet Line: one market curve on your Mac desktop" width="1200" />
</p>

# Quiet Line

**One market curve on your desktop.**

Check several symbols to build your own combination, such as gold + silver or QQQ + BTC. Place each transparent curve anywhere on your desktop and double-click one to hide it. Each can show a line and endpoint or scrolling text along the real price shape. Symbol names and settings live in a separate window.

[Download for Mac](https://github.com/rzr002/quiet-line/releases/latest) · [简体中文](README.md) · [Development](docs/DEVELOPMENT.md) · [Report an issue](https://github.com/rzr002/quiet-line/issues)

**Early demo for macOS 14+. Universal download for Apple Silicon and Intel. The settings interface is currently in Chinese.**

## Keep one shape in view

<img src="docs/assets/interaction.gif" alt="Illustrated interaction: place a curve, double-click to hide, restore from settings" width="960" />

*Interaction illustration using an example curve. This is not a desktop capture or a live quote.*

| Action | Interaction |
| --- | --- |
| Combine symbols | Check multiple symbols in settings; uncheck to remove one |
| Edit one curve | Click its name to adjust its own appearance and time range |
| Place the curve | Drag its transparent window |
| Hide it | Double-click the curve area |
| Bring it back | Select its name and click 显示本条 (Show this curve) |
| Hide or show everything | Use 全部隐藏 / 全部显示 in settings or the menu bar |
| Form the curve with text | Select 文字曲线 (Text curve), type text or import a TXT file |
| Adjust its appearance | Change color, opacity, stroke width and dimensions |
| See volume in the stroke | Enable 成交量线宽 (Volume width) in line mode and adjust 量感强弱 (Strength) |
| Open settings or quit | Use the curve icon in the macOS menu bar |

The borderless window stays above other windows while settings can be closed separately. Its small endpoint breathes while the data is fresh and the connection is healthy. New prices move the endpoint with a short transition.

Each symbol has its own window, saved position, appearance and feed updates. One unavailable feed does not stop the others. Your combination is restored after restarting. Curves are normalized independently; their heights do not compare absolute returns.

## Volume-weighted line width

Enable 成交量线宽 (Volume width) for a curve in line mode. Higher-volume periods draw thicker segments; quieter periods draw thinner ones. Adjust the base stroke width and effect strength separately. Zero strength or turning the option off restores a uniform stroke.

The 1h and 4h views use 1-minute candle volume; the 24h view uses 5-minute volume. Recent candles refresh cumulative volume for the current period and finalize closed periods. Width is relative to the same symbol's visible window, with capped extremes, so widths do not compare absolute volume across symbols. Settings are independent per curve and default to off. Text rendering stays the same.

## Read along the curve

Text mode shows upright characters following the actual market shape, scrolling from right to left in a loop. It draws text without the line or endpoint. Paste a sentence, use a sample, or import a local TXT file (up to 5 MB; UTF-8, BOM-marked UTF-16, or GB18030).

Set speed from 0 to 100 px/s and font size from 9 to 24 pt. Zero pauses scrolling. Market updates and symbol changes keep the reading position; changing the text or font size restarts it. Text and preferences stay on the local Mac. Weather copy is an example, not a live forecast. Scrolling alone does not indicate a new trade.

The 青玉案 button loads He Zhu's public-domain poem, ending in “梅子黄时雨”.

Characters travel at a constant speed along the curve, slowing their horizontal movement on steep segments while preserving the full price shape.

## Run on your Mac

### Install the DMG

**[Download Quiet Line 0.6.0 for Mac](https://github.com/rzr002/quiet-line/releases/download/v0.6.0/Quiet-Line-0.6.0-macOS-universal.dmg)** · [ZIP alternative](https://github.com/rzr002/quiet-line/releases/download/v0.6.0/Quiet-Line-0.6.0-macOS-universal.zip)

1. Open the DMG and drag `Quiet Line.app` onto **Applications**.
2. Open Quiet Line from Applications. Quit an existing copy before replacing it.
3. Check the symbols you want, drag each curve into place, then click 收起设置 (Close settings).

The download is precompiled and does not require Swift, Xcode or Python to run. Requires macOS 14+. The Universal binary contains both Apple Silicon and Intel slices.

This demo is ad-hoc signed and **has not been signed with a Developer ID or notarized by Apple**. A first-launch security prompt is possible. Check the release source and checksum file, then follow [Apple's guidance](https://support.apple.com/en-us/102445) if you choose to trust this version. See [INSTALL.txt](docs/INSTALL.txt) for details.

### Build from source

Building locally requires a Swift 6 toolchain:

```bash
git clone https://github.com/rzr002/quiet-line.git
cd quiet-line
bash scripts/build.sh
open "dist/Quiet Line.app"
```

You can also double-click `启动.command` in an existing source folder. Rebuild after updating the source.

## Markets

| Type | Built-in examples | Actual price source |
| --- | --- | --- |
| US ETF exposure | QQQUSDT, SPYUSDT | Binance USDⓈ-M perpetual contracts |
| Precious metals | Gold XAUUSDT, silver XAGUSDT | Binance USDⓈ-M perpetual contracts |
| Crude oil | WTI CLUSDT, Brent BZUSDT | Binance USDⓈ-M perpetual contracts |
| US equity exposure | NVDAUSDT, AAPLUSDT, TSLAUSDT, MSFTUSDT, GOOGLUSDT, AMZNUSDT, METAUSDT | Binance USDⓈ-M perpetual contracts |
| Crypto | BTC, ETH, SOL, BNB, XRP, DOGE, ADA, AVAX, UNI and KAITO USDT pairs | Binance spot |

QQQUSDT is selected by default. Choose 永续 (perpetual) or 现货 (spot) in settings to add another symbol.

Check 黄金 · XAU (gold) and 白银 · XAG (silver) in the sidebar to watch both together. Both work in line and text modes and show Binance perpetual-contract prices, which can differ from spot metal quotes.

For crude oil, check WTI 原油 · CL or 布伦特原油 · BZ. You can also choose 永续 (perpetual) and enter `CL` / `CLUSDT` or `BZ` / `BZUSDT`. These Binance USDT perpetual prices may differ from spot oil and dated futures.

**QQQUSDT is a perpetual contract. Its price can differ from QQQ ETF shares and the Nasdaq index.** Contract availability depends on the upstream market and the current network.

## How the curve updates

Choose a 1-hour, 4-hour or 24-hour window. Quiet Line loads historical candles and then targets a two-second interval for the latest aggregate trade. It updates the last point within the current bucket and advances the window when a new bucket begins.

Hiding or removing a curve pauses its scheduled requests while other symbols continue updating. A stale connection stops its breathing endpoint; a failed request hides only that curve and displays an error in settings. Network delay, upstream processing and quiet trading periods affect what changes on screen.

The y-range is normalized to the visible series. Curve height is not an absolute return comparison between symbols.

## Scope

This is a macOS-only demo with independently placed curves. It reads public market data without account credentials and does not execute trades. Preferences stay on the local Mac.

For connectivity, tests and build details, see [Development](docs/DEVELOPMENT.md). Report issues with your macOS version, symbol, spot/perpetual selection and the error shown in settings.
