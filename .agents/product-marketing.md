# Product Marketing Context

**Document version:** v6
**Last updated:** 2026-12-09
**Status:** Drafted from the implementation and the owner's requirements. Marketing performance has not been measured.

## Product overview

**One-liner:** Transparent macOS market curves, combined freely and drawn as lines or scrolling text.
**Chinese headline:** 屏幕上，只留一条线。
**Product:** Quiet Line, an early native macOS demo built with SwiftUI and AppKit.
**Category:** Minimal desktop market widget.
**Business model:** Personal project; no pricing or paid offer has been established.

Check several symbols in a separate settings window, place each transparent curve on the desktop, and double-click one to hide it. Restore it individually or show/hide the whole combination. Each has its own appearance, position, time range and text. Names and prices stay in settings. Each floating view draws a line and endpoint, or upright text following the real price shape.

## Audience and job

The initial audience is Mac users who already know which market they follow and want to glance at its shape while keeping another application in front. They want a downloadable Mac app that can be installed without developer tools.

- Keep a chosen combination of curves visible in small parts of the desktop.
- Hide it with a double-click and restore it deliberately from settings.
- Recognize price movement without reading a symbol or price on the floating view.

The application currently has a Chinese settings interface. A Universal DMG is available for macOS 14+; a Windows version, English interface and Apple-notarized build are not implemented.

## Problems and alternatives

Large chart windows take desktop space. A menu-bar ticker emphasizes numbers, and an editor extension ties viewing to an editor. These are different viewing formats, not proof that competitors lack any particular feature.

The distinctive behavior to show is the actual transparent curve: one selected series, a small endpoint, no floating labels, adjustable appearance, and double-click hiding. Do not claim uniqueness or superior productivity without evidence.

## Differentiation and mechanism

| Benefit | Implemented mechanism | Owning source |
| --- | --- | --- |
| A small shape stays in view | Transparent borderless floating NSPanel | Sources/QuietLine/Overlay.swift |
| The symbol stays in settings | Custom drawing renders a path, endpoint and halo, or the chosen text | Sources/QuietLine/Overlay.swift |
| Hiding takes one gesture | Double-click callback sets visible=false | Sources/QuietLine/main.swift |
| Real prices move each endpoint | Independent history and trade requests per symbol, targeted every two seconds | Sources/QuietLineCore/FeedClient.swift; Sources/QuietLine/CurveModel.swift |
| Watch a chosen combination | Checkbox selection, independent windows and per-symbol saved settings | Sources/QuietLine/AppModel.swift; Sources/QuietLine/Overlay.swift |
| A quiet desktop appearance | Adjustable color, opacity, thickness and dimensions | Sources/QuietLine/SettingsView.swift |
| See volume without a separate panel | Optional stroke width from real candle volume, with per-curve strength controls | Sources/QuietLineCore/VolumeLineWidth.swift; Sources/QuietLine/Overlay.swift |
| Read a sentence or novel along the shape | Local TXT import, looping text, adjustable speed and font size | Sources/QuietLineCore/TextCurve.swift; Sources/QuietLine/SettingsView.swift; Sources/QuietLine/Overlay.swift |

## Customer language

Owner's design requirements, not external testimonials:

- “透明窗口挂在某一个地方只显示一条纯粹的曲线”
- “双击就是隐藏，要再次开启就去那页面里点出”
- “可以把小说和股票曲线结合，或者一个固定的句子进行循环”
- “同时显示黄金和白银两条曲线或者和别的标的，我自己随意组合”
- “根据成交量当时的线条就越粗”

Use: 一条线、透明、曲线、双击隐藏、设置页恢复、macOS demo。
Avoid: invisible, undetectable, guaranteed real time, full stock-market coverage, guaranteed privacy, trading terminal, proven productivity gains.

## Voice

Plain, restrained, concrete. Lead with what appears on screen. Keep the existing Chinese phrase “只留一条线”. Explain setup requirements before the first action. Support text should name the failing data source and the next useful check.

## Objections and boundaries

| Reader question | Supported answer |
| --- | --- |
| How do I open it? | Download the Universal DMG, drag the app to Applications and open it. Source builds remain available for developers. |
| Is it for Windows? | This demo is macOS-only. |
| Does it track QQQ? | It reads Binance QQQUSDT perpetual prices, which can differ from QQQ ETF shares and the Nasdaq index. |
| Can I watch gold and silver? | Choose XAUUSDT or XAGUSDT. Both are Binance perpetual contracts and may differ from spot metal quotes. |
| Is every update a price move? | The target request interval is two seconds. Network delay and time between trades still apply. |
| Can I compare curve heights? | The y-range is normalized to each visible window; height is not an absolute return comparison. |
| Can I trade from it? | Only public market-data requests are implemented. |

## Proof and claim ledger

- Features are traceable to the source paths above.
- Automated tests cover parsing, symbol routing, stale-data activity, and rolling price-series updates. A passing test count is build evidence, not a usage or market-performance claim.
- Live requests for QQQUSDT, SPYUSDT and NVDAUSDT succeeded during development on 2026-11-11. Availability is not guaranteed for another network or date.
- On 2026-12-07, XAUUSDT and XAGUSDT history (1h/4h/24h), latest trades and settings selection passed checks using the app's actual client.
- On 2026-12-07, XAUUSDT, XAGUSDT and QQQUSDT loaded and refreshed concurrently; independent panel placement, removal and restoration passed checks. 26 offline tests passed.
- There are no verified adoption, conversion, latency, CPU, memory or productivity metrics.
- Showcase artwork is an illustration of the interaction, not a desktop capture or a live quote.
- Text scrolling is independent of market trades. Weather copy is a sample, not a forecast. Do not promise that a viewer cannot recognize the curve.
- Volume width compares candle volume within the same symbol's visible window. It does not compare absolute volume between assets, alter price coordinates or change text rendering. The incomplete candle's volume is cumulative.
- On 2026-12-09, 33 offline tests passed; BTC spot and WTI perpetual refreshed real candle volumes. Offscreen checks confirmed thicker high-volume segments with identical price coordinates and text rendering.

## Goals

**Primary action:** Download the Mac DMG and install the app.
**Secondary action:** File a reproducible issue with system version and data-source context.
**Current distribution:** Public GitHub repository and downloadable Release, explicitly requested by the owner. The build is ad-hoc signed and not Apple-notarized.

## Learnings

No campaign experiments have been run. Keep prospective headline ideas in docs/MARKETING.md; do not describe them as validated winners.

## Changelog

- v6 (2026-12-09) — Added optional volume-weighted strokes and per-curve effect strength, documented candle granularity and relative scaling.
- v5 (2026-12-07) — Added freely combined curves, per-symbol appearance and lifecycle controls; verified concurrent market updates and migration.
- v4 (2026-12-07) — Added gold and silver support and verified the app's live market-data paths; clarified perpetual versus spot metal quotes.
- v3 (2026-11-11) — Added owner-requested text curves, local TXT reading and speed controls; separated scrolling from evidence of fresh market data.
- v2 (2026-11-11) — Owner authorized public distribution; changed the primary action to a Universal DMG download and documented signing limits.
- v1 (2026-11-11) — Initial context from implemented desktop behavior and owner requirements; scoped launch claims and source-only setup.
