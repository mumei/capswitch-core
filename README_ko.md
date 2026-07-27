# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core는 공식 Capswitch macOS 앱에서 사용하는 오픈 소스 입력, 모드, HUD 및 Caps Lock LED 엔진입니다.

다음 기능을 포함합니다.

- Caps Lock 입력 감시와 연속 탭·길게 누르기 인식
- 기능 키, 오디오, 화면 모양, 잠자기 방지, 타이머 및 단축어 모드 드라이버
- 물리 Caps Lock LED 패턴
- HUD 표시 및 현지화 기반
- CoreAudio 및 HID 통합

공식 Capswitch 배포판에는 독점 라이선스, 브랜드 UI, 서명된 자동 업데이트, Apple Developer ID 서명, 공증 및 지원이 추가됩니다. 해당 구성 요소는 별도로 관리됩니다.

## 요구 사항

- macOS 14 이상
- Swift 6 도구 체인
- Xcode Command Line Tools

## 빌드 및 테스트

```sh
swift build
swift test
```

## 라이선스

이 저장소의 소스 코드는 Apache License 2.0으로 제공됩니다. Capswitch 이름과 로고는 포크 또는 파생 배포판에 사용할 수 없습니다. [TRADEMARKS.md](TRADEMARKS.md)를 참조하십시오.
