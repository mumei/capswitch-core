# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core is the open-source input, mode, HUD, and Caps Lock LED engine used by the official Capswitch app for macOS.

It contains:

- Caps Lock input monitoring and multi-tap/hold recognition
- Mode drivers for function keys, audio, appearance, sleep prevention, timers, and shortcuts
- Physical Caps Lock LED patterns
- HUD presentation and localization primitives
- CoreAudio and HID integrations

The official Capswitch distribution adds proprietary licensing, branded application UI, signed automatic updates, Apple Developer ID signing, notarization, and support. Those components are maintained separately.

## Requirements

- macOS 14 or later
- Swift 6 toolchain
- Xcode Command Line Tools

## Build and test

```sh
swift build
swift test
```

## License

The source code in this repository is licensed under the Apache License 2.0. The Capswitch name and logos are not licensed for use by forks or derivative distributions; see [TRADEMARKS.md](TRADEMARKS.md).
