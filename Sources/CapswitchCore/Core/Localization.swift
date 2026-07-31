import Foundation

enum AppLanguage: String, CaseIterable, Codable, Identifiable, Sendable {
  case english = "en"
  case japanese = "ja"
  case german = "de"
  case simplifiedChinese = "zh-Hans"
  case french = "fr"
  case korean = "ko"
  case spanish = "es"
  case italian = "it"
  case vietnamese = "vi"
  case thai = "th"
  case traditionalChinese = "zh-Hant"

  var id: String { rawValue }

  static func resolve(preferredLanguages: [String]) -> AppLanguage {
    for identifier in preferredLanguages {
      if let language = match(identifier: identifier) {
        return language
      }
    }
    return .english
  }

  private static func match(identifier: String) -> AppLanguage? {
    let normalized = identifier
      .replacingOccurrences(of: "_", with: "-")
      .lowercased()

    if normalized == "zh-hant"
      || normalized.hasPrefix("zh-hant-")
      || normalized == "zh-tw"
      || normalized.hasPrefix("zh-tw-")
      || normalized == "zh-hk"
      || normalized.hasPrefix("zh-hk-")
      || normalized == "zh-mo"
      || normalized.hasPrefix("zh-mo-")
    {
      return .traditionalChinese
    }
    if normalized == "zh" || normalized.hasPrefix("zh-") {
      return .simplifiedChinese
    }

    return allCases.first { language in
      let code = language.rawValue.lowercased()
      return normalized == code || normalized.hasPrefix("\(code)-")
    }
  }

  var nativeName: String {
    switch self {
    case .english: return "English"
    case .japanese: return "日本語"
    case .german: return "Deutsch"
    case .simplifiedChinese: return "简体中文"
    case .french: return "Français"
    case .korean: return "한국어"
    case .spanish: return "Español"
    case .italian: return "Italiano"
    case .vietnamese: return "Tiếng Việt"
    case .thai: return "ไทย"
    case .traditionalChinese: return "繁體中文"
    }
  }

  fileprivate var translationIndex: Int {
    Self.allCases.firstIndex(of: self) ?? 1
  }
}

enum L10n {
  static let defaultsKey = "appLanguage"

  static var language: AppLanguage {
    let rawValue = UserDefaults.standard.string(forKey: defaultsKey)
    return AppLanguage(rawValue: rawValue ?? "")
      ?? AppLanguage.resolve(preferredLanguages: Locale.preferredLanguages)
  }

  static func text(
    _ key: String,
    _ arguments: CVarArg...
  ) -> String {
    let values = translations[key]
    let format: String
    if language == .traditionalChinese,
      let simplified = values?[
        safe: AppLanguage.simplifiedChinese.translationIndex
      ]
    {
      format =
        simplified.applyingTransform(
          StringTransform("Hans-Hant"),
          reverse: false
        ) ?? simplified
    } else {
      format =
        values?[safe: language.translationIndex]
        ?? values?[safe: AppLanguage.english.translationIndex]
        ?? key
    }
    guard !arguments.isEmpty else { return format }
    return String(
      format: format,
      locale: Locale(identifier: language.rawValue),
      arguments: arguments
    )
  }

  // Order: English, Japanese, German, Simplified Chinese, French,
  // Korean, Spanish, Italian, Vietnamese, Thai.
  private static let translations: [String: [String]] = [
    "general": [
      "General", "一般", "Allgemein", "通用", "Général", "일반", "General", "Generali", "Chung", "ทั่วไป",
    ],
    "input": [
      "Input", "入力", "Eingabe", "输入", "Entrée", "입력", "Entrada", "Input", "Đầu vào", "การป้อนข้อมูล",
    ],
    "mode": ["Mode", "モード", "Modus", "模式", "Mode", "모드", "Modo", "Modalità", "Chế độ", "โหมด"],
    "display": [
      "Display", "表示", "Anzeige", "显示", "Affichage", "표시", "Visualización", "Visualizzazione",
      "Hiển thị", "การแสดงผล",
    ],
    "license": [
      "License", "ライセンス", "Lizenz", "许可证", "Licence", "라이선스", "Licencia", "Licenza", "Giấy phép",
      "สิทธิ์การใช้งาน",
    ],
    "diagnostics": [
      "Diagnostics", "診断", "Diagnose", "诊断", "Diagnostic", "진단", "Diagnóstico", "Diagnostica",
      "Chẩn đoán", "การวินิจฉัย",
    ],
    "search_settings": [
      "Search", "検索", "Suchen", "搜索", "Rechercher", "검색", "Buscar", "Cerca", "Tìm kiếm",
      "ค้นหา",
    ],
    "language": [
      "Language", "言語", "Sprache", "语言", "Langue", "언어", "Idioma", "Lingua", "Ngôn ngữ", "ภาษา",
    ],
    "display_language": [
      "Display language", "表示言語", "Anzeigesprache", "显示语言", "Langue d’affichage", "표시 언어",
      "Idioma de visualización", "Lingua di visualizzazione", "Ngôn ngữ hiển thị", "ภาษาที่แสดง",
    ],
    "language_hint": [
      "Changes are applied immediately throughout the app.", "変更はアプリ全体へすぐに反映されます。",
      "Änderungen werden sofort in der gesamten App übernommen.", "更改会立即应用到整个应用。",
      "Les modifications s’appliquent immédiatement dans toute l’app.", "변경 사항은 앱 전체에 즉시 적용됩니다.",
      "Los cambios se aplican al instante en toda la app.",
      "Le modifiche vengono applicate subito in tutta l’app.",
      "Thay đổi được áp dụng ngay trong toàn bộ ứng dụng.", "การเปลี่ยนแปลงจะมีผลทันทีทั่วทั้งแอป",
    ],
    "startup": [
      "Startup", "起動", "Start", "启动", "Démarrage", "시작", "Inicio", "Avvio", "Khởi động", "การเริ่มต้น",
    ],
    "general_subtitle": [
      "Choose the display language and how Capswitch starts.", "表示言語とアプリの起動方法を設定します。",
      "Anzeigesprache und App-Start festlegen.", "选择显示语言以及 Capswitch 的启动方式。",
      "Choisissez la langue et le mode de démarrage de Capswitch.",
      "표시 언어와 Capswitch 시작 방식을 설정합니다.", "Elige el idioma y cómo se inicia Capswitch.",
      "Scegli la lingua e come avviare Capswitch.",
      "Chọn ngôn ngữ hiển thị và cách khởi động Capswitch.", "เลือกภาษาที่แสดงและวิธีเริ่ม Capswitch",
    ],
    "launch_at_login": [
      "Launch Capswitch at login", "ログイン時にCapswitchを起動", "Capswitch bei Anmeldung starten",
      "登录时启动 Capswitch", "Lancer Capswitch à l’ouverture de session", "로그인할 때 Capswitch 시작",
      "Abrir Capswitch al iniciar sesión", "Avvia Capswitch al login",
      "Khởi động Capswitch khi đăng nhập", "เปิด Capswitch เมื่อเข้าสู่ระบบ",
    ],
    "launch_hint": [
      "Available when running the distributed .app.", "配布用.appから実行した場合に有効です。",
      "Verfügbar beim Start aus der verteilten .app.", "从已分发的 .app 运行时可用。",
      "Disponible avec la version .app distribuée.", "배포된 .app에서 실행할 때 사용할 수 있습니다.",
      "Disponible al ejecutar la .app distribuida.",
      "Disponibile con la versione .app distribuita.",
      "Có hiệu lực khi chạy từ tệp .app đã phân phối.", "ใช้ได้เมื่อเรียกใช้จาก .app ที่แจกจ่าย",
    ],
    "input_subtitle": [
      "Configure Caps Lock monitoring, native behavior, and multi-tap timing.",
      "Caps Lockの監視、標準動作、連打判定を設定します。",
      "Caps-Lock-Überwachung, Standardverhalten und Mehrfachtipp-Zeit festlegen.",
      "配置 Caps Lock 监控、原生行为和连按时间。",
      "Configurez la surveillance de Verr. Maj., son comportement natif et les appuis multiples.",
      "Caps Lock 감시, 기본 동작 및 연속 입력 시간을 설정합니다.",
      "Configura la supervisión de Bloq Mayús, su comportamiento nativo y las pulsaciones múltiples.",
      "Configura il monitoraggio di Blocco Maiusc, il comportamento nativo e i tocchi multipli.",
      "Cấu hình giám sát Caps Lock, hành vi gốc và thời gian nhấn liên tiếp.",
      "ตั้งค่าการตรวจจับ Caps Lock การทำงานดั้งเดิม และเวลาการกดหลายครั้ง",
    ],
    "monitoring": [
      "Monitoring", "監視", "Überwachung", "监控", "Surveillance", "감시", "Supervisión", "Monitoraggio",
      "Giám sát", "การตรวจจับ",
    ],
    "caps_monitoring": [
      "Caps Lock monitoring", "Caps Lock監視", "Caps-Lock-Überwachung", "Caps Lock 监控",
      "Surveillance de Verr. Maj.", "Caps Lock 감시", "Supervisión de Bloq Mayús",
      "Monitoraggio Blocco Maiusc", "Giám sát Caps Lock", "การตรวจจับ Caps Lock",
    ],
    "pause_monitoring": [
      "Pause Caps Lock monitoring", "Caps Lock監視を一時停止", "Caps-Lock-Überwachung pausieren",
      "暂停 Caps Lock 监控", "Suspendre la surveillance", "Caps Lock 감시 일시 정지", "Pausar la supervisión",
      "Sospendi monitoraggio", "Tạm dừng giám sát Caps Lock", "หยุดการตรวจจับ Caps Lock ชั่วคราว",
    ],
    "resume_monitoring": [
      "Resume monitoring", "監視を再開", "Überwachung fortsetzen", "恢复监控", "Reprendre la surveillance",
      "감시 재개", "Reanudar supervisión", "Riprendi monitoraggio", "Tiếp tục giám sát", "ตรวจจับต่อ",
    ],
    "pause_hint": [
      "While paused, Caps Lock is not captured and returns to standard macOS behavior.",
      "一時停止中はCaps Lockを捕捉せず、macOS標準の動作へ戻します。",
      "Im Pausenmodus wird Caps Lock nicht erfasst und verhält sich wie unter macOS üblich.",
      "暂停时不会捕获 Caps Lock，并恢复 macOS 原生行为。",
      "En pause, Verr. Maj. n’est pas interceptée et retrouve son comportement macOS normal.",
      "일시 정지 중에는 Caps Lock을 가로채지 않고 macOS 기본 동작으로 돌아갑니다.",
      "Durante la pausa no se captura Bloq Mayús y vuelve al comportamiento normal de macOS.",
      "Durante la pausa Blocco Maiusc non viene intercettato e torna al comportamento standard di macOS.",
      "Khi tạm dừng, Caps Lock không bị chặn và trở về hành vi chuẩn của macOS.",
      "ขณะหยุดชั่วคราว Caps Lock จะไม่ถูกดักจับและกลับไปทำงานตามปกติของ macOS",
    ],
    "accessibility": [
      "Accessibility", "アクセシビリティ", "Bedienungshilfen", "辅助功能", "Accessibilité", "손쉬운 사용",
      "Accesibilidad", "Accessibilità", "Trợ năng", "การช่วยการเข้าถึง",
    ],
    "accessibility_detail": [
      "Detects Caps Lock and switches the selected mode.", "Caps Lockを検出し、選択したモードを切り替えます。",
      "Erkennt Caps Lock und schaltet den gewählten Modus um.", "检测 Caps Lock 并切换所选模式。",
      "Détecte Verr. Maj. et change le mode sélectionné.", "Caps Lock을 감지하고 선택한 모드를 전환합니다.",
      "Detecta Bloq Mayús y cambia el modo seleccionado.",
      "Rileva Blocco Maiusc e cambia la modalità selezionata.",
      "Phát hiện Caps Lock và chuyển chế độ đã chọn.", "ตรวจจับ Caps Lock และสลับโหมดที่เลือก",
    ],
    "restart_required": [
      "Restart required", "再起動が必要", "Neustart erforderlich", "需要重新启动",
      "Redémarrage requis", "재시작 필요", "Es necesario reiniciar", "Riavvio necessario",
      "Cần khởi động lại", "ต้องเริ่มแอปใหม่",
    ],
    "restart_capswitch": [
      "Restart Capswitch", "Capswitchを再起動", "Capswitch neu starten", "重新启动 Capswitch",
      "Redémarrer Capswitch", "Capswitch 재시작", "Reiniciar Capswitch", "Riavvia Capswitch",
      "Khởi động lại Capswitch", "เริ่ม Capswitch ใหม่",
    ],
    "accessibility_removed_restart_detail": [
      "Accessibility permission was removed while Capswitch was running. Quit and reopen Capswitch before requesting permission again.",
      "Capswitchの起動中にアクセシビリティ権限が削除されました。再度要求するにはCapswitchを終了して起動し直してください。",
      "Die Bedienungshilfen-Berechtigung wurde entfernt, während Capswitch ausgeführt wurde. Beenden und öffnen Sie Capswitch erneut, bevor Sie die Berechtigung wieder anfordern.",
      "Capswitch 运行期间辅助功能权限已被移除。再次请求权限前，请退出并重新打开 Capswitch。",
      "L’autorisation d’accessibilité a été supprimée pendant l’exécution de Capswitch. Quittez et rouvrez Capswitch avant de la demander à nouveau.",
      "Capswitch 실행 중 손쉬운 사용 권한이 삭제되었습니다. 권한을 다시 요청하기 전에 Capswitch를 종료한 후 다시 여세요.",
      "El permiso de Accesibilidad se eliminó mientras Capswitch estaba abierto. Cierra y vuelve a abrir Capswitch antes de solicitarlo de nuevo.",
      "L’autorizzazione Accessibilità è stata rimossa mentre Capswitch era in esecuzione. Chiudi e riapri Capswitch prima di richiederla di nuovo.",
      "Quyền Trợ năng đã bị xóa khi Capswitch đang chạy. Hãy thoát và mở lại Capswitch trước khi yêu cầu lại quyền.",
      "สิทธิ์การช่วยการเข้าถึงถูกลบขณะ Capswitch กำลังทำงาน โปรดออกและเปิด Capswitch ใหม่ก่อนขอสิทธิ์อีกครั้ง",
    ],
    "not_allowed": [
      "Not allowed", "未許可", "Nicht erlaubt", "未允许", "Non autorisé", "허용 안 됨", "No permitido",
      "Non consentito", "Chưa cho phép", "ยังไม่อนุญาต",
    ],
    "request_permission": [
      "Request permission", "権限を要求", "Berechtigung anfordern", "请求权限", "Demander l’autorisation",
      "권한 요청", "Solicitar permiso", "Richiedi autorizzazione", "Yêu cầu quyền", "ขอสิทธิ์",
    ],
    "open_settings": [
      "Open Settings", "設定を開く", "Einstellungen öffnen", "打开设置", "Ouvrir Réglages", "설정 열기",
      "Abrir Ajustes", "Apri Impostazioni", "Mở Cài đặt", "เปิดการตั้งค่า",
    ],
    "check_again": [
      "Check again", "再確認", "Erneut prüfen", "重新检查", "Vérifier à nouveau", "다시 확인",
      "Comprobar de nuevo", "Controlla di nuovo", "Kiểm tra lại", "ตรวจสอบอีกครั้ง",
    ],
    "native_caps_lock": [
      "Native Caps Lock", "標準Caps Lock", "Standard-Caps-Lock", "原生 Caps Lock", "Verr. Maj. native",
      "기본 Caps Lock", "Bloq Mayús nativo", "Blocco Maiusc nativo", "Caps Lock gốc",
      "Caps Lock ดั้งเดิม",
    ],
    "native_toggle": [
      "Native Caps Lock toggle", "標準Caps Lockの切替", "Standard-Caps-Lock umschalten",
      "切换原生 Caps Lock", "Basculer la Verr. Maj. native", "기본 Caps Lock 전환",
      "Alternar Bloq Mayús nativo", "Attiva Blocco Maiusc nativo", "Chuyển đổi Caps Lock gốc",
      "สลับ Caps Lock ดั้งเดิม",
    ],
    "tap_interval": [
      "Multi-tap interval", "連打判定時間", "Mehrfachtipp-Intervall", "连按间隔",
      "Intervalle des appuis multiples", "연속 입력 간격", "Intervalo de pulsaciones",
      "Intervallo tocchi multipli", "Khoảng thời gian nhấn liên tiếp", "ช่วงเวลาการกดหลายครั้ง",
    ],
    "disabled": [
      "Disabled", "使用しない", "Deaktiviert", "不使用", "Désactivé", "사용 안 함", "Desactivado",
      "Disattivato", "Tắt", "ไม่ใช้",
    ],
    "three_taps": [
      "3 taps", "3回連打", "3-mal tippen", "连按 3 次", "3 appuis", "3회 연속", "3 pulsaciones", "3 tocchi",
      "Nhấn 3 lần", "กด 3 ครั้ง",
    ],
    "four_taps": [
      "4 taps", "4回連打", "4-mal tippen", "连按 4 次", "4 appuis", "4회 연속", "4 pulsaciones", "4 tocchi",
      "Nhấn 4 lần", "กด 4 ครั้ง",
    ],
    "five_taps": [
      "5 taps", "5回連打", "5-mal tippen", "连按 5 次", "5 appuis", "5회 연속", "5 pulsaciones", "5 tocchi",
      "Nhấn 5 lần", "กด 5 ครั้ง",
    ],
    "seconds_short": [
      "%.1f s", "%.1f秒", "%.1f s", "%.1f 秒", "%.1f s", "%.1f초", "%.1f s", "%.1f s", "%.1f giây",
      "%.1f วินาที",
    ],
    "native_disabled_hint": [
      "The native macOS Caps Lock is disabled while monitoring.", "監視中はmacOS標準Caps Lockを無効化します。",
      "Während der Überwachung ist das Standard-Caps-Lock von macOS deaktiviert.",
      "监控期间会禁用 macOS 原生 Caps Lock。",
      "La Verr. Maj. native de macOS est désactivée pendant la surveillance.",
      "감시 중에는 macOS 기본 Caps Lock이 비활성화됩니다.",
      "El Bloq Mayús nativo de macOS se desactiva durante la supervisión.",
      "Il Blocco Maiusc nativo di macOS è disattivato durante il monitoraggio.",
      "Caps Lock gốc của macOS bị tắt khi giám sát.",
      "Caps Lock ดั้งเดิมของ macOS จะถูกปิดระหว่างการตรวจจับ",
    ],
    "native_enabled_hint": [
      "%@ toggles only native Caps Lock. A single press is confirmed after %@.",
      "%@で標準Caps Lockだけを切り替えます。単押しは%@後に確定します。",
      "%@ schaltet nur Standard-Caps-Lock um. Ein Einzeldruck wird nach %@ bestätigt.",
      "%@仅切换原生 Caps Lock。单按会在%@后确认。",
      "%@ bascule uniquement la Verr. Maj. native. Un appui simple est confirmé après %@.",
      "%@은 기본 Caps Lock만 전환합니다. 한 번 누르기는 %@ 후 확정됩니다.",
      "%@ alterna solo el Bloq Mayús nativo. Una pulsación se confirma tras %@.",
      "%@ attiva solo il Blocco Maiusc nativo. Un singolo tocco viene confermato dopo %@.",
      "%@ chỉ chuyển Caps Lock gốc. Một lần nhấn được xác nhận sau %@.",
      "%@ จะสลับเฉพาะ Caps Lock ดั้งเดิม การกดครั้งเดียวจะยืนยันหลังจาก %@",
    ],
    "mode_subtitle": [
      "Choose what Caps Lock switches.", "Caps Lockを押したときに切り替える機能を選びます。",
      "Wählen, was Caps Lock umschaltet.", "选择按下 Caps Lock 时要切换的功能。",
      "Choisissez ce que Verr. Maj. doit basculer.", "Caps Lock으로 전환할 기능을 선택합니다.",
      "Elige qué función cambia Bloq Mayús.", "Scegli cosa cambia Blocco Maiusc.",
      "Chọn chức năng Caps Lock sẽ chuyển đổi.", "เลือกสิ่งที่ Caps Lock จะสลับ",
    ],
    "next_mode": [
      "Mode to use", "次に使うモード", "Zu verwendender Modus", "要使用的模式", "Mode à utiliser", "사용할 모드",
      "Modo que se usará", "Modalità da usare", "Chế độ sử dụng", "โหมดที่จะใช้",
    ],
    "in_use": [
      "In use", "使用中", "Aktiv", "使用中", "Utilisé", "사용 중", "En uso", "In uso", "Đang dùng", "กำลังใช้",
    ],
    "select": [
      "Select", "選択する", "Auswählen", "选择", "Sélectionner", "선택", "Seleccionar", "Seleziona", "Chọn",
      "เลือก",
    ],
    "no_extra_permission": [
      "No additional permission is required.", "追加の権限は必要ありません。",
      "Keine zusätzliche Berechtigung erforderlich.", "无需其他权限。",
      "Aucune autorisation supplémentaire n’est requise.", "추가 권한이 필요하지 않습니다.",
      "No se necesitan permisos adicionales.", "Non sono richieste autorizzazioni aggiuntive.",
      "Không cần quyền bổ sung.", "ไม่ต้องใช้สิทธิ์เพิ่มเติม",
    ],
    "fn_mode": [
      "Function key switching", "ファンクションキー切替", "Funktionstasten umschalten", "功能键切换",
      "Bascule des touches de fonction", "기능 키 전환", "Cambio de teclas de función",
      "Cambio tasti funzione", "Chuyển phím chức năng", "สลับปุ่มฟังก์ชัน",
    ],
    "fn_summary": [
      "Switch F1–F12 between media controls and standard function-key input.",
      "F1〜F12キーを、音量・明るさなどの操作と標準のファンクションキー入力で切り替えます。",
      "F1–F12 zwischen Mediensteuerung und normalen Funktionstasten umschalten.",
      "在媒体控制与标准功能键输入之间切换 F1–F12。",
      "Bascule F1–F12 entre commandes multimédias et touches de fonction standard.",
      "F1~F12를 미디어 제어와 표준 기능 키 입력 사이에서 전환합니다.",
      "Cambia F1–F12 entre controles multimedia y teclas de función estándar.",
      "Cambia F1–F12 tra controlli multimediali e tasti funzione standard.",
      "Chuyển F1–F12 giữa điều khiển đa phương tiện và phím chức năng chuẩn.",
      "สลับ F1–F12 ระหว่างการควบคุมสื่อและปุ่มฟังก์ชันมาตรฐาน",
    ],
    "media_controls": [
      "Media controls", "メディア操作", "Mediensteuerung", "媒体控制", "Commandes multimédias", "미디어 제어",
      "Controles multimedia", "Controlli multimediali", "Điều khiển đa phương tiện", "การควบคุมสื่อ",
    ],
    "function_input": [
      "F1–F12 input", "F1〜F12入力", "F1–F12-Eingabe", "F1–F12 输入", "Entrée F1–F12", "F1~F12 입력",
      "Entrada F1–F12", "Input F1–F12", "Nhập F1–F12", "อินพุต F1–F12",
    ],
    "media_hud": [
      "Media Keys", "メディアキー", "Medientasten", "媒体键", "Touches média", "미디어 키", "Teclas multimedia",
      "Tasti media", "Phím media", "ปุ่มสื่อ",
    ],
    "function_hud": [
      "Function Keys", "Functionキー", "Funktionstasten", "功能键", "Touches fonction", "기능 키",
      "Teclas de función", "Tasti funzione", "Phím chức năng", "ปุ่มฟังก์ชัน",
    ],
    "mic_mode": [
      "Microphone mute", "マイクのミュート", "Mikrofon stummschalten", "麦克风静音", "Coupure du microphone",
      "마이크 음소거", "Silencio del micrófono", "Disattivazione microfono", "Tắt tiếng micrô",
      "ปิดเสียงไมโครโฟน",
    ],
    "mic_summary": [
      "Enable or mute audio input from the selected microphone.", "選択したマイクの音声入力を有効またはミュートに切り替えます。",
      "Audioeingang des gewählten Mikrofons aktivieren oder stummschalten.", "启用所选麦克风的音频输入或将其静音。",
      "Active ou coupe l’entrée audio du microphone sélectionné.", "선택한 마이크의 오디오 입력을 켜거나 음소거합니다.",
      "Activa o silencia la entrada del micrófono seleccionado.",
      "Attiva o disattiva l’ingresso del microfono selezionato.",
      "Bật hoặc tắt tiếng đầu vào từ micrô đã chọn.", "เปิดหรือปิดเสียงอินพุตจากไมโครโฟนที่เลือก",
    ],
    "mic_on": [
      "Microphone on", "マイク ON", "Mikrofon an", "麦克风开启", "Micro activé", "마이크 켬",
      "Micrófono activo", "Microfono attivo", "Micrô bật", "ไมโครโฟนเปิด",
    ],
    "muted": [
      "Muted", "ミュート", "Stumm", "已静音", "Muet", "음소거", "Silenciado", "Muto", "Đã tắt tiếng",
      "ปิดเสียง",
    ],
    "mic_note": [
      "Some USB and virtual input devices do not support software mute.",
      "一部のUSB・仮想入力デバイスはソフトウェアミュートに対応しません。",
      "Einige USB- und virtuelle Eingabegeräte unterstützen keine Software-Stummschaltung.",
      "部分 USB 和虚拟输入设备不支持软件静音。",
      "Certains périphériques USB et virtuels ne prennent pas en charge la coupure logicielle.",
      "일부 USB 및 가상 입력 장치는 소프트웨어 음소거를 지원하지 않습니다.",
      "Algunos dispositivos USB y virtuales no admiten silencio por software.",
      "Alcuni dispositivi USB e virtuali non supportano il silenziamento software.",
      "Một số thiết bị USB và đầu vào ảo không hỗ trợ tắt tiếng bằng phần mềm.",
      "อุปกรณ์อินพุต USB และเสมือนบางชนิดไม่รองรับการปิดเสียงด้วยซอฟต์แวร์",
    ],
    "appearance_mode": [
      "Appearance switching", "画面の外観切替", "Erscheinungsbild umschalten", "外观切换",
      "Bascule de l’apparence", "화면 모드 전환", "Cambio de apariencia", "Cambio aspetto",
      "Chuyển giao diện", "สลับลักษณะหน้าจอ",
    ],
    "appearance_summary": [
      "Switch macOS between Light and Dark appearance.", "macOSの表示をライトモードとダークモードに切り替えます。",
      "macOS zwischen hellem und dunklem Erscheinungsbild umschalten.", "在浅色与深色外观之间切换 macOS。",
      "Bascule macOS entre les apparences claire et sombre.", "macOS 화면을 라이트 모드와 다크 모드로 전환합니다.",
      "Cambia macOS entre los modos claro y oscuro.", "Cambia macOS tra aspetto chiaro e scuro.",
      "Chuyển macOS giữa giao diện Sáng và Tối.", "สลับ macOS ระหว่างโหมดสว่างและมืด",
    ],
    "light_mode": [
      "Light mode", "ライトモード", "Hell", "浅色模式", "Mode clair", "라이트 모드", "Modo claro",
      "Modalità chiara", "Chế độ Sáng", "โหมดสว่าง",
    ],
    "dark_mode": [
      "Dark mode", "ダークモード", "Dunkel", "深色模式", "Mode sombre", "다크 모드", "Modo oscuro",
      "Modalità scura", "Chế độ Tối", "โหมดมืด",
    ],
    "light_hud": ["Light", "ライト", "Hell", "浅色", "Clair", "라이트", "Claro", "Chiaro", "Sáng", "สว่าง"],
    "dark_hud": ["Dark", "ダーク", "Dunkel", "深色", "Sombre", "다크", "Oscuro", "Scuro", "Tối", "มืด"],
    "appearance_note": [
      "The first switch requires permission to automate System Events.",
      "初回切替時に、システムイベントの自動操作許可が必要です。",
      "Beim ersten Umschalten ist die Automation von System Events zu erlauben.",
      "首次切换时需要允许自动操作“系统事件”。",
      "La première bascule nécessite l’autorisation d’automatiser System Events.",
      "처음 전환할 때 시스템 이벤트 자동화 권한이 필요합니다.",
      "El primer cambio requiere permiso para automatizar System Events.",
      "Il primo cambio richiede l’autorizzazione per automatizzare System Events.",
      "Lần chuyển đầu tiên cần quyền tự động hóa System Events.",
      "การสลับครั้งแรกต้องอนุญาตการทำงานอัตโนมัติของ System Events",
    ],
    "awake_mode": [
      "Sleep prevention", "スリープ防止", "Ruhezustand verhindern", "防止睡眠", "Prévention de veille",
      "잠자기 방지", "Evitar suspensión", "Impedisci stop", "Ngăn chế độ ngủ", "ป้องกันการพักเครื่อง",
    ],
    "awake_summary": [
      "Allow normal macOS display sleep or temporarily prevent it.",
      "macOS標準のディスプレイスリープを許可するか、一時的に防止します。",
      "Normalen macOS-Display-Ruhezustand erlauben oder vorübergehend verhindern.",
      "允许 macOS 正常关闭显示器或暂时阻止它。",
      "Autorise la veille normale de l’écran macOS ou la bloque temporairement.",
      "macOS 기본 디스플레이 잠자기를 허용하거나 일시적으로 방지합니다.",
      "Permite la suspensión normal de pantalla de macOS o la impide temporalmente.",
      "Consente lo stop normale dello schermo macOS o lo impedisce temporaneamente.",
      "Cho phép màn hình macOS ngủ bình thường hoặc tạm thời ngăn chặn.",
      "อนุญาตให้จอภาพ macOS พักตามปกติหรือป้องกันไว้ชั่วคราว",
    ],
    "sleep_allowed": [
      "Sleep allowed", "スリープ許可", "Ruhezustand erlaubt", "允许睡眠", "Veille autorisée", "잠자기 허용",
      "Suspensión permitida", "Stop consentito", "Cho phép ngủ", "อนุญาตพักเครื่อง",
    ],
    "sleep_prevented": [
      "Sleep prevented", "スリープ防止中", "Ruhezustand blockiert", "已防止睡眠", "Veille bloquée", "잠자기 방지 중",
      "Suspensión bloqueada", "Stop impedito", "Đang chặn ngủ", "กำลังป้องกันการพัก",
    ],
    "sleep_allowed_hud": [
      "Sleep Allowed", "スリープ許可", "Ruhe erlaubt", "允许睡眠", "Veille permise", "잠자기 허용",
      "Suspensión OK", "Stop consentito", "Cho phép ngủ", "อนุญาตพัก",
    ],
    "sleep_prevented_hud": [
      "Stay Awake", "スリープ防止", "Wach bleiben", "防止睡眠", "Rester éveillé", "잠자기 방지", "Sin suspensión",
      "Sempre attivo", "Chặn ngủ", "ป้องกันพัก",
    ],
    "awake_note": [
      "Closing Capswitch automatically releases sleep prevention.",
      "Capswitchを終了するとスリープ防止は自動的に解除されます。",
      "Beim Beenden von Capswitch wird die Sperre automatisch aufgehoben.",
      "退出 Capswitch 时会自动解除睡眠阻止。",
      "Quitter Capswitch désactive automatiquement le blocage de veille.",
      "Capswitch를 종료하면 잠자기 방지가 자동으로 해제됩니다.",
      "Al cerrar Capswitch se desactiva automáticamente el bloqueo.",
      "Chiudendo Capswitch la prevenzione dello stop viene rimossa.",
      "Thoát Capswitch sẽ tự động bỏ chặn chế độ ngủ.",
      "เมื่อปิด Capswitch การป้องกันการพักจะถูกยกเลิกโดยอัตโนมัติ",
    ],
    "top_right": [
      "Top right", "右上", "Oben rechts", "右上", "En haut à droite", "오른쪽 위", "Arriba derecha",
      "In alto a destra", "Trên phải", "ขวาบน",
    ],
    "top_center": [
      "Top center", "上中央", "Oben mittig", "顶部中央", "En haut au centre", "위 중앙", "Arriba centro",
      "In alto al centro", "Trên giữa", "กึ่งกลางบน",
    ],
    "top_left": [
      "Top left", "左上", "Oben links", "左上", "En haut à gauche", "왼쪽 위", "Arriba izquierda",
      "In alto a sinistra", "Trên trái", "ซ้ายบน",
    ],
    "bottom_right": [
      "Bottom right", "右下", "Unten rechts", "右下", "En bas à droite", "오른쪽 아래", "Abajo derecha",
      "In basso a destra", "Dưới phải", "ขวาล่าง",
    ],
    "bottom_center": [
      "Bottom center", "下中央", "Unten mittig", "底部中央", "En bas au centre", "아래 중앙", "Abajo centro",
      "In basso al centro", "Dưới giữa", "กึ่งกลางล่าง",
    ],
    "bottom_left": [
      "Bottom left", "左下", "Unten links", "左下", "En bas à gauche", "왼쪽 아래", "Abajo izquierda",
      "In basso a sinistra", "Dưới trái", "ซ้ายล่าง",
    ],
    "center": [
      "Center", "中央", "Mitte", "中央", "Centre", "중앙", "Centro", "Centro", "Giữa", "กึ่งกลาง",
    ],
    "healthy": [
      "Ready", "正常", "Bereit", "正常", "Prêt", "정상", "Listo", "Pronto", "Sẵn sàng", "พร้อม",
    ],
    "paused": [
      "Paused", "一時停止中", "Pausiert", "已暂停", "En pause", "일시 정지", "En pausa", "In pausa",
      "Đã tạm dừng", "หยุดชั่วคราว",
    ],
    "permission_required": [
      "Accessibility permission required", "アクセシビリティの許可が必要",
      "Bedienungshilfe-Berechtigung erforderlich", "需要辅助功能权限",
      "Autorisation d’accessibilité requise", "손쉬운 사용 권한 필요",
      "Se requiere permiso de accesibilidad", "Autorizzazione Accessibilità richiesta",
      "Cần quyền Trợ năng", "ต้องใช้สิทธิ์การช่วยการเข้าถึง",
    ],
    "degraded": [
      "Some features are unavailable", "一部機能が利用できません", "Einige Funktionen sind nicht verfügbar",
      "部分功能不可用", "Certaines fonctions sont indisponibles", "일부 기능을 사용할 수 없음",
      "Algunas funciones no están disponibles", "Alcune funzioni non sono disponibili",
      "Một số chức năng không khả dụng", "คุณสมบัติบางอย่างใช้ไม่ได้",
    ],
    "running": [
      "Running", "稼働中", "Aktiv", "运行中", "En cours", "실행 중", "En ejecución", "In esecuzione",
      "Đang chạy", "กำลังทำงาน",
    ],
    "running_degraded": [
      "Running (issue detected)", "稼働中（一部機能に問題）", "Aktiv (Problem erkannt)", "运行中（检测到问题）",
      "En cours (problème détecté)", "실행 중(문제 감지)", "En ejecución (problema detectado)",
      "In esecuzione (problema rilevato)", "Đang chạy (có sự cố)", "กำลังทำงาน (พบปัญหา)",
    ],
    "stopped_permission": [
      "Stopped (permission required)", "停止中（アクセシビリティ未許可）", "Gestoppt (Berechtigung erforderlich)",
      "已停止（需要权限）", "Arrêté (autorisation requise)", "중지됨(권한 필요)", "Detenido (permiso necesario)",
      "Fermo (autorizzazione richiesta)", "Đã dừng (cần quyền)", "หยุดทำงาน (ต้องใช้สิทธิ์)",
    ],
    "stopped_permission_named": [
      "Stopped (%@ not allowed)", "停止中（%@未許可）", "Gestoppt (%@ nicht erlaubt)",
      "已停止（未允许%@）", "Arrêté (%@ non autorisé)", "중지됨(%@ 허용 안 됨)",
      "Detenido (%@ no permitido)", "Fermo (%@ non consentito)",
      "Đã dừng (%@ chưa được phép)", "หยุดทำงาน (ยังไม่อนุญาต %@)",
    ],
    "stopped_license": [
      "Stopped by license", "ライセンスのため停止", "Wegen Lizenz gestoppt", "因许可证而停止",
      "Arrêté par la licence", "라이선스로 인해 중지", "Detenido por licencia", "Fermo per licenza",
      "Đã dừng do giấy phép", "หยุดเนื่องจากสิทธิ์ใช้งาน",
    ],
    "stopped": [
      "Stopped", "停止中", "Gestoppt", "已停止", "Arrêté", "중지됨", "Detenido", "Fermo", "Đã dừng",
      "หยุดทำงาน",
    ],
    "checking": [
      "Checking…", "確認中…", "Wird geprüft…", "正在检查…", "Vérification…", "확인 중…", "Comprobando…",
      "Verifica…", "Đang kiểm tra…", "กำลังตรวจสอบ…",
    ],
    "operation_status": [
      "Operation: %@", "動作: %@", "Betrieb: %@", "运行状态：%@", "Fonctionnement : %@", "동작: %@",
      "Funcionamiento: %@", "Funzionamento: %@", "Hoạt động: %@", "การทำงาน: %@",
    ],
    "usage_status": [
      "Access: %@", "利用状態: %@", "Nutzung: %@", "使用状态：%@", "Accès : %@", "이용 상태: %@", "Acceso: %@",
      "Accesso: %@", "Trạng thái: %@", "สถานะการใช้: %@",
    ],
    "settings_ellipsis": [
      "Settings…", "設定…", "Einstellungen…", "设置…", "Réglages…", "설정…", "Ajustes…", "Impostazioni…",
      "Cài đặt…", "การตั้งค่า…",
    ],
    "license_ellipsis": [
      "License…", "ライセンス…", "Lizenz…", "许可证…", "Licence…", "라이선스…", "Licencia…", "Licenza…",
      "Giấy phép…", "สิทธิ์ใช้งาน…",
    ],
    "quit": [
      "Quit Capswitch", "Capswitchを終了", "Capswitch beenden", "退出 Capswitch", "Quitter Capswitch",
      "Capswitch 종료", "Salir de Capswitch", "Esci da Capswitch", "Thoát Capswitch",
      "ออกจาก Capswitch",
    ],
    "settings_title": [
      "Capswitch Settings", "Capswitch 設定", "Capswitch-Einstellungen", "Capswitch 设置",
      "Réglages Capswitch", "Capswitch 설정", "Ajustes de Capswitch", "Impostazioni Capswitch",
      "Cài đặt Capswitch", "การตั้งค่า Capswitch",
    ],
    "license_title": [
      "Capswitch License", "Capswitch ライセンス", "Capswitch-Lizenz", "Capswitch 许可证",
      "Licence Capswitch", "Capswitch 라이선스", "Licencia de Capswitch", "Licenza Capswitch",
      "Giấy phép Capswitch", "สิทธิ์ใช้งาน Capswitch",
    ],
    "enable_title": [
      "Enable Capswitch", "Capswitchを有効にする", "Capswitch aktivieren", "启用 Capswitch",
      "Activer Capswitch", "Capswitch 활성화", "Activar Capswitch", "Abilita Capswitch",
      "Bật Capswitch", "เปิดใช้งาน Capswitch",
    ],
    "trial_active": [
      "Trial (%d days left)", "試用期間中（残り%d日）", "Testversion (noch %d Tage)", "试用期（剩余 %d 天）",
      "Essai (%d jours restants)", "체험판(%d일 남음)", "Prueba (%d días restantes)",
      "Prova (%d giorni rimasti)", "Dùng thử (còn %d ngày)", "ทดลองใช้ (เหลือ %d วัน)",
    ],
    "licensed": [
      "Licensed", "ライセンス認証済み", "Lizenziert", "已授权", "Sous licence", "라이선스 인증됨", "Con licencia",
      "Con licenza", "Đã cấp phép", "มีสิทธิ์ใช้งาน",
    ],
    "validation_deferred": [
      "Licensed (check when online)", "認証済み（次回オンライン時に確認）", "Lizenziert (Online-Prüfung ausstehend)",
      "已授权（联网后检查）", "Sous licence (vérification en ligne à venir)", "인증됨(온라인 연결 시 확인)",
      "Con licencia (comprobar al conectarse)", "Con licenza (verifica alla connessione)",
      "Đã cấp phép (kiểm tra khi trực tuyến)", "มีสิทธิ์ใช้งาน (ตรวจเมื่อออนไลน์)",
    ],
    "license_required": [
      "License required", "ライセンスが必要", "Lizenz erforderlich", "需要许可证", "Licence requise", "라이선스 필요",
      "Licencia necesaria", "Licenza richiesta", "Cần giấy phép", "ต้องมีสิทธิ์ใช้งาน",
    ],
    "startup_trial_title": [
      "Capswitch is in trial mode", "Capswitchは試用期間中です", "Capswitch läuft im Testmodus",
      "Capswitch 正处于试用期", "Capswitch est en période d’essai", "Capswitch 체험판 사용 중",
      "Capswitch está en período de prueba", "Capswitch è in modalità di prova",
      "Capswitch đang trong thời gian dùng thử", "Capswitch อยู่ในช่วงทดลองใช้",
    ],
    "startup_trial_message": [
      "All features are available for %d more days. You can enter a purchased license at any time.",
      "すべての機能をあと%d日利用できます。購入済みライセンスはいつでも登録できます。",
      "Alle Funktionen sind noch %d Tage verfügbar. Eine gekaufte Lizenz kann jederzeit eingegeben werden.",
      "所有功能还可使用 %d 天。您可以随时输入已购买的许可证。",
      "Toutes les fonctions restent disponibles pendant %d jours. Vous pouvez saisir une licence achetée à tout moment.",
      "모든 기능을 %d일 더 사용할 수 있습니다. 구매한 라이선스는 언제든지 등록할 수 있습니다.",
      "Todas las funciones estarán disponibles durante %d días más. Puedes introducir una licencia comprada en cualquier momento.",
      "Tutte le funzioni sono disponibili per altri %d giorni. Puoi inserire una licenza acquistata in qualsiasi momento.",
      "Mọi tính năng còn dùng được trong %d ngày. Bạn có thể nhập giấy phép đã mua bất cứ lúc nào.",
      "ทุกฟีเจอร์ยังใช้งานได้อีก %d วัน และสามารถป้อนสิทธิ์ใช้งานที่ซื้อแล้วได้ทุกเมื่อ",
    ],
    "startup_license_required_title": [
      "A valid license is required", "ライセンスが無効です", "Eine gültige Lizenz ist erforderlich",
      "需要有效许可证", "Une licence valide est requise", "유효한 라이선스가 필요합니다",
      "Se necesita una licencia válida", "È richiesta una licenza valida", "Cần giấy phép hợp lệ",
      "ต้องมีสิทธิ์ใช้งานที่ถูกต้อง",
    ],
    "startup_license_required_message": [
      "Caps Lock monitoring is stopped. %@ Open License to purchase or verify a key.",
      "Caps Lock監視を停止しています。%@ 「ライセンスを開く」から購入またはキーの認証を行ってください。",
      "Die Caps-Lock-Überwachung ist gestoppt. %@ Öffnen Sie „Lizenz“, um eine Lizenz zu kaufen oder einen Schlüssel zu prüfen.",
      "Caps Lock 监控已停止。%@ 请打开许可证页面购买或验证密钥。",
      "La surveillance de Verr. Maj. est arrêtée. %@ Ouvrez la licence pour acheter ou vérifier une clé.",
      "Caps Lock 감시가 중지되었습니다. %@ 라이선스를 열어 구매하거나 키를 인증하세요.",
      "La supervisión de Bloq Mayús está detenida. %@ Abre Licencia para comprar o verificar una clave.",
      "Il monitoraggio di Blocco Maiusc è fermo. %@ Apri Licenza per acquistare o verificare una chiave.",
      "Giám sát Caps Lock đã dừng. %@ Hãy mở Giấy phép để mua hoặc xác minh khóa.",
      "การตรวจจับ Caps Lock หยุดอยู่ %@ เปิดหน้าสิทธิ์ใช้งานเพื่อซื้อหรือตรวจสอบคีย์",
    ],
    "open_license": [
      "Open License", "ライセンスを開く", "Lizenz öffnen", "打开许可证", "Ouvrir la licence", "라이선스 열기",
      "Abrir licencia", "Apri licenza", "Mở giấy phép", "เปิดสิทธิ์ใช้งาน",
    ],
    "continue_trial": [
      "Continue trial", "試用を続ける", "Testversion fortsetzen", "继续试用", "Continuer l’essai", "체험 계속",
      "Continuar prueba", "Continua la prova", "Tiếp tục dùng thử", "ทดลองใช้ต่อ",
    ],
    "unverified": [
      "Not verified", "未認証", "Nicht verifiziert", "未验证", "Non vérifié", "미인증", "Sin verificar",
      "Non verificato", "Chưa xác minh", "ยังไม่ยืนยัน",
    ],
    "permission_heading": [
      "Capswitch needs permission", "Capswitchを使うには権限が必要です", "Capswitch benötigt eine Berechtigung",
      "Capswitch 需要权限", "Capswitch a besoin d’une autorisation", "Capswitch에 권한이 필요합니다",
      "Capswitch necesita permiso", "Capswitch richiede un’autorizzazione",
      "Capswitch cần quyền truy cập", "Capswitch ต้องใช้สิทธิ์",
    ],
    "permission_intro": [
      "Allow Accessibility so Caps Lock can switch modes.",
      "Caps Lockをモード切替として扱うために、アクセシビリティを許可してください。",
      "Bedienungshilfen erlauben, damit Caps Lock Modi wechseln kann.",
      "请允许辅助功能，以便用 Caps Lock 切换模式。",
      "Autorisez l’accessibilité pour utiliser Verr. Maj. comme sélecteur de mode.",
      "Caps Lock으로 모드를 전환하려면 손쉬운 사용을 허용하세요.",
      "Permite Accesibilidad para cambiar de modo con Bloq Mayús.",
      "Consenti Accessibilità per cambiare modalità con Blocco Maiusc.",
      "Cho phép Trợ năng để Caps Lock có thể chuyển chế độ.",
      "อนุญาตการช่วยการเข้าถึงเพื่อใช้ Caps Lock สลับโหมด",
    ],
    "permission_row_detail": [
      "Use Caps Lock to switch modes", "Caps Lockをモード切替として扱います",
      "Caps Lock zum Umschalten von Modi verwenden", "使用 Caps Lock 切换模式",
      "Utiliser Verr. Maj. pour changer de mode", "Caps Lock으로 모드 전환",
      "Usar Bloq Mayús para cambiar de modo", "Usa Blocco Maiusc per cambiare modalità",
      "Dùng Caps Lock để chuyển chế độ", "ใช้ Caps Lock เพื่อสลับโหมด",
    ],
    "permission_wait_hint": [
      "Until allowed, Capswitch does not capture input and Caps Lock behaves normally.",
      "許可されるまではCapswitchは入力を捕捉せず、通常のCaps Lockとして動作します。",
      "Bis zur Freigabe erfasst Capswitch keine Eingaben und Caps Lock funktioniert normal.",
      "允许前，Capswitch 不会捕获输入，Caps Lock 会正常工作。",
      "Sans autorisation, Capswitch n’intercepte pas la saisie et Verr. Maj. fonctionne normalement.",
      "허용 전에는 Capswitch가 입력을 가로채지 않으며 Caps Lock은 정상 작동합니다.",
      "Hasta permitirlo, Capswitch no captura la entrada y Bloq Mayús funciona normalmente.",
      "Finché non è consentito, Capswitch non intercetta l’input e Blocco Maiusc funziona normalmente.",
      "Cho đến khi được cho phép, Capswitch không chặn đầu vào và Caps Lock hoạt động bình thường.",
      "จนกว่าจะอนุญาต Capswitch จะไม่ดักจับอินพุตและ Caps Lock จะทำงานตามปกติ",
    ],
    "later": [
      "Later", "あとで", "Später", "稍后", "Plus tard", "나중에", "Más tarde", "Più tardi", "Để sau",
      "ภายหลัง",
    ],
    "check_permission": [
      "Check permission", "許可を確認", "Berechtigung prüfen", "检查权限", "Vérifier l’autorisation",
      "권한 확인", "Comprobar permiso", "Controlla autorizzazione", "Kiểm tra quyền", "ตรวจสอบสิทธิ์",
    ],
    "enable_permission": [
      "Enable permission", "権限をオンにする", "Berechtigung aktivieren", "启用权限", "Activer l’autorisation",
      "권한 켜기", "Activar permiso", "Abilita autorizzazione", "Bật quyền", "เปิดสิทธิ์",
    ],
    "allowed": [
      "Allowed", "許可済み", "Erlaubt", "已允许", "Autorisé", "허용됨", "Permitido", "Consentito",
      "Đã cho phép", "อนุญาตแล้ว",
    ],
    "available": [
      "Available", "利用可能", "Verfügbar", "可用", "Disponible", "사용 가능", "Disponible", "Disponibile",
      "Khả dụng", "พร้อมใช้งาน",
    ],
    "license_subtitle": [
      "Activate a perpetual Capswitch license.", "Capswitchの買い切りライセンスを有効にします。",
      "Eine dauerhafte Capswitch-Lizenz aktivieren.", "激活 Capswitch 永久许可证。",
      "Activez une licence perpétuelle Capswitch.", "Capswitch 영구 라이선스를 활성화합니다.",
      "Activa una licencia perpetua de Capswitch.", "Attiva una licenza permanente di Capswitch.",
      "Kích hoạt giấy phép Capswitch vĩnh viễn.", "เปิดใช้งานสิทธิ์ Capswitch แบบถาวร",
    ],
    "license_key": [
      "License key", "ライセンスキー", "Lizenzschlüssel", "许可证密钥", "Clé de licence", "라이선스 키",
      "Clave de licencia", "Chiave di licenza", "Khóa giấy phép", "คีย์สิทธิ์ใช้งาน",
    ],
    "license_privacy": [
      "The key is sent securely to the license service for verification.",
      "キーは認証のためライセンスサービスへ安全に送信されます。",
      "Der Schlüssel wird zur Prüfung sicher an den Lizenzdienst gesendet.", "密钥会安全发送到许可证服务进行验证。",
      "La clé est envoyée de manière sécurisée au service de licence pour vérification.",
      "키는 인증을 위해 라이선스 서비스로 안전하게 전송됩니다.",
      "La clave se envía de forma segura al servicio de licencias para su verificación.",
      "La chiave viene inviata in modo sicuro al servizio licenze per la verifica.",
      "Khóa được gửi an toàn đến dịch vụ cấp phép để xác minh.",
      "คีย์จะถูกส่งอย่างปลอดภัยไปยังบริการสิทธิ์ใช้งานเพื่อตรวจสอบ",
    ],
    "license_config": [
      "License verification is not configured in this build.", "このビルドにはライセンス認証が設定されていません。",
      "Die Lizenzprüfung ist in diesem Build nicht konfiguriert.", "此版本未配置许可证验证。",
      "La vérification de licence n’est pas configurée dans cette version.",
      "이 빌드에는 라이선스 인증이 설정되어 있지 않습니다.",
      "La verificación de licencia no está configurada en esta compilación.",
      "La verifica della licenza non è configurata in questa build.",
      "Bản dựng này chưa được cấu hình xác minh giấy phép.", "รุ่นนี้ยังไม่ได้ตั้งค่าการตรวจสอบสิทธิ์ใช้งาน",
    ],
    "license_test_environment": [
      "Test environment", "テスト環境", "Testumgebung", "测试环境", "Environnement de test", "테스트 환경",
      "Entorno de prueba", "Ambiente di test", "Môi trường thử nghiệm", "สภาพแวดล้อมทดสอบ",
    ],
    "buy_license": [
      "Buy a license", "ライセンスを購入", "Lizenz kaufen", "购买许可证", "Acheter une licence", "라이선스 구매",
      "Comprar una licencia", "Acquista una licenza", "Mua giấy phép", "ซื้อสิทธิ์ใช้งาน",
    ],
    "open_customer_portal": [
      "View purchases and keys", "購入情報・キーを確認", "Käufe und Schlüssel anzeigen", "查看购买记录和密钥",
      "Voir les achats et les clés", "구매 및 키 확인", "Ver compras y claves",
      "Visualizza acquisti e chiavi", "Xem giao dịch và khóa", "ดูการซื้อและคีย์",
    ],
    "license_purchase_hint": [
      "After purchase, copy the key from the completion page and enter it below.",
      "購入後、購入完了画面でキーをコピーし、下の欄へ入力してください。",
      "Nach dem Kauf den Schlüssel von der Abschlussseite kopieren und unten eingeben.",
      "购买后，请从完成页面复制密钥并在下方输入。",
      "Après l’achat, copiez la clé depuis la page de confirmation puis saisissez-la ci-dessous.",
      "구매 후 완료 화면에서 키를 복사하여 아래에 입력하세요.",
      "Después de comprar, copia la clave de la página de confirmación e introdúcela abajo.",
      "Dopo l’acquisto, copia la chiave dalla pagina di conferma e inseriscila qui sotto.",
      "Sau khi mua, sao chép khóa từ trang hoàn tất và nhập bên dưới.",
      "หลังซื้อ ให้คัดลอกคีย์จากหน้าสำเร็จแล้วป้อนด้านล่าง",
    ],
    "verify_license": [
      "Verify license", "ライセンスを確認", "Lizenz prüfen", "验证许可证", "Vérifier la licence", "라이선스 확인",
      "Verificar licencia", "Verifica licenza", "Xác minh giấy phép", "ตรวจสอบสิทธิ์ใช้งาน",
    ],
    "recheck_license": [
      "Recheck online", "オンラインで再確認", "Online erneut prüfen", "在线重新检查", "Revérifier en ligne",
      "온라인에서 다시 확인", "Volver a comprobar en línea", "Ricontrolla online", "Kiểm tra lại trực tuyến",
      "ตรวจสอบออนไลน์อีกครั้ง",
    ],
    "remove_license": [
      "Remove key from this Mac", "このMacからキーを削除", "Schlüssel von diesem Mac entfernen",
      "从此 Mac 移除密钥", "Retirer la clé de ce Mac", "이 Mac에서 키 삭제", "Eliminar clave de este Mac",
      "Rimuovi la chiave da questo Mac", "Xóa khóa khỏi máy Mac này", "ลบคีย์จาก Mac เครื่องนี้",
    ],
    "trial_details": [
      "You can try every feature for %d more days.", "すべての機能をあと%d日試せます。",
      "Alle Funktionen können noch %d Tage getestet werden.", "所有功能还可试用 %d 天。",
      "Vous pouvez essayer toutes les fonctions pendant encore %d jours.",
      "모든 기능을 %d일 더 체험할 수 있습니다.", "Puedes probar todas las funciones durante %d días más.",
      "Puoi provare tutte le funzioni per altri %d giorni.",
      "Bạn có thể dùng thử mọi tính năng thêm %d ngày.", "คุณสามารถทดลองใช้ทุกฟีเจอร์ได้อีก %d วัน",
    ],
    "key": ["Key", "キー", "Schlüssel", "密钥", "Clé", "키", "Clave", "Chiave", "Khóa", "คีย์"],
    "applies_to": [
      "Applies to", "対象", "Gültig für", "适用于", "Valable pour", "적용 대상", "Válida para", "Valida per",
      "Áp dụng cho", "ใช้กับ",
    ],
    "last_checked": [
      "Last checked", "最終確認", "Zuletzt geprüft", "上次检查", "Dernière vérification", "마지막 확인",
      "Última comprobación", "Ultimo controllo", "Kiểm tra lần cuối", "ตรวจสอบล่าสุด",
    ],
    "verify_online": [
      "Verify your purchased license online.", "オンラインで購入ライセンスを確認してください。",
      "Gekaufte Lizenz online prüfen.", "请在线验证购买的许可证。", "Vérifiez en ligne la licence achetée.",
      "구매한 라이선스를 온라인에서 확인하세요.", "Verifica en línea la licencia adquirida.",
      "Verifica online la licenza acquistata.", "Hãy xác minh giấy phép đã mua trực tuyến.",
      "ตรวจสอบสิทธิ์ใช้งานที่ซื้อทางออนไลน์",
    ],
    "license_key_required": [
      "Enter a license key.", "ライセンスキーを入力してください。", "Lizenzschlüssel eingeben.", "请输入许可证密钥。",
      "Saisissez une clé de licence.", "라이선스 키를 입력하세요.", "Introduce una clave de licencia.",
      "Inserisci una chiave di licenza.", "Nhập khóa giấy phép.", "ป้อนคีย์สิทธิ์ใช้งาน",
    ],
    "trial_ended": [
      "The 14-day trial has ended.", "14日間の試用期間が終了しました。", "Die 14-tägige Testphase ist beendet.",
      "14 天试用期已结束。", "La période d’essai de 14 jours est terminée.", "14일 체험 기간이 종료되었습니다.",
      "La prueba de 14 días ha terminado.", "Il periodo di prova di 14 giorni è terminato.",
      "Thời gian dùng thử 14 ngày đã kết thúc.", "ช่วงทดลองใช้ 14 วันสิ้นสุดแล้ว",
    ],
    "display_subtitle": [
      "Show switch results on screen and with the physical LED.", "切替結果を画面と物理LEDへ返します。",
      "Umschaltergebnis auf dem Bildschirm und über die LED anzeigen.", "通过屏幕和物理 LED 显示切换结果。",
      "Affiche le résultat à l’écran et avec la LED physique.", "전환 결과를 화면과 물리 LED로 표시합니다.",
      "Muestra el resultado en pantalla y mediante el LED físico.",
      "Mostra il risultato sullo schermo e con il LED fisico.",
      "Hiển thị kết quả trên màn hình và bằng đèn LED vật lý.", "แสดงผลการสลับบนหน้าจอและไฟ LED จริง",
    ],
    "show_hud": [
      "Show HUD when switching", "切替時にHUDを表示", "HUD beim Umschalten anzeigen", "切换时显示 HUD",
      "Afficher le HUD au changement", "전환 시 HUD 표시", "Mostrar HUD al cambiar",
      "Mostra HUD al cambio", "Hiển thị HUD khi chuyển", "แสดง HUD เมื่อสลับ",
    ],
    "display_position": [
      "Position", "表示位置", "Position", "显示位置", "Position", "표시 위치", "Posición", "Posizione",
      "Vị trí", "ตำแหน่ง",
    ],
    "edge_distance": [
      "Distance from screen edge", "画面端からの距離", "Abstand zum Bildschirmrand", "距屏幕边缘距离",
      "Distance du bord de l’écran", "화면 가장자리와의 거리", "Distancia al borde", "Distanza dal bordo",
      "Khoảng cách đến cạnh màn hình", "ระยะจากขอบหน้าจอ",
    ],
    "center_no_inset": [
      "Edge distance does not apply to the center position.", "中央表示では画面端からの距離は適用されません。",
      "In der Mitte gilt der Randabstand nicht.", "居中显示不应用边缘距离。",
      "La distance du bord ne s’applique pas au centre.", "중앙 위치에는 가장자리 거리가 적용되지 않습니다.",
      "La distancia al borde no se aplica al centro.",
      "La distanza dal bordo non si applica al centro.",
      "Khoảng cách cạnh không áp dụng cho vị trí giữa.", "ระยะจากขอบไม่มีผลเมื่อตั้งไว้กึ่งกลาง",
    ],
    "display_duration": [
      "Duration", "表示時間", "Dauer", "显示时间", "Durée", "표시 시간", "Duración", "Durata", "Thời lượng",
      "ระยะเวลาแสดง",
    ],
    "led_explanation": [
      "While monitoring Caps Lock, its LED shows the current state of the selected mode.",
      "Caps Lockの監視中は、キーのランプを選択中モードの現在状態に合わせて点灯・消灯します。",
      "Während der Überwachung zeigt die Caps-Lock-LED den aktuellen Modusstatus.",
      "监控 Caps Lock 时，其 LED 会显示所选模式的当前状态。",
      "Pendant la surveillance, la LED Verr. Maj. indique l’état actuel du mode.",
      "Caps Lock 감시 중에는 LED가 선택한 모드의 현재 상태를 표시합니다.",
      "Durante la supervisión, el LED de Bloq Mayús muestra el estado actual del modo.",
      "Durante il monitoraggio, il LED mostra lo stato corrente della modalità.",
      "Khi giám sát, đèn Caps Lock hiển thị trạng thái hiện tại của chế độ.",
      "ระหว่างตรวจจับ ไฟ Caps Lock จะแสดงสถานะปัจจุบันของโหมด",
    ],
    "target_keyboard": [
      "Keyboard", "対象キーボード", "Tastatur", "键盘", "Clavier", "대상 키보드", "Teclado", "Tastiera",
      "Bàn phím", "แป้นพิมพ์",
    ],
    "no_led_keyboard": [
      "No LED-compatible keyboard", "LED対応キーボードなし", "Keine LED-kompatible Tastatur", "无兼容 LED 的键盘",
      "Aucun clavier LED compatible", "LED 호환 키보드 없음", "Ningún teclado LED compatible",
      "Nessuna tastiera LED compatibile", "Không có bàn phím LED tương thích",
      "ไม่มีแป้นพิมพ์ LED ที่รองรับ",
    ],
    "led_on_state": [
      "State that lights the LED", "ランプを点灯する状態", "Status für eingeschaltete LED", "LED 点亮状态",
      "État qui allume la LED", "LED가 켜지는 상태", "Estado que enciende el LED", "Stato con LED acceso",
      "Trạng thái bật đèn LED", "สถานะที่เปิดไฟ LED",
    ],
    "led_off_equals": [
      "Off = %@", "消灯 = %@", "Aus = %@", "熄灭 = %@", "Éteinte = %@", "꺼짐 = %@", "Apagado = %@",
      "Spento = %@", "Tắt = %@", "ดับ = %@",
    ],
    "led_on_equals": [
      "On = %@", "点灯 = %@", "An = %@", "点亮 = %@", "Allumée = %@", "켜짐 = %@", "Encendido = %@",
      "Acceso = %@", "Bật = %@", "ติด = %@",
    ],
    "redetect": [
      "Detect again", "再検出", "Neu erkennen", "重新检测", "Redétecter", "다시 감지", "Detectar de nuevo",
      "Rileva di nuovo", "Phát hiện lại", "ตรวจหาอีกครั้ง",
    ],
    "sync_now": [
      "Sync current state", "現在状態へ同期", "Aktuellen Status synchronisieren", "同步当前状态",
      "Synchroniser l’état actuel", "현재 상태 동기화", "Sincronizar estado actual",
      "Sincronizza stato attuale", "Đồng bộ trạng thái hiện tại", "ซิงค์สถานะปัจจุบัน",
    ],
    "blink_test": [
      "10-blink test", "10回点滅テスト", "10-mal blinken", "闪烁 10 次测试", "Test de 10 clignotements",
      "10회 점멸 테스트", "Prueba de 10 parpadeos", "Test 10 lampeggi", "Kiểm tra nháy 10 lần",
      "ทดสอบกะพริบ 10 ครั้ง",
    ],
    "led_hint": [
      "The selected state lights the LED; the other turns it off. After the test, the previous state is restored.",
      "選んだ状態で点灯し、反対の状態で消灯します。点滅テスト後は開始前の状態へ戻します。",
      "Der gewählte Status schaltet die LED ein, der andere aus. Nach dem Test wird der vorherige Status wiederhergestellt.",
      "所选状态点亮 LED，另一状态熄灭。测试后恢复先前状态。",
      "L’état choisi allume la LED, l’autre l’éteint. Le test restaure ensuite l’état précédent.",
      "선택한 상태에서 LED가 켜지고 반대 상태에서 꺼집니다. 테스트 후 이전 상태로 복원됩니다.",
      "El estado elegido enciende el LED y el otro lo apaga. Tras la prueba se restaura el estado anterior.",
      "Lo stato scelto accende il LED, l’altro lo spegne. Dopo il test viene ripristinato lo stato precedente.",
      "Trạng thái đã chọn bật LED, trạng thái kia tắt. Sau kiểm tra, trạng thái trước đó được khôi phục.",
      "สถานะที่เลือกจะเปิดไฟ อีกสถานะจะปิด หลังทดสอบจะคืนค่าสถานะเดิม",
    ],
    "diagnostics_subtitle": [
      "Review feature and feedback status separately.", "機能状態とフィードバック状態を分けて確認します。",
      "Funktions- und Feedbackstatus getrennt prüfen.", "分别查看功能与反馈状态。",
      "Consultez séparément l’état des fonctions et du retour.", "기능 상태와 피드백 상태를 구분해 확인합니다.",
      "Revisa por separado el estado de las funciones y la respuesta.",
      "Controlla separatamente lo stato delle funzioni e del feedback.",
      "Xem riêng trạng thái chức năng và phản hồi.", "ตรวจสอบสถานะฟังก์ชันและการตอบกลับแยกกัน",
    ],
    "current": [
      "Current", "現在", "Aktuell", "当前", "Actuel", "현재", "Actual", "Attuale", "Hiện tại", "ปัจจุบัน",
    ],
    "feature_state": [
      "Feature state", "機能状態", "Funktionsstatus", "功能状态", "État de la fonction", "기능 상태",
      "Estado de función", "Stato funzione", "Trạng thái chức năng", "สถานะฟังก์ชัน",
    ],
    "app_state": [
      "App state", "アプリ状態", "App-Status", "应用状态", "État de l’app", "앱 상태", "Estado de la app",
      "Stato app", "Trạng thái ứng dụng", "สถานะแอป",
    ],
    "led_keyboards": [
      "LED-compatible keyboards", "LED対応キーボード", "LED-kompatible Tastaturen", "兼容 LED 的键盘",
      "Claviers LED compatibles", "LED 호환 키보드", "Teclados LED compatibles",
      "Tastiere LED compatibili", "Bàn phím LED tương thích", "แป้นพิมพ์ LED ที่รองรับ",
    ],
    "device_count": ["%d", "%d台", "%d", "%d 台", "%d", "%d대", "%d", "%d", "%d", "%d"],
    "recent_events": [
      "Recent events", "直近のイベント", "Letzte Ereignisse", "最近事件", "Événements récents", "최근 이벤트",
      "Eventos recientes", "Eventi recenti", "Sự kiện gần đây", "เหตุการณ์ล่าสุด",
    ],
    "no_events": [
      "No events yet.", "イベントはまだありません。", "Noch keine Ereignisse.", "暂无事件。",
      "Aucun événement pour le moment.", "아직 이벤트가 없습니다.", "Aún no hay eventos.", "Nessun evento.",
      "Chưa có sự kiện.", "ยังไม่มีเหตุการณ์",
    ],
    "not_selected": [
      "Not selected", "未選択", "Nicht ausgewählt", "未选择", "Non sélectionné", "선택 안 됨",
      "Sin seleccionar", "Non selezionato", "Chưa chọn", "ยังไม่ได้เลือก",
    ],
    "event_led_synchronized": [
      "synchronized", "同期", "synchronisiert", "已同步", "synchronisée", "동기화됨",
      "sincronizado", "sincronizzato", "đã đồng bộ", "ซิงค์แล้ว",
    ],
    "event_led_not_synchronized": [
      "not synchronized", "未同期", "nicht synchronisiert", "未同步", "non synchronisée", "동기화 안 됨",
      "no sincronizado", "non sincronizzato", "chưa đồng bộ", "ยังไม่ซิงค์",
    ],
    "event_toggled_led": [
      "Switched to %@ · LED %@", "%@へ切替 · LED %@", "Zu %@ gewechselt · LED %@",
      "已切换到 %@ · LED %@", "Passage à %@ · LED %@", "%@(으)로 전환 · LED %@",
      "Cambio a %@ · LED %@", "Passaggio a %@ · LED %@", "Đã chuyển sang %@ · LED %@",
      "สลับเป็น %@ · LED %@",
    ],
    "event_toggle_failed": [
      "Switch failed · %@", "切替失敗 · %@", "Umschalten fehlgeschlagen · %@",
      "切换失败 · %@", "Échec du changement · %@", "전환 실패 · %@", "Error al cambiar · %@",
      "Cambio non riuscito · %@", "Chuyển đổi thất bại · %@", "สลับไม่สำเร็จ · %@",
    ],
    "event_native_caps_shortcut": [
      "Native Caps Lock shortcut · %@", "標準Caps Lock退避 · %@", "Standard-Caps-Lock-Kürzel · %@",
      "原生 Caps Lock 快捷操作 · %@", "Raccourci Verr. Maj. native · %@", "기본 Caps Lock 단축 동작 · %@",
      "Atajo de Bloq Mayús nativo · %@", "Scorciatoia Blocco Maiusc nativo · %@",
      "Phím tắt Caps Lock gốc · %@", "ทางลัด Caps Lock มาตรฐาน · %@",
    ],
    "event_multitap_interval": [
      "Multi-tap interval · %@", "連打判定時間 · %@", "Mehrfach-Tipp-Intervall · %@",
      "连按判定时间 · %@", "Délai de frappes multiples · %@", "연속 탭 판정 시간 · %@",
      "Intervalo de pulsación múltiple · %@", "Intervallo tocco multiplo · %@",
      "Khoảng nhận nhiều lần nhấn · %@", "ช่วงเวลาตรวจจับการกดหลายครั้ง · %@",
    ],
    "event_mode_changed": [
      "Mode changed · %@ / %@", "モード変更 · %@ / %@", "Modus geändert · %@ / %@",
      "模式已更改 · %@ / %@", "Mode changé · %@ / %@", "모드 변경 · %@ / %@",
      "Modo cambiado · %@ / %@", "Modalità cambiata · %@ / %@", "Đã đổi chế độ · %@ / %@",
      "เปลี่ยนโหมดแล้ว · %@ / %@",
    ],
    "event_mode_change_failed": [
      "Mode change failed · %@", "モード変更失敗 · %@", "Moduswechsel fehlgeschlagen · %@",
      "模式更改失败 · %@", "Échec du changement de mode · %@", "모드 변경 실패 · %@",
      "Error al cambiar de modo · %@", "Cambio modalità non riuscito · %@",
      "Đổi chế độ thất bại · %@", "เปลี่ยนโหมดไม่สำเร็จ · %@",
    ],
    "event_permission_requested": [
      "Requested %@ permission", "%@の許可を要求", "%@-Berechtigung angefordert",
      "已请求 %@ 权限", "Autorisation %@ demandée", "%@ 권한 요청",
      "Permiso de %@ solicitado", "Autorizzazione %@ richiesta", "Đã yêu cầu quyền %@",
      "ขอสิทธิ์ %@ แล้ว",
    ],
    "event_input_monitoring_requested": [
      "Requested Input Monitoring for press-and-hold", "長押し用の入力監視権限を要求",
      "Eingabeüberwachung für Gedrückthalten angefordert", "已请求长按所需的输入监控权限",
      "Surveillance de l’entrée demandée pour l’appui long", "길게 누르기용 입력 모니터링 권한 요청",
      "Monitorización de entrada solicitada para pulsación larga",
      "Monitoraggio input richiesto per la pressione prolungata",
      "Đã yêu cầu Giám sát đầu vào cho thao tác nhấn giữ", "ขอสิทธิ์ตรวจสอบอินพุตสำหรับการกดค้างแล้ว",
    ],
    "event_automation_permission": [
      "Light / Dark automation permission · %@", "Light / Darkのオートメーション権限 · %@",
      "Light-/Dark-Automationsberechtigung · %@", "浅色/深色自动化权限 · %@",
      "Autorisation d’automatisation Clair / Sombre · %@", "라이트 / 다크 자동화 권한 · %@",
      "Permiso de automatización Claro / Oscuro · %@",
      "Autorizzazione automazione Chiaro / Scuro · %@",
      "Quyền tự động hóa Sáng / Tối · %@", "สิทธิ์ระบบอัตโนมัติสว่าง / มืด · %@",
    ],
    "event_shortcuts_detected": [
      "%@ shortcuts detected", "ショートカット %@件を検出", "%@ Kurzbefehle erkannt",
      "检测到 %@ 个快捷指令", "%@ raccourcis détectés", "단축어 %@개 감지",
      "%@ atajos detectados", "Rilevate %@ scorciatoie", "Đã phát hiện %@ phím tắt",
      "ตรวจพบคำสั่งลัด %@ รายการ",
    ],
    "event_shortcuts_read_failed": [
      "Failed to read shortcuts · %@", "ショートカット読取失敗 · %@",
      "Kurzbefehle konnten nicht gelesen werden · %@", "读取快捷指令失败 · %@",
      "Échec de lecture des raccourcis · %@", "단축어 읽기 실패 · %@",
      "Error al leer los atajos · %@", "Lettura scorciatoie non riuscita · %@",
      "Không đọc được phím tắt · %@", "อ่านคำสั่งลัดไม่สำเร็จ · %@",
    ],
    "event_shortcut_hold": [
      "Shortcut press-and-hold · %@", "ショートカット長押し · %@",
      "Kurzbefehl gedrückt halten · %@", "快捷指令长按 · %@", "Appui long du raccourci · %@",
      "단축어 길게 누르기 · %@", "Pulsación larga del atajo · %@",
      "Pressione prolungata scorciatoia · %@", "Nhấn giữ phím tắt · %@", "กดคำสั่งลัดค้าง · %@",
    ],
    "event_input_devices_detected": [
      "%@ input devices detected", "入力デバイス %@台を検出", "%@ Eingabegeräte erkannt",
      "检测到 %@ 个输入设备", "%@ périphériques d’entrée détectés", "입력 장치 %@대 감지",
      "%@ dispositivos de entrada detectados", "Rilevati %@ dispositivi di ingresso",
      "Đã phát hiện %@ thiết bị đầu vào", "ตรวจพบอุปกรณ์อินพุต %@ เครื่อง",
    ],
    "event_microphone_target": [
      "Mic / Mute target · %@", "Mic / Mute対象 · %@", "Mic-/Mute-Ziel · %@",
      "麦克风/静音目标 · %@", "Cible Mic / Muet · %@", "마이크 / 음소거 대상 · %@",
      "Destino Mic / Silencio · %@", "Destinazione Mic / Muto · %@",
      "Đích Mic / Tắt tiếng · %@", "เป้าหมายไมค์ / ปิดเสียง · %@",
    ],
    "event_monitoring_started": [
      "Caps Lock monitoring started", "Caps Lock監視を開始", "Caps-Lock-Überwachung gestartet",
      "Caps Lock 监控已启动", "Surveillance de Verr. Maj. démarrée", "Caps Lock 모니터링 시작",
      "Monitorización de Bloq Mayús iniciada", "Monitoraggio Blocco Maiusc avviato",
      "Đã bắt đầu giám sát Caps Lock", "เริ่มตรวจสอบ Caps Lock แล้ว",
    ],
    "event_monitoring_start_failed": [
      "Could not start Caps Lock monitoring", "Caps Lock監視を開始できません",
      "Caps-Lock-Überwachung konnte nicht gestartet werden", "无法启动 Caps Lock 监控",
      "Impossible de démarrer la surveillance de Verr. Maj.", "Caps Lock 모니터링을 시작할 수 없음",
      "No se pudo iniciar la monitorización de Bloq Mayús",
      "Impossibile avviare il monitoraggio di Blocco Maiusc",
      "Không thể bắt đầu giám sát Caps Lock", "ไม่สามารถเริ่มตรวจสอบ Caps Lock ได้",
    ],
    "event_monitoring_paused": [
      "Caps Lock monitoring paused", "Caps Lock監視を一時停止", "Caps-Lock-Überwachung pausiert",
      "Caps Lock 监控已暂停", "Surveillance de Verr. Maj. suspendue", "Caps Lock 모니터링 일시 정지",
      "Monitorización de Bloq Mayús en pausa", "Monitoraggio Blocco Maiusc in pausa",
      "Đã tạm dừng giám sát Caps Lock", "หยุดตรวจสอบ Caps Lock ชั่วคราว",
    ],
    "event_monitoring_resumed": [
      "Caps Lock monitoring resumed", "Caps Lock監視を再開", "Caps-Lock-Überwachung fortgesetzt",
      "Caps Lock 监控已恢复", "Surveillance de Verr. Maj. reprise", "Caps Lock 모니터링 재개",
      "Monitorización de Bloq Mayús reanudada", "Monitoraggio Blocco Maiusc ripreso",
      "Đã tiếp tục giám sát Caps Lock", "ตรวจสอบ Caps Lock ต่อแล้ว",
    ],
    "event_led_keyboards_detected": [
      "%@ LED-compatible keyboards detected", "LED対応キーボード %@台を検出",
      "%@ LED-kompatible Tastaturen erkannt", "检测到 %@ 个兼容 LED 的键盘",
      "%@ claviers LED compatibles détectés", "LED 호환 키보드 %@대 감지",
      "%@ teclados LED compatibles detectados", "Rilevate %@ tastiere LED compatibili",
      "Đã phát hiện %@ bàn phím LED tương thích", "ตรวจพบแป้นพิมพ์ LED ที่รองรับ %@ ตัว",
    ],
    "event_led_synced": [
      "LED synchronized with current state", "LEDを現在状態へ同期",
      "LED mit aktuellem Status synchronisiert", "LED 已与当前状态同步",
      "LED synchronisée avec l’état actuel", "LED를 현재 상태와 동기화",
      "LED sincronizado con el estado actual", "LED sincronizzato con lo stato attuale",
      "Đã đồng bộ LED với trạng thái hiện tại", "ซิงค์ LED กับสถานะปัจจุบันแล้ว",
    ],
    "event_led_sync_unconfirmed": [
      "Could not confirm LED synchronization", "LED同期を確認できません",
      "LED-Synchronisierung konnte nicht bestätigt werden", "无法确认 LED 同步",
      "Impossible de confirmer la synchronisation de la LED", "LED 동기화를 확인할 수 없음",
      "No se pudo confirmar la sincronización del LED",
      "Impossibile confermare la sincronizzazione LED",
      "Không thể xác nhận đồng bộ LED", "ไม่สามารถยืนยันการซิงค์ LED ได้",
    ],
    "event_led_sync_failed": [
      "LED synchronization failed · %@", "LED同期失敗 · %@", "LED-Synchronisierung fehlgeschlagen · %@",
      "LED 同步失败 · %@", "Échec de synchronisation de la LED · %@", "LED 동기화 실패 · %@",
      "Error de sincronización del LED · %@", "Sincronizzazione LED non riuscita · %@",
      "Đồng bộ LED thất bại · %@", "ซิงค์ LED ไม่สำเร็จ · %@",
    ],
    "event_blink_test_started": [
      "Started %@-blink LED test", "LED点滅テスト %@回を開始", "LED-Test mit %@ Blinksignalen gestartet",
      "已开始 LED 闪烁 %@ 次测试", "Test LED de %@ clignotements démarré", "LED %@회 점멸 테스트 시작",
      "Prueba LED de %@ parpadeos iniciada", "Avviato test LED di %@ lampeggi",
      "Đã bắt đầu kiểm tra LED nháy %@ lần", "เริ่มทดสอบ LED กะพริบ %@ ครั้ง",
    ],
    "event_blink_test_completed": [
      "LED blink test completed · Restored previous state", "LED点滅テスト完了 · 開始前の状態へ復元",
      "LED-Blinktest abgeschlossen · Vorheriger Status wiederhergestellt",
      "LED 闪烁测试完成 · 已恢复先前状态", "Test de clignotement LED terminé · État précédent restauré",
      "LED 점멸 테스트 완료 · 이전 상태로 복원", "Prueba de parpadeo LED completada · Estado anterior restaurado",
      "Test lampeggio LED completato · Stato precedente ripristinato",
      "Kiểm tra LED hoàn tất · Đã khôi phục trạng thái trước",
      "ทดสอบ LED เสร็จแล้ว · คืนค่าสถานะก่อนหน้า",
    ],
    "event_blink_test_failed": [
      "LED blink test failed · %@", "LED点滅テスト失敗 · %@", "LED-Blinktest fehlgeschlagen · %@",
      "LED 闪烁测试失败 · %@", "Échec du test de clignotement LED · %@", "LED 점멸 테스트 실패 · %@",
      "Error en la prueba de parpadeo LED · %@", "Test lampeggio LED non riuscito · %@",
      "Kiểm tra LED thất bại · %@", "ทดสอบ LED ไม่สำเร็จ · %@",
    ],
    "event_launch_at_login_enabled": [
      "Launch at login enabled", "ログイン時起動を有効化", "Start bei Anmeldung aktiviert",
      "已启用登录时启动", "Ouverture à la connexion activée", "로그인 시 실행 활성화",
      "Inicio al iniciar sesión activado", "Avvio al login attivato",
      "Đã bật khởi chạy khi đăng nhập", "เปิดการเริ่มเมื่อเข้าสู่ระบบแล้ว",
    ],
    "event_launch_at_login_disabled": [
      "Launch at login disabled", "ログイン時起動を無効化", "Start bei Anmeldung deaktiviert",
      "已停用登录时启动", "Ouverture à la connexion désactivée", "로그인 시 실행 비활성화",
      "Inicio al iniciar sesión desactivado", "Avvio al login disattivato",
      "Đã tắt khởi chạy khi đăng nhập", "ปิดการเริ่มเมื่อเข้าสู่ระบบแล้ว",
    ],
    "event_state_read": [
      "%@ state read · %@", "%@状態を読取 · %@", "%@-Status gelesen · %@",
      "已读取 %@ 状态 · %@", "État %@ lu · %@", "%@ 상태 읽음 · %@",
      "Estado de %@ leído · %@", "Stato %@ letto · %@", "Đã đọc trạng thái %@ · %@",
      "อ่านสถานะ %@ แล้ว · %@",
    ],
    "event_state_read_failed": [
      "Failed to read %@ state", "%@状態の読取失敗", "%@-Status konnte nicht gelesen werden",
      "读取 %@ 状态失败", "Échec de lecture de l’état %@", "%@ 상태 읽기 실패",
      "Error al leer el estado de %@", "Lettura stato %@ non riuscita",
      "Không đọc được trạng thái %@", "อ่านสถานะ %@ ไม่สำเร็จ",
    ],
    "event_hold_adjusted": [
      "Adjusted to %@ · Press-and-hold", "%@へ調整 · 長押し", "Auf %@ angepasst · Gedrückt halten",
      "已调整到 %@ · 长按", "Réglé sur %@ · Appui long", "%@(으)로 조정 · 길게 누르기",
      "Ajustado a %@ · Pulsación larga", "Regolato su %@ · Pressione prolungata",
      "Đã điều chỉnh thành %@ · Nhấn giữ", "ปรับเป็น %@ · กดค้าง",
    ],
    "event_hold_failed": [
      "Press-and-hold failed · %@", "長押し操作失敗 · %@", "Gedrückthalten fehlgeschlagen · %@",
      "长按操作失败 · %@", "Échec de l’appui long · %@", "길게 누르기 실패 · %@",
      "Error en la pulsación larga · %@", "Pressione prolungata non riuscita · %@",
      "Nhấn giữ thất bại · %@", "กดค้างไม่สำเร็จ · %@",
    ],
    "event_timer_completed": [
      "Timer finished", "タイマー終了", "Timer beendet", "计时器结束", "Minuteur terminé",
      "타이머 종료", "Temporizador finalizado", "Timer terminato", "Hẹn giờ kết thúc", "ตัวจับเวลาเสร็จสิ้น",
    ],
    "event_timer_led_failed": [
      "Timer LED blink failed · %@", "タイマーLED点滅失敗 · %@",
      "Timer-LED-Blinken fehlgeschlagen · %@", "计时器 LED 闪烁失败 · %@",
      "Échec du clignotement LED du minuteur · %@", "타이머 LED 점멸 실패 · %@",
      "Error de parpadeo LED del temporizador · %@", "Lampeggio LED del timer non riuscito · %@",
      "LED hẹn giờ nhấp nháy thất bại · %@", "ไฟ LED ตัวจับเวลากะพริบไม่สำเร็จ · %@",
    ],
    "event_shortcut_assignments_updated": [
      "Shortcut assignments updated", "ショートカット割り当てを更新",
      "Kurzbefehl-Zuweisungen aktualisiert", "快捷指令分配已更新",
      "Affectations des raccourcis mises à jour", "단축어 할당 업데이트",
      "Asignaciones de atajos actualizadas", "Assegnazioni scorciatoie aggiornate",
      "Đã cập nhật gán phím tắt", "อัปเดตการกำหนดคำสั่งลัดแล้ว",
    ],
    "event_native_caps_toggle_failed": [
      "Native Caps Lock toggle failed", "標準Caps Lock切替失敗",
      "Standard-Caps-Lock konnte nicht umgeschaltet werden", "原生 Caps Lock 切换失败",
      "Échec du basculement de Verr. Maj. native", "기본 Caps Lock 전환 실패",
      "Error al cambiar Bloq Mayús nativo", "Cambio Blocco Maiusc nativo non riuscito",
      "Chuyển Caps Lock gốc thất bại", "สลับ Caps Lock มาตรฐานไม่สำเร็จ",
    ],
    "event_native_caps_state": [
      "Native Caps Lock · %@", "標準Caps Lock · %@", "Standard-Caps-Lock · %@",
      "原生 Caps Lock · %@", "Verr. Maj. native · %@", "기본 Caps Lock · %@",
      "Bloq Mayús nativo · %@", "Blocco Maiusc nativo · %@", "Caps Lock gốc · %@",
      "Caps Lock มาตรฐาน · %@",
    ],
    "event_native_caps_state_mismatch": [
      "Native Caps Lock state mismatch · Expected %@", "標準Caps Lock状態不一致 · 期待 %@",
      "Standard-Caps-Lock-Status stimmt nicht überein · Erwartet %@",
      "原生 Caps Lock 状态不一致 · 预期 %@", "État de Verr. Maj. native incohérent · Attendu %@",
      "기본 Caps Lock 상태 불일치 · 예상 %@", "Estado de Bloq Mayús nativo no coincide · Se esperaba %@",
      "Stato Blocco Maiusc nativo non corrispondente · Previsto %@",
      "Trạng thái Caps Lock gốc không khớp · Dự kiến %@",
      "สถานะ Caps Lock มาตรฐานไม่ตรงกัน · คาดว่า %@",
    ],
    "permission_authorized": [
      "Allowed", "許可済み", "Erlaubt", "已允许", "Autorisé", "허용됨",
      "Permitido", "Consentito", "Đã cho phép", "อนุญาตแล้ว",
    ],
    "permission_not_determined": [
      "Not checked", "未確認", "Nicht geprüft", "未检查", "Non vérifié", "확인 안 됨",
      "Sin comprobar", "Non verificato", "Chưa kiểm tra", "ยังไม่ได้ตรวจสอบ",
    ],
    "permission_unavailable": [
      "Unavailable", "確認できません", "Nicht verfügbar", "不可用", "Indisponible", "사용할 수 없음",
      "No disponible", "Non disponibile", "Không khả dụng", "ไม่พร้อมใช้งาน",
    ],
    "target_input": [
      "Input device", "対象の入力デバイス", "Eingabegerät", "输入设备", "Périphérique d’entrée", "입력 장치",
      "Dispositivo de entrada", "Dispositivo di ingresso", "Thiết bị đầu vào", "อุปกรณ์อินพุต",
    ],
    "choose": [
      "Choose…", "選択してください", "Auswählen…", "请选择…", "Choisir…", "선택…", "Elegir…", "Scegli…", "Chọn…",
      "เลือก…",
    ],
    "current_default_suffix": [
      " (current default)", "（現在のデフォルト）", " (aktueller Standard)", "（当前默认）", " (par défaut actuel)",
      "(현재 기본값)", " (predeterminado actual)", " (predefinito attuale)", " (mặc định hiện tại)",
      " (ค่าเริ่มต้นปัจจุบัน)",
    ],
    "mute_control": [
      "Mute control", "ミュート制御", "Stummschaltung", "静音控制", "Contrôle du micro", "음소거 제어",
      "Control de silencio", "Controllo muto", "Điều khiển tắt tiếng", "การควบคุมปิดเสียง",
    ],
    "redetect_inputs": [
      "Detect input devices again", "入力デバイスを再検出", "Eingabegeräte neu erkennen", "重新检测输入设备",
      "Redétecter les entrées", "입력 장치 다시 감지", "Detectar entradas de nuevo",
      "Rileva di nuovo gli ingressi", "Phát hiện lại thiết bị đầu vào", "ตรวจหาอุปกรณ์อินพุตอีกครั้ง",
    ],
    "open_sound": [
      "Open Sound Settings", "サウンド設定を開く", "Toneinstellungen öffnen", "打开声音设置",
      "Ouvrir les réglages Son", "사운드 설정 열기", "Abrir ajustes de sonido", "Apri impostazioni audio",
      "Mở cài đặt Âm thanh", "เปิดการตั้งค่าเสียง",
    ],
    "automation_detail": [
      "Controls System Events to change the macOS appearance.", "System Eventsを操作してmacOSの外観を変更します。",
      "Steuert System Events, um das macOS-Erscheinungsbild zu ändern.", "通过“系统事件”更改 macOS 外观。",
      "Contrôle System Events pour modifier l’apparence de macOS.",
      "System Events를 제어해 macOS 화면 모드를 변경합니다.",
      "Controla System Events para cambiar la apariencia de macOS.",
      "Controlla System Events per cambiare l’aspetto di macOS.",
      "Điều khiển System Events để đổi giao diện macOS.", "ควบคุม System Events เพื่อเปลี่ยนลักษณะ macOS",
    ],
    "open_automation": [
      "Open Automation Settings", "Automation設定を開く", "Automationseinstellungen öffnen", "打开自动化设置",
      "Ouvrir les réglages Automatisation", "자동화 설정 열기", "Abrir ajustes de automatización",
      "Apri impostazioni Automazione", "Mở cài đặt Tự động hóa", "เปิดการตั้งค่าระบบอัตโนมัติ",
    ],
    "sleep_prevention_control": [
      "Sleep prevention", "スリープ抑止", "Ruhezustand-Sperre", "睡眠阻止", "Blocage de veille", "잠자기 방지",
      "Bloqueo de suspensión", "Prevenzione stop", "Ngăn chế độ ngủ", "ป้องกันการพักเครื่อง",
    ],
    "not_checked": [
      "Not checked", "未確認", "Nicht geprüft", "未检查", "Non vérifié", "확인 안 됨", "Sin comprobar",
      "Non controllato", "Chưa kiểm tra", "ยังไม่ตรวจสอบ",
    ],
    "check_failed": [
      "Check failed (%d)", "確認失敗 %d", "Prüfung fehlgeschlagen (%d)", "检查失败（%d）",
      "Échec de vérification (%d)", "확인 실패(%d)", "Error de comprobación (%d)",
      "Verifica non riuscita (%d)", "Kiểm tra thất bại (%d)", "ตรวจสอบล้มเหลว (%d)",
    ],
    "device_not_selected": [
      "No device selected", "デバイス未選択", "Kein Gerät gewählt", "未选择设备", "Aucun appareil choisi",
      "장치 미선택", "Ningún dispositivo elegido", "Nessun dispositivo scelto", "Chưa chọn thiết bị",
      "ยังไม่ได้เลือกอุปกรณ์",
    ],
    "unsupported": [
      "Unsupported", "非対応", "Nicht unterstützt", "不支持", "Non pris en charge", "지원 안 됨",
      "No compatible", "Non supportato", "Không hỗ trợ", "ไม่รองรับ",
    ],
    "mic_choose_detail": [
      "Explicitly select the physical microphone or input device to control.",
      "操作する物理マイクまたは入力デバイスを明示的に選択してください。",
      "Das zu steuernde physische Mikrofon oder Eingabegerät auswählen.", "请选择要控制的物理麦克风或输入设备。",
      "Sélectionnez le microphone physique ou l’entrée à contrôler.", "제어할 물리 마이크 또는 입력 장치를 선택하세요.",
      "Selecciona el micrófono físico o dispositivo que quieres controlar.",
      "Seleziona il microfono fisico o dispositivo da controllare.",
      "Chọn rõ micrô vật lý hoặc thiết bị đầu vào cần điều khiển.",
      "เลือกไมโครโฟนจริงหรืออุปกรณ์อินพุตที่จะควบคุม",
    ],
    "mic_supported_detail": [
      "%@ supports software mute.", "%@はソフトウェアミュートに対応しています。",
      "%@ unterstützt Software-Stummschaltung.", "%@ 支持软件静音。",
      "%@ prend en charge la coupure logicielle.", "%@은 소프트웨어 음소거를 지원합니다.",
      "%@ admite silencio por software.", "%@ supporta il silenziamento software.",
      "%@ hỗ trợ tắt tiếng bằng phần mềm.", "%@ รองรับการปิดเสียงด้วยซอฟต์แวร์",
    ],
    "mic_unsupported_detail": [
      "%@ does not support Core Audio mute control.", "%@はCore Audioのミュート制御に対応していません。",
      "%@ unterstützt die Core-Audio-Stummschaltung nicht.", "%@ 不支持 Core Audio 静音控制。",
      "%@ ne prend pas en charge la coupure Core Audio.", "%@은 Core Audio 음소거 제어를 지원하지 않습니다.",
      "%@ no admite el control de silencio de Core Audio.",
      "%@ non supporta il controllo muto di Core Audio.",
      "%@ không hỗ trợ điều khiển tắt tiếng Core Audio.", "%@ ไม่รองรับการควบคุมปิดเสียง Core Audio",
    ],
    "speaker_mute_mode": [
      "Speaker mute", "スピーカーのミュート", "Lautsprecher stummschalten", "扬声器静音",
      "Coupure des haut-parleurs", "스피커 음소거", "Silencio del altavoz", "Disattivazione altoparlanti",
      "Tắt tiếng loa", "ปิดเสียงลำโพง",
    ],
    "speaker_mute_summary": [
      "Toggle audio output between sound and mute.", "スピーカー出力を有効とミュートに切り替えます。",
      "Audioausgabe ein- oder stummschalten.", "在有声和静音之间切换音频输出。",
      "Active ou coupe la sortie audio.", "오디오 출력을 켜거나 음소거합니다.",
      "Activa o silencia la salida de audio.", "Attiva o disattiva l’uscita audio.",
      "Bật hoặc tắt tiếng đầu ra âm thanh.", "เปิดหรือปิดเสียงเอาต์พุต",
    ],
    "speaker_mute_note": [
      "Uses the current default audio output.", "現在のデフォルト出力を操作します。",
      "Verwendet die aktuelle Standardausgabe.", "操作当前默认音频输出。",
      "Utilise la sortie audio par défaut actuelle.", "현재 기본 오디오 출력을 사용합니다.",
      "Usa la salida de audio predeterminada actual.", "Usa l’uscita audio predefinita corrente.",
      "Sử dụng đầu ra âm thanh mặc định hiện tại.", "ใช้อุปกรณ์เสียงออกเริ่มต้นปัจจุบัน",
    ],
    "sound_on": [
      "Sound on", "サウンド ON", "Ton an", "声音开启", "Son activé", "사운드 켬", "Sonido activo",
      "Audio attivo", "Âm thanh bật", "เปิดเสียง",
    ],
    "speaker_muted": [
      "Speaker muted", "スピーカー ミュート", "Lautsprecher stumm", "扬声器已静音", "Haut-parleurs muets",
      "스피커 음소거", "Altavoz silenciado", "Altoparlanti muti", "Loa đã tắt tiếng", "ปิดเสียงลำโพง",
    ],
    "volume_mode": [
      "Volume controller", "音量コントローラー", "Lautstärkeregler", "音量控制器", "Contrôle du volume",
      "음량 컨트롤러", "Control de volumen", "Controllo volume", "Điều khiển âm lượng", "ตัวควบคุมระดับเสียง",
    ],
    "volume_summary": [
      "Tap repeatedly to raise volume by 5%; hold to lower it.", "連打で音量を5%ずつ上げ、長押しで5%ずつ下げます。",
      "Mehrfach tippen erhöht die Lautstärke um 5 %, Halten senkt sie.", "连续按下可将音量提高 5%，长按可降低音量。",
      "Appuyez plusieurs fois pour augmenter le volume de 5 % ; maintenez pour le baisser.",
      "연속으로 눌러 볼륨을 5%씩 올리고 길게 눌러 내립니다.",
      "Pulsa repetidamente para subir el volumen un 5 %; mantén pulsado para bajarlo.",
      "Premi ripetutamente per aumentare il volume del 5%; tieni premuto per diminuirlo.",
      "Nhấn liên tiếp để tăng âm lượng 5%; nhấn giữ để giảm.",
      "กดซ้ำเพื่อเพิ่มเสียงครั้งละ 5% และกดค้างเพื่อลดเสียง",
    ],
    "volume_note": [
      "Uses the current default audio output. Volume is clamped between 0% and 100%.",
      "現在のデフォルト出力を操作します。音量は0〜100%の範囲で止まります。",
      "Verwendet die Standardausgabe. Die Lautstärke bleibt zwischen 0 und 100 %.",
      "操作当前默认输出。音量限制在 0% 到 100% 之间。",
      "Utilise la sortie par défaut. Le volume reste compris entre 0 et 100 %.",
      "현재 기본 출력을 사용합니다. 볼륨은 0~100% 범위로 제한됩니다.",
      "Usa la salida predeterminada. El volumen se limita entre 0 % y 100 %.",
      "Usa l’uscita predefinita. Il volume resta tra 0% e 100%.",
      "Dùng đầu ra mặc định. Âm lượng được giới hạn từ 0% đến 100%.",
      "ใช้อุปกรณ์เสียงออกเริ่มต้น ระดับเสียงจำกัดอยู่ที่ 0% ถึง 100%",
    ],
    "volume_low": [
      "Low volume", "低音量", "Niedrige Lautstärke", "低音量", "Volume faible", "낮은 음량", "Volumen bajo",
      "Volume basso", "Âm lượng thấp", "เสียงเบา",
    ],
    "volume_high": [
      "High volume", "高音量", "Hohe Lautstärke", "高音量", "Volume élevé", "높은 음량", "Volumen alto",
      "Volume alto", "Âm lượng cao", "เสียงดัง",
    ],
    "volume_percent": [
      "Volume %d%%", "音量 %d%%", "Lautstärke %d%%", "音量 %d%%", "Volume %d%%", "음량 %d%%",
      "Volumen %d%%", "Volume %d%%", "Âm lượng %d%%", "ระดับเสียง %d%%",
    ],
    "muted_percent": [
      "Mute · 0%", "ミュート · 0%", "Stumm · 0 %", "静音 · 0%", "Muet · 0 %", "음소거 · 0%",
      "Silencio · 0 %", "Muto · 0%", "Tắt tiếng · 0%", "ปิดเสียง · 0%",
    ],
    "audio_output_mode": [
      "Audio output selector", "オーディオ出力先の切替", "Audioausgabe wählen", "音频输出选择",
      "Sélection de sortie audio", "오디오 출력 선택", "Selector de salida de audio",
      "Selettore uscita audio", "Chọn đầu ra âm thanh", "เลือกเอาต์พุตเสียง",
    ],
    "audio_output_summary": [
      "Cycle through currently available audio output devices.", "現在利用できるオーディオ出力先を順番に切り替えます。",
      "Zwischen verfügbaren Audioausgaben wechseln.", "循环切换当前可用的音频输出设备。",
      "Parcourt les sorties audio actuellement disponibles.", "현재 사용 가능한 오디오 출력 장치를 순환합니다.",
      "Recorre las salidas de audio disponibles.", "Scorre le uscite audio disponibili.",
      "Chuyển tuần tự các thiết bị đầu ra âm thanh hiện có.", "วนเลือกอุปกรณ์เสียงออกที่ใช้ได้",
    ],
    "audio_output_note": [
      "Disconnected devices are skipped automatically.", "接続されていない出力先は自動的に除外します。",
      "Nicht verbundene Geräte werden übersprungen.", "自动跳过未连接的设备。",
      "Les appareils déconnectés sont ignorés.", "연결되지 않은 장치는 자동으로 건너뜁니다.",
      "Los dispositivos desconectados se omiten.", "I dispositivi scollegati vengono ignorati.",
      "Tự động bỏ qua thiết bị đã ngắt kết nối.", "ข้ามอุปกรณ์ที่ไม่ได้เชื่อมต่อโดยอัตโนมัติ",
    ],
    "output_previous": [
      "Previous output", "前の出力先", "Vorherige Ausgabe", "上一个输出", "Sortie précédente", "이전 출력",
      "Salida anterior", "Uscita precedente", "Đầu ra trước", "เอาต์พุตก่อนหน้า",
    ],
    "output_next": [
      "Next output", "次の出力先", "Nächste Ausgabe", "下一个输出", "Sortie suivante", "다음 출력",
      "Salida siguiente", "Uscita successiva", "Đầu ra tiếp theo", "เอาต์พุตถัดไป",
    ],
    "unknown_output": [
      "Unknown output", "不明な出力先", "Unbekannte Ausgabe", "未知输出", "Sortie inconnue", "알 수 없는 출력",
      "Salida desconocida", "Uscita sconosciuta", "Đầu ra không xác định", "เอาต์พุตไม่ทราบ",
    ],
    "output_device_fallback": [
      "Output device %d", "出力デバイス %d", "Ausgabegerät %d", "输出设备 %d", "Sortie %d", "출력 장치 %d",
      "Dispositivo de salida %d", "Dispositivo di uscita %d", "Thiết bị đầu ra %d",
      "อุปกรณ์เสียงออก %d",
    ],
    "input_source_mode": [
      "Input source selector", "入力ソースの切替", "Eingabequelle wählen", "输入法选择",
      "Sélection de source de saisie", "입력 소스 선택", "Selector de fuente de entrada",
      "Selettore sorgente di input", "Chọn nguồn nhập", "เลือกแหล่งป้อนข้อมูล",
    ],
    "input_source_summary": [
      "Cycle through enabled keyboard input sources.", "有効なキーボード入力ソースを順番に切り替えます。",
      "Zwischen aktivierten Eingabequellen wechseln.", "循环切换已启用的键盘输入法。",
      "Parcourt les sources de saisie clavier activées.", "활성화된 키보드 입력 소스를 순환합니다.",
      "Recorre las fuentes de entrada de teclado activas.",
      "Scorre le sorgenti di input abilitate.", "Chuyển tuần tự các nguồn nhập bàn phím đã bật.",
      "วนเลือกแหล่งป้อนข้อมูลแป้นพิมพ์ที่เปิดอยู่",
    ],
    "input_source_note": [
      "Uses input sources enabled in macOS Keyboard Settings.", "macOSのキーボード設定で有効な入力ソースを使用します。",
      "Verwendet in macOS aktivierte Eingabequellen.", "使用 macOS 键盘设置中启用的输入法。",
      "Utilise les sources activées dans les réglages Clavier.",
      "macOS 키보드 설정에서 활성화한 입력 소스를 사용합니다.", "Usa las fuentes activadas en los ajustes de Teclado.",
      "Usa le sorgenti abilitate nelle impostazioni Tastiera.",
      "Dùng các nguồn đã bật trong cài đặt Bàn phím macOS.", "ใช้แหล่งป้อนข้อมูลที่เปิดในตั้งค่าแป้นพิมพ์ macOS",
    ],
    "source_previous": [
      "Previous source", "前の入力ソース", "Vorherige Quelle", "上一个输入法", "Source précédente", "이전 입력 소스",
      "Fuente anterior", "Sorgente precedente", "Nguồn trước", "แหล่งก่อนหน้า",
    ],
    "source_next": [
      "Next source", "次の入力ソース", "Nächste Quelle", "下一个输入法", "Source suivante", "다음 입력 소스",
      "Fuente siguiente", "Sorgente successiva", "Nguồn tiếp theo", "แหล่งถัดไป",
    ],
    "pomodoro_mode": [
      "Timer", "タイマー", "Timer", "计时器", "Minuteur", "타이머", "Temporizador", "Timer", "Hẹn giờ",
      "ตัวจับเวลา",
    ],
    "pomodoro_summary": [
      "Adjust the timer with repeated taps and a long press, then start or stop it with one tap.",
      "連打と長押しで時間を調整し、単押しで開始または停止します。",
      "Zeit mit Mehrfachtippen und Halten einstellen, mit einfachem Tippen starten oder stoppen.",
      "连续按下和长按可调整时间，单按可开始或停止。",
      "Réglez la durée par appuis répétés et appui long, puis démarrez ou arrêtez d’un appui.",
      "연속 누르기와 길게 누르기로 시간을 조절하고 한 번 눌러 시작하거나 정지합니다.",
      "Ajusta el tiempo con pulsaciones repetidas y una pulsación larga; inicia o detén con una pulsación.",
      "Regola il tempo con pressioni ripetute e pressione lunga; avvia o ferma con una pressione.",
      "Điều chỉnh thời gian bằng nhấn liên tiếp và nhấn giữ; nhấn một lần để bắt đầu hoặc dừng.",
      "ปรับเวลาด้วยการกดซ้ำและกดค้าง แล้วกดครั้งเดียวเพื่อเริ่มหรือหยุด",
    ],
    "pomodoro_note": [
      "The default is 3 minutes. While stopped, repeated taps add 1 minute and holding subtracts 1 minute. While running, hold to show the remaining time; the LED blinks faster as time runs out.",
      "初期値は3分です。停止中は連打で1分加算、長押しで1分減算します。計測中は長押ししている間だけ残り時間を表示し、終了が近づくほどLEDが速く点滅します。",
      "Standard sind 3 Minuten. Im Stoppzustand addiert Mehrfachtippen 1 Minute, Halten zieht 1 Minute ab. Während des Laufs zeigt Halten die Restzeit; die LED blinkt zum Ende hin schneller.",
      "默认 3 分钟。停止时连续按下增加 1 分钟，长按减少 1 分钟。计时中长按可显示剩余时间；越接近结束，LED 闪烁越快。",
      "La durée initiale est de 3 minutes. À l’arrêt, les appuis répétés ajoutent 1 minute et l’appui long en retire 1. En cours, maintenez pour voir le temps restant ; la LED accélère à l’approche de la fin.",
      "기본값은 3분입니다. 정지 중에는 연속 누르기로 1분 추가하고 길게 눌러 1분 줄입니다. 실행 중에는 길게 눌러 남은 시간을 표시하며 종료가 가까울수록 LED가 빠르게 깜박입니다.",
      "El valor inicial es 3 minutos. Detenido, las pulsaciones repetidas suman 1 minuto y una pulsación larga resta 1. En marcha, mantén para ver el tiempo restante; el LED parpadea más rápido al acercarse el final.",
      "Il valore iniziale è 3 minuti. Da fermo, pressioni ripetute aggiungono 1 minuto e una pressione lunga ne sottrae 1. In esecuzione, tieni premuto per vedere il tempo restante; il LED lampeggia più velocemente verso la fine.",
      "Mặc định là 3 phút. Khi dừng, nhấn liên tiếp tăng 1 phút và nhấn giữ giảm 1 phút. Khi chạy, nhấn giữ để xem thời gian còn lại; LED nhấp nháy nhanh hơn khi gần hết giờ.",
      "ค่าเริ่มต้นคือ 3 นาที เมื่อหยุด กดซ้ำเพื่อเพิ่ม 1 นาที และกดค้างเพื่อลด 1 นาที ขณะทำงานให้กดค้างเพื่อดูเวลาที่เหลือ และไฟ LED จะกะพริบเร็วขึ้นเมื่อใกล้หมดเวลา",
    ],
    "timer_paused": [
      "Timer paused", "タイマー停止中", "Timer pausiert", "计时器已暂停", "Minuteur en pause", "타이머 일시 정지",
      "Temporizador en pausa", "Timer in pausa", "Đã tạm dừng", "ตัวจับเวลาหยุด",
    ],
    "timer_running": [
      "Timer running", "タイマー実行中", "Timer läuft", "计时器运行中", "Minuteur actif", "타이머 실행 중",
      "Temporizador activo", "Timer attivo", "Đang chạy", "ตัวจับเวลากำลังทำงาน",
    ],
    "timer_completed": [
      "Timer complete", "タイマー完了", "Timer beendet", "计时完成", "Minuteur terminé", "타이머 완료",
      "Temporizador finalizado", "Timer completato", "Hẹn giờ hoàn tất", "ตัวจับเวลาเสร็จสิ้น",
    ],
    "profile_mode": [
      "Shortcuts", "ショートカット", "Kurzbefehle", "快捷指令", "Raccourcis", "단축어", "Atajos",
      "Comandi rapidi", "Phím tắt", "คำสั่งลัด",
    ],
    "profile_summary": [
      "Run different macOS Shortcuts for ON, OFF, repeated taps, and a long press.",
      "ON、OFF、連打、長押しにそれぞれmacOSショートカットを割り当てます。",
      "Verschiedene macOS-Kurzbefehle für EIN, AUS, Mehrfachtippen und Halten ausführen.",
      "为开启、关闭、连续按下和长按分别运行不同的 macOS 快捷指令。",
      "Exécute différents raccourcis macOS pour ON, OFF, les appuis répétés et l’appui long.",
      "ON, OFF, 연속 누르기와 길게 누르기에 각각 macOS 단축어를 실행합니다.",
      "Ejecuta distintos atajos de macOS para ON, OFF, pulsaciones repetidas y pulsación larga.",
      "Esegue comandi rapidi macOS diversi per ON, OFF, pressioni ripetute e pressione lunga.",
      "Chạy các phím tắt macOS khác nhau cho BẬT, TẮT, nhấn liên tiếp và nhấn giữ.",
      "เรียกใช้คำสั่งลัด macOS แยกกันสำหรับ ON, OFF, การกดซ้ำ และการกดค้าง",
    ],
    "profile_note": [
      "Choose the shortcuts for each gesture. ON and OFF alternate on a single press; repeated taps and a long press use their own assignments.",
      "各操作に使うショートカットを選択します。単押しはONとOFFを交互に実行し、連打と長押しは個別の割り当てを実行します。",
      "Kurzbefehle für jede Geste wählen. Einzeldruck wechselt EIN/AUS; Mehrfachtippen und Halten nutzen eigene Zuweisungen.",
      "为每种手势选择快捷指令。单按在开启和关闭之间交替；连续按下和长按使用各自的指令。",
      "Choisissez un raccourci par geste. L’appui simple alterne ON/OFF ; les appuis répétés et l’appui long ont leurs propres affectations.",
      "각 동작의 단축어를 선택합니다. 한 번 누르기는 ON/OFF를 번갈아 실행하고 연속 누르기와 길게 누르기는 개별 할당을 실행합니다.",
      "Elige los atajos para cada gesto. Una pulsación alterna ON/OFF; las pulsaciones repetidas y la larga usan asignaciones propias.",
      "Scegli i comandi per ogni gesto. La pressione singola alterna ON/OFF; pressioni ripetute e lunga usano assegnazioni proprie.",
      "Chọn phím tắt cho từng thao tác. Nhấn một lần luân phiên BẬT/TẮT; nhấn liên tiếp và nhấn giữ dùng thiết lập riêng.",
      "เลือกคำสั่งลัดสำหรับแต่ละท่าทาง กดครั้งเดียวสลับ ON/OFF ส่วนการกดซ้ำและกดค้างใช้คำสั่งที่กำหนดแยกกัน",
    ],
    "shortcut_on": ["ON", "ON", "EIN", "开启", "ON", "ON", "ON", "ON", "BẬT", "ON"],
    "shortcut_off": ["OFF", "OFF", "AUS", "关闭", "OFF", "OFF", "OFF", "OFF", "TẮT", "OFF"],
    "shortcut_on_assignment": [
      "ON shortcut", "ONのショートカット", "Kurzbefehl für EIN", "开启快捷指令", "Raccourci ON", "ON 단축어",
      "Atajo ON", "Comando ON", "Phím tắt BẬT", "คำสั่งลัด ON",
    ],
    "shortcut_off_assignment": [
      "OFF shortcut", "OFFのショートカット", "Kurzbefehl für AUS", "关闭快捷指令", "Raccourci OFF", "OFF 단축어",
      "Atajo OFF", "Comando OFF", "Phím tắt TẮT", "คำสั่งลัด OFF",
    ],
    "shortcut_multi_tap_assignment": [
      "Repeated-tap shortcut", "連打のショートカット", "Kurzbefehl für Mehrfachtippen", "连续按下快捷指令",
      "Raccourci pour appuis répétés", "연속 누르기 단축어", "Atajo de pulsaciones repetidas",
      "Comando per pressioni ripetute", "Phím tắt nhấn liên tiếp", "คำสั่งลัดการกดซ้ำ",
    ],
    "shortcut_hold_assignment": [
      "Long-press shortcut", "長押しのショートカット", "Kurzbefehl für Halten", "长按快捷指令",
      "Raccourci pour appui long", "길게 누르기 단축어", "Atajo de pulsación larga",
      "Comando per pressione lunga", "Phím tắt nhấn giữ", "คำสั่งลัดการกดค้าง",
    ],
    "shortcut_hold_behavior": [
      "Long-press behavior", "長押しの動作", "Verhalten beim Halten", "长按行为",
      "Comportement de l’appui long", "길게 누르기 동작", "Comportamiento de pulsación larga",
      "Comportamento pressione lunga", "Cách hoạt động khi nhấn giữ", "การทำงานเมื่อกดค้าง",
    ],
    "shortcut_hold_once": [
      "Run once", "1回だけ実行", "Einmal ausführen", "仅运行一次", "Exécuter une fois", "한 번만 실행",
      "Ejecutar una vez", "Esegui una volta", "Chạy một lần", "เรียกใช้ครั้งเดียว",
    ],
    "shortcut_hold_continuous": [
      "Repeat while held", "押している間繰り返す", "Beim Halten wiederholen", "按住时重复运行",
      "Répéter pendant l’appui", "누르는 동안 반복", "Repetir mientras se mantiene",
      "Ripeti durante la pressione", "Lặp lại khi đang giữ", "ทำซ้ำขณะกดค้าง",
    ],
    "shortcut_not_assigned": [
      "No shortcut is assigned to this gesture.", "この操作にショートカットが割り当てられていません。",
      "Dieser Geste ist kein Kurzbefehl zugewiesen.", "此手势尚未分配快捷指令。",
      "Aucun raccourci n’est affecté à ce geste.", "이 동작에 단축어가 지정되지 않았습니다.",
      "No hay ningún atajo asignado a este gesto.", "Nessun comando è assegnato a questo gesto.",
      "Chưa gán phím tắt cho thao tác này.", "ยังไม่ได้กำหนดคำสั่งลัดให้ท่าทางนี้",
    ],
    "refresh_shortcuts": [
      "Reload shortcuts", "ショートカットを再読込", "Kurzbefehle neu laden", "重新载入快捷指令",
      "Recharger les raccourcis", "단축어 다시 불러오기", "Recargar atajos", "Ricarica comandi",
      "Tải lại phím tắt", "โหลดคำสั่งลัดใหม่",
    ],
    "open_shortcuts": [
      "Open Shortcuts", "ショートカットを開く", "Kurzbefehle öffnen", "打开快捷指令", "Ouvrir Raccourcis", "단축어 열기",
      "Abrir Atajos", "Apri Comandi Rapidi", "Mở Phím tắt", "เปิดคำสั่งลัด",
    ],
    "setup_required": [
      "Setup required", "設定が必要", "Einrichtung erforderlich", "需要设置", "Configuration requise",
      "설정 필요", "Configuración necesaria", "Configurazione richiesta", "Cần thiết lập", "ต้องตั้งค่า",
    ],
    "input_monitoring": [
      "Input Monitoring", "入力監視", "Eingabeüberwachung", "输入监控", "Surveillance de l’entrée",
      "입력 모니터링", "Supervisión de entrada", "Monitoraggio input", "Giám sát đầu vào",
      "การตรวจสอบอินพุต",
    ],
    "input_monitoring_hold_detail": [
      "Required only for reliable long-press detection. Without it, the mode safely falls back to taps.",
      "確実な長押し判定にだけ必要です。未許可の場合は単押し・連打へ安全に縮退します。",
      "Nur für zuverlässiges Halten erforderlich; sonst sichere Rückkehr zu Tippen.",
      "仅可靠检测长按时需要；未授权时安全回退到点击。",
      "Requis uniquement pour l’appui long fiable ; sinon retour sûr aux appuis.",
      "안정적인 길게 누르기에만 필요하며 미허용 시 탭으로 안전하게 전환됩니다.",
      "Solo se requiere para una pulsación larga fiable; sin permiso usa pulsaciones.",
      "Serve solo per rilevare bene la pressione lunga; senza torna ai tocchi.",
      "Chỉ cần để nhận diện nhấn giữ; nếu chưa cấp quyền sẽ dùng thao tác nhấn.",
      "จำเป็นเฉพาะการตรวจจับกดค้าง หากไม่อนุญาตจะใช้การกดแทนอย่างปลอดภัย",
    ],
    "open_input_monitoring": [
      "Open Input Monitoring", "入力監視設定を開く", "Eingabeüberwachung öffnen", "打开输入监控",
      "Ouvrir Surveillance de l’entrée", "입력 모니터링 열기", "Abrir supervisión de entrada",
      "Apri monitoraggio input", "Mở Giám sát đầu vào", "เปิดการตรวจสอบอินพุต",
    ],
    "led_automatic_pattern": [
      "LED feedback is managed automatically for this mode.", "このモードでは状態に合わせてLED表示を自動制御します。",
      "Das LED-Feedback wird für diesen Modus automatisch gesteuert.", "此模式会根据状态自动控制 LED。",
      "Le retour LED est géré automatiquement pour ce mode.", "이 모드에서는 상태에 따라 LED 표시를 자동 제어합니다.",
      "El LED se gestiona automáticamente para este modo.",
      "Il LED viene gestito automaticamente per questa modalità.",
      "LED được điều khiển tự động theo trạng thái của chế độ này.",
      "โหมดนี้ควบคุมไฟ LED ตามสถานะโดยอัตโนมัติ",
    ],
  ]
}

extension Array {
  fileprivate subscript(safe index: Index) -> Element? {
    indices.contains(index) ? self[index] : nil
  }
}
