# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core es el motor de código abierto para entradas, modos, HUD y el LED de Bloq Mayús que utiliza la aplicación oficial Capswitch para macOS.

Incluye:

- supervisión de Bloq Mayús y reconocimiento de pulsaciones múltiples o prolongadas;
- controladores para teclas de función, audio, apariencia, prevención del reposo, temporizadores y atajos;
- patrones del LED físico de Bloq Mayús;
- bases para el HUD y la localización;
- integraciones con CoreAudio y HID.

La distribución oficial añade licencia propietaria, interfaz de marca, actualizaciones automáticas firmadas, firma Apple Developer ID, notarización y soporte. Esos componentes se mantienen por separado.

## Requisitos

- macOS 14 o posterior
- herramientas de Swift 6
- Xcode Command Line Tools

## Compilación y pruebas

```sh
swift build
swift test
```

## Licencia

El código fuente se distribuye bajo Apache License 2.0. El nombre y los logotipos de Capswitch no se conceden para forks o distribuciones derivadas; consulta [TRADEMARKS.md](TRADEMARKS.md).
