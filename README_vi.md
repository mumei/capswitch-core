# Capswitch Core

[English](README.md) · [日本語](README_ja.md) · [Deutsch](README_de.md) · [简体中文](README_zh-Hans.md) · [繁體中文](README_zh-Hant.md) · [Français](README_fr.md) · [한국어](README_ko.md) · [Español](README_es.md) · [Italiano](README_it.md) · [Tiếng Việt](README_vi.md) · [ไทย](README_th.md)

Capswitch Core là bộ máy nguồn mở xử lý đầu vào, chế độ, HUD và đèn LED Caps Lock được ứng dụng Capswitch chính thức trên macOS sử dụng.

Bao gồm:

- giám sát Caps Lock và nhận diện nhấn nhiều lần hoặc nhấn giữ;
- trình điều khiển cho phím chức năng, âm thanh, giao diện, ngăn máy ngủ, bộ hẹn giờ và phím tắt;
- mẫu nháy của đèn LED Caps Lock vật lý;
- nền tảng hiển thị HUD và bản địa hóa;
- tích hợp CoreAudio và HID.

Bản phân phối Capswitch chính thức bổ sung giấy phép độc quyền, giao diện thương hiệu, cập nhật tự động có chữ ký, chữ ký Apple Developer ID, công chứng và hỗ trợ. Các thành phần đó được quản lý riêng.

## Yêu cầu

- macOS 14 trở lên
- bộ công cụ Swift 6
- Xcode Command Line Tools

## Biên dịch và kiểm thử

```sh
swift build
swift test
```

## Giấy phép

Mã nguồn được cung cấp theo Apache License 2.0. Tên và biểu trưng Capswitch không được cấp quyền sử dụng cho các bản fork hoặc bản phân phối phái sinh; xem [TRADEMARKS.md](TRADEMARKS.md).
