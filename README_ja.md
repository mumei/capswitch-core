# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Coreは、公式Capswitch macOSアプリで使用するオープンソースの入力・モード・HUD・Caps Lock LEDエンジンです。

次の機能を含みます。

- Caps Lock入力監視、連打・長押し判定
- ファンクションキー、音声、外観、スリープ防止、タイマー、ショートカットのモードドライバー
- Caps Lock物理LEDの点滅パターン
- HUD表示と多言語化の基盤
- CoreAudioおよびHID連携

公式Capswitch配布版では、独自ライセンス、ブランドUI、署名付き自動アップデート、Apple Developer ID署名、公証、サポートを追加します。これらは別のリポジトリで管理します。

## 必要環境

- macOS 14以降
- Swift 6ツールチェーン
- Xcode Command Line Tools

## ビルドとテスト

```sh
swift build
swift test
```

## ライセンス

このリポジトリのソースコードはApache License 2.0で提供します。Capswitchの名称とロゴは、フォークや派生配布物での使用を許諾していません。詳しくは[TRADEMARKS.md](TRADEMARKS.md)を参照してください。
