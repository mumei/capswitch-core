# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core 是官方 Capswitch macOS 应用使用的开源输入、模式、HUD 和 Caps Lock LED 引擎。

包含以下功能：

- Caps Lock 输入监控以及连按、长按识别
- 功能键、音频、外观、防止睡眠、计时器和快捷指令模式驱动
- Caps Lock 物理 LED 闪烁模式
- HUD 显示和本地化基础
- CoreAudio 与 HID 集成

官方 Capswitch 发行版还包含专有许可、品牌界面、已签名的自动更新、Apple Developer ID 签名、公证和支持。这些组件在其他仓库中单独维护。

## 要求

- macOS 14 或更高版本
- Swift 6 工具链
- Xcode Command Line Tools

## 构建与测试

```sh
swift build
swift test
```

## 许可证

本仓库源代码采用 Apache License 2.0。该许可证不授予在分支或衍生发行版中使用 Capswitch 名称和标志的权利；请参阅 [TRADEMARKS.md](TRADEMARKS.md)。
