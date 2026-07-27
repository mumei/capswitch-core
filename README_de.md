# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core ist die Open-Source-Engine für Eingabe, Modi, HUD und die Caps-Lock-LED, die von der offiziellen Capswitch-App für macOS verwendet wird.

Enthalten sind:

- Überwachung der Caps-Lock-Eingabe sowie Erkennung von Mehrfachtippen und Halten
- Modus-Treiber für Funktionstasten, Audio, Erscheinungsbild, Ruhezustandsverhinderung, Timer und Kurzbefehle
- Muster für die physische Caps-Lock-LED
- Grundlagen für HUD-Darstellung und Lokalisierung
- CoreAudio- und HID-Integration

Die offizielle Capswitch-Version ergänzt proprietäre Lizenzierung, Marken-UI, signierte automatische Updates, Apple-Developer-ID-Signierung, Notarisierung und Support. Diese Komponenten werden separat verwaltet.

## Voraussetzungen

- macOS 14 oder neuer
- Swift-6-Toolchain
- Xcode Command Line Tools

## Erstellen und testen

```sh
swift build
swift test
```

## Lizenz

Der Quellcode steht unter der Apache License 2.0. Der Name Capswitch und die Logos dürfen nicht für Forks oder abgeleitete Distributionen verwendet werden; siehe [TRADEMARKS.md](TRADEMARKS.md).
