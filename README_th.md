# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core คือเอนจินโอเพนซอร์สสำหรับการรับอินพุต โหมด HUD และไฟ LED ของ Caps Lock ซึ่งใช้ในแอป Capswitch อย่างเป็นทางการบน macOS

ประกอบด้วย:

- การตรวจจับ Caps Lock รวมถึงการกดหลายครั้งและการกดค้าง
- ไดรเวอร์โหมดสำหรับปุ่มฟังก์ชัน เสียง รูปลักษณ์ การป้องกันการพักเครื่อง ตัวจับเวลา และคำสั่งลัด
- รูปแบบไฟ LED ของ Caps Lock
- พื้นฐานสำหรับ HUD และการแปลภาษา
- การเชื่อมต่อ CoreAudio และ HID

Capswitch รุ่นทางการจะเพิ่มระบบสิทธิ์ใช้งานแบบปิด UI ของแบรนด์ การอัปเดตอัตโนมัติที่ลงนาม การลงนามด้วย Apple Developer ID การรับรองจาก Apple และการสนับสนุน โดยจัดการส่วนเหล่านี้แยกต่างหาก

## ความต้องการ

- macOS 14 ขึ้นไป
- ชุดเครื่องมือ Swift 6
- Xcode Command Line Tools

## การบิลด์และทดสอบ

```sh
swift build
swift test
```

## ใบอนุญาต

ซอร์สโค้ดเผยแพร่ภายใต้ Apache License 2.0 ไม่อนุญาตให้ใช้ชื่อและโลโก้ Capswitch กับ fork หรือการเผยแพร่ที่ดัดแปลง โปรดดู [TRADEMARKS.md](TRADEMARKS.md)
