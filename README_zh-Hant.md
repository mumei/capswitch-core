# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core 是官方 Capswitch macOS 應用程式使用的開放原始碼輸入、模式、HUD 與 Caps Lock LED 引擎。

包含以下功能：

- Caps Lock 輸入監控，以及連按與長按辨識
- 功能鍵、音訊、外觀、防止睡眠、計時器與捷徑模式驅動程式
- Caps Lock 實體 LED 閃爍模式
- HUD 顯示與本地化基礎
- CoreAudio 與 HID 整合

官方 Capswitch 發佈版另包含專有授權、品牌介面、已簽署的自動更新、Apple Developer ID 簽署、公證與支援。這些元件在其他儲存庫中分開維護。

## 系統需求

- macOS 14 或更新版本
- Swift 6 工具鏈
- Xcode Command Line Tools

## 建置與測試

```sh
swift build
swift test
```

## 授權

本儲存庫原始碼採用 Apache License 2.0。該授權不允許在分支或衍生發佈版中使用 Capswitch 名稱與標誌；請參閱 [TRADEMARKS.md](TRADEMARKS.md)。
