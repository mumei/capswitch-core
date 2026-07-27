import AppKit
import SwiftUI

// Hallmark · component: HUD · genre: modern-minimal · theme: Cobalt
// critique: P5 H5 E5 S5 R5 V4 · contrast: pass
@MainActor
final class HUDController {
  private var panel: NSPanel?
  private var dismissTask: Task<Void, Never>?
  private var persistentHostingController: NSHostingController<ModePresentationHUDView>?
  private var transientHostingController: NSHostingController<ModePresentationHUDView>?

  func show(
    mode: ModeDescriptor,
    state: ToggleState,
    ledIsOn: Bool,
    duration: TimeInterval,
    position: HUDPosition,
    edgeInset: Double
  ) {
    let content = HUDView(mode: mode, state: state, ledIsOn: ledIsOn)
    present(
      content,
      duration: duration,
      position: position,
      edgeInset: edgeInset
    )
  }

  func showPersistent(
    presentation: ModePresentation,
    position: HUDPosition,
    edgeInset: Double
  ) {
    if let hosting = persistentHostingController,
      updateVisible(
        hosting,
        presentation: presentation,
        duration: nil,
        position: position,
        edgeInset: edgeInset
      )
    {
      return
    }

    let content = ModePresentationHUDView(presentation: presentation)
    let hosting = NSHostingController(rootView: content)
    persistentHostingController = hosting
    present(
      hosting,
      duration: nil,
      position: position,
      edgeInset: edgeInset
    )
  }

  func updatePersistent(
    presentation: ModePresentation,
    position: HUDPosition,
    edgeInset: Double
  ) {
    showPersistent(
      presentation: presentation,
      position: position,
      edgeInset: edgeInset
    )
  }

  func dismiss() {
    dismissTask?.cancel()
    dismissTask = nil
    panel?.orderOut(nil)
  }

  func dismissPersistent() {
    guard let hosting = persistentHostingController,
      panel?.contentViewController === hosting
    else {
      return
    }
    dismiss()
  }

  func show(
    presentation: ModePresentation,
    duration: TimeInterval,
    position: HUDPosition,
    edgeInset: Double
  ) {
    if let hosting = transientHostingController,
      updateVisible(
        hosting,
        presentation: presentation,
        duration: duration,
        position: position,
        edgeInset: edgeInset
      )
    {
      return
    }

    let content = ModePresentationHUDView(presentation: presentation)
    let hosting = NSHostingController(rootView: content)
    transientHostingController = hosting
    present(
      hosting,
      duration: duration,
      position: position,
      edgeInset: edgeInset
    )
  }

  func showCapsLock(
    enabled: Bool,
    duration: TimeInterval,
    position: HUDPosition,
    edgeInset: Double
  ) {
    let content = NativeCapsLockHUDView(enabled: enabled)
    present(
      content,
      duration: duration,
      position: position,
      edgeInset: edgeInset
    )
  }

  private func present<Content: View>(
    _ content: Content,
    duration: TimeInterval?,
    position: HUDPosition,
    edgeInset: Double
  ) {
    let hosting = NSHostingController(rootView: content)
    present(
      hosting,
      duration: duration,
      position: position,
      edgeInset: edgeInset
    )
  }

  private func present(
    _ hosting: NSViewController,
    duration: TimeInterval?,
    position: HUDPosition,
    edgeInset: Double
  ) {
    dismissTask?.cancel()
    let size = NSSize(width: 280, height: 88)

    let panel = self.panel ?? makePanel(size: size)
    panel.contentViewController = hosting
    panel.setContentSize(size)
    positionPanel(panel, at: position, edgeInset: CGFloat(edgeInset))
    panel.alphaValue = 0
    panel.orderFrontRegardless()

    NSAnimationContext.runAnimationGroup { context in
      context.duration = 0.12
      context.timingFunction = CAMediaTimingFunction(name: .easeOut)
      panel.animator().alphaValue = 1
    }

    self.panel = panel
    scheduleDismiss(duration, for: panel)
  }

  private func updateVisible(
    _ hosting: NSHostingController<ModePresentationHUDView>,
    presentation: ModePresentation,
    duration: TimeInterval?,
    position: HUDPosition,
    edgeInset: Double
  ) -> Bool {
    guard let panel,
      panel.isVisible,
      panel.contentViewController === hosting
    else {
      return false
    }

    dismissTask?.cancel()
    hosting.rootView = ModePresentationHUDView(
      presentation: presentation
    )
    positionPanel(
      panel,
      at: position,
      edgeInset: CGFloat(edgeInset)
    )
    scheduleDismiss(duration, for: panel)
    return true
  }

  private func scheduleDismiss(
    _ duration: TimeInterval?,
    for panel: NSPanel
  ) {
    guard let duration else {
      dismissTask = nil
      return
    }
    dismissTask = Task { [weak self, weak panel] in
      try? await Task.sleep(for: .seconds(duration))
      guard !Task.isCancelled, let panel else { return }
      NSAnimationContext.runAnimationGroup(
        { context in
          context.duration = 0.16
          context.timingFunction = CAMediaTimingFunction(name: .easeIn)
          panel.animator().alphaValue = 0
        },
        completionHandler: {
          panel.orderOut(nil)
        })
      self?.dismissTask = nil
    }
  }

  private func makePanel(size: NSSize) -> NSPanel {
    let panel = NSPanel(
      contentRect: NSRect(origin: .zero, size: size),
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false
    )
    panel.level = .statusBar
    panel.collectionBehavior = [
      .canJoinAllSpaces,
      .fullScreenAuxiliary,
      .transient,
      .ignoresCycle,
    ]
    panel.isOpaque = false
    panel.backgroundColor = .clear
    panel.hasShadow = true
    panel.ignoresMouseEvents = true
    panel.hidesOnDeactivate = false
    return panel
  }

  private func positionPanel(
    _ panel: NSPanel,
    at position: HUDPosition,
    edgeInset: CGFloat
  ) {
    let screen =
      NSScreen.screens.first {
        $0.frame.contains(NSEvent.mouseLocation)
      } ?? NSScreen.main
    guard let visibleFrame = screen?.visibleFrame else { return }

    let left = visibleFrame.minX + edgeInset
    let centerX = visibleFrame.midX - panel.frame.width / 2
    let right = visibleFrame.maxX - panel.frame.width - edgeInset
    let bottom = visibleFrame.minY + edgeInset
    let centerY = visibleFrame.midY - panel.frame.height / 2
    let top = visibleFrame.maxY - panel.frame.height - edgeInset

    let origin: NSPoint
    switch position {
    case .topRight:
      origin = NSPoint(x: right, y: top)
    case .topCenter:
      origin = NSPoint(x: centerX, y: top)
    case .topLeft:
      origin = NSPoint(x: left, y: top)
    case .bottomRight:
      origin = NSPoint(x: right, y: bottom)
    case .bottomCenter:
      origin = NSPoint(x: centerX, y: bottom)
    case .bottomLeft:
      origin = NSPoint(x: left, y: bottom)
    case .center:
      origin = NSPoint(x: centerX, y: centerY)
    }
    panel.setFrameOrigin(origin)
  }
}

private struct NativeCapsLockHUDView: View {
  let enabled: Bool

  var body: some View {
    HStack(spacing: 12) {
      ZStack {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
          .fill(.white.opacity(0.12))
          .frame(width: 48, height: 48)
        Image(systemName: "capslock.fill")
          .font(.system(size: 22, weight: .semibold))
      }

      Text("Caps Lock \(enabled ? "ON" : "OFF")")
        .font(.system(size: 23, weight: .semibold, design: .rounded))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .layoutPriority(1)
      Spacer(minLength: 0)
    }
    .padding(.horizontal, 16)
    .frame(width: 280, height: 88)
    .background(
      .black.opacity(0.88),
      in: RoundedRectangle(
        cornerRadius: 20,
        style: .continuous
      )
    )
    .overlay {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .stroke(.white.opacity(0.12), lineWidth: 1)
    }
  }
}

private struct HUDView: View {
  let mode: ModeDescriptor
  let state: ToggleState
  let ledIsOn: Bool

  var body: some View {
    HStack(spacing: 12) {
      ZStack {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
          .fill(.white.opacity(0.12))
          .frame(width: 48, height: 48)
        Image(systemName: mode.hudSymbol(for: state))
          .font(.system(size: 22, weight: .semibold))
      }

      Text(mode.hudTitle(for: state))
        .font(.system(size: 23, weight: .semibold, design: .rounded))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.75)
        .layoutPriority(1)
      Spacer(minLength: 0)
      Circle()
        .fill(ledIsOn ? Color.green : Color.white.opacity(0.18))
        .frame(width: 9, height: 9)
        .shadow(
          color: ledIsOn ? .green.opacity(0.7) : .clear,
          radius: 6
        )
    }
    .padding(.horizontal, 16)
    .frame(width: 280, height: 88)
    .background(
      .black.opacity(0.88),
      in: RoundedRectangle(
        cornerRadius: 20,
        style: .continuous
      )
    )
    .overlay {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .stroke(.white.opacity(0.12), lineWidth: 1)
    }
  }
}

private struct ModePresentationHUDView: View {
  let presentation: ModePresentation

  var body: some View {
    HStack(spacing: 12) {
      ZStack {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
          .fill(.white.opacity(0.12))
          .frame(width: 48, height: 48)
        Image(systemName: presentation.symbol)
          .font(.system(size: 22, weight: .semibold))
      }
      Text(presentation.title)
        .font(.system(size: 23, weight: .semibold, design: .rounded))
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.65)
        .layoutPriority(1)
      Spacer(minLength: 0)
      Circle()
        .fill(
          presentation.ledIsOn
            ? Color.green
            : Color.white.opacity(0.18)
        )
        .frame(width: 9, height: 9)
    }
    .padding(.horizontal, 16)
    .frame(width: 280, height: 88)
    .background(
      .black.opacity(0.88),
      in: RoundedRectangle(
        cornerRadius: 20,
        style: .continuous
      )
    )
    .overlay {
      RoundedRectangle(cornerRadius: 20, style: .continuous)
        .stroke(.white.opacity(0.12), lineWidth: 1)
    }
  }
}
