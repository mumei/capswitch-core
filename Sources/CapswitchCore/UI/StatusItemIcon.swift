import AppKit

enum StatusItemIcon {
  static func make() -> NSImage {
    let image = NSImage(
      size: NSSize(width: 18, height: 18),
      flipped: false
    ) { _ in
      NSColor.black.setStroke()
      NSColor.black.setFill()

      let keycap = NSBezierPath(
        roundedRect: NSRect(x: 1.8, y: 1.8, width: 14.4, height: 14.4),
        xRadius: 3.2,
        yRadius: 3.2
      )
      keycap.lineWidth = 1.45
      keycap.stroke()

      drawSwitchLine(y: 10.4, knobX: 6.0)
      drawSwitchLine(y: 6.4, knobX: 12.0)

      NSBezierPath(
        ovalIn: NSRect(x: 12.4, y: 12.4, width: 2.0, height: 2.0)
      ).fill()
      return true
    }
    image.isTemplate = true
    image.accessibilityDescription = "Capswitch"
    return image
  }

  private static func drawSwitchLine(y: CGFloat, knobX: CGFloat) {
    let line = NSBezierPath()
    line.move(to: NSPoint(x: 5.2, y: y))
    line.line(to: NSPoint(x: 12.8, y: y))
    line.lineWidth = 1.35
    line.lineCapStyle = .round
    line.stroke()

    NSBezierPath(
      ovalIn: NSRect(
        x: knobX - 1.55,
        y: y - 1.55,
        width: 3.1,
        height: 3.1
      )
    ).fill()
  }
}
