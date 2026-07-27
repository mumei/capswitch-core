# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core è il motore open source per input, modalità, HUD e LED Blocco Maiusc utilizzato dall’app ufficiale Capswitch per macOS.

Include:

- monitoraggio di Blocco Maiusc e riconoscimento di pressioni multiple o prolungate;
- driver per tasti funzione, audio, aspetto, prevenzione dello stop, timer e scorciatoie;
- sequenze del LED fisico di Blocco Maiusc;
- basi per HUD e localizzazione;
- integrazioni CoreAudio e HID.

La distribuzione ufficiale aggiunge licenza proprietaria, interfaccia con marchio, aggiornamenti automatici firmati, firma Apple Developer ID, autenticazione notarile e supporto. Questi componenti sono gestiti separatamente.

## Requisiti

- macOS 14 o successivo
- toolchain Swift 6
- Xcode Command Line Tools

## Build e test

```sh
swift build
swift test
```

## Licenza

Il codice sorgente è distribuito con Apache License 2.0. Il nome e i loghi Capswitch non sono concessi per fork o distribuzioni derivate; consulta [TRADEMARKS.md](TRADEMARKS.md).
