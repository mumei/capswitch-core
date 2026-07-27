# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core est le moteur open source de gestion des entrées, des modes, du HUD et du voyant Caps Lock utilisé par l’application officielle Capswitch pour macOS.

Il comprend :

- la surveillance de Caps Lock et la détection des pressions multiples ou prolongées ;
- des pilotes de modes pour les touches de fonction, l’audio, l’apparence, la prévention de veille, les minuteurs et les raccourcis ;
- les séquences du voyant physique Caps Lock ;
- les bases de l’affichage HUD et de la localisation ;
- les intégrations CoreAudio et HID.

La distribution officielle ajoute une licence propriétaire, une interface de marque, des mises à jour automatiques signées, la signature Apple Developer ID, la notarisation et l’assistance. Ces composants sont maintenus séparément.

## Prérequis

- macOS 14 ou version ultérieure
- chaîne d’outils Swift 6
- Xcode Command Line Tools

## Compilation et tests

```sh
swift build
swift test
```

## Licence

Le code source est distribué sous Apache License 2.0. Le nom et les logos Capswitch ne sont pas autorisés pour les forks ou distributions dérivées ; consultez [TRADEMARKS.md](TRADEMARKS.md).
