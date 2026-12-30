import AppKit
import SvrnasCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
  private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  private let popover = NSPopover()
  private let model = PanelModel()
  /// The same list as the top bar panel, opened from the Dock icon.
  private lazy var window: NSWindow = {
    let window = NSWindow(contentViewController: hostedPanel())
    window.title = "Svrnas"
    window.styleMask = [.titled, .closable, .miniaturizable]
    window.isReleasedWhenClosed = false
    window.center()
    return window
  }()

  func applicationDidFinishLaunching(_ notification: Notification) {
    item.button?.image = topBarIcon()
    item.button?.setAccessibilityLabel("Svrnas servers")
    item.button?.target = self
    item.button?.action = #selector(toggle)

    model.closePanel = { [popover] in popover.performClose(nil) }
    model.showPanel = { [weak self] in self?.showAfterError() }
    model.placementChanged = { [weak self] in self?.placementChanged() }
    model.chooseKey = { [weak self] in self?.chooseKey() }

    popover.contentViewController = hostedPanel()
    popover.behavior = .transient
    popover.animates = false
    NSApp.mainMenu = mainMenu()
    item.isVisible = model.placement.inTopBar
    if model.placement.inDock { NSApp.setActivationPolicy(.regular) }
    if !model.placement.inTopBar { showWindow() }
  }

  // Clicking the Dock icon opens the window; without one, opening the app again shows the panel.
  func applicationShouldHandleReopen(_ app: NSApplication, hasVisibleWindows: Bool) -> Bool {
    model.placement.inDock ? showWindow() : show()
    return false
  }

  @objc private func toggle() {
    popover.isShown ? popover.performClose(nil) : show()
  }

  private func show() {
    guard let button = item.button, !popover.isShown else { return }
    model.panelWillOpen()
    NSApp.activate(ignoringOtherApps: true)
    popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
    popover.contentViewController?.view.window?.makeKey()
  }

  private func hostedPanel() -> NSViewController {
    let content = NSHostingController(rootView: PanelView(model: model))
    content.sizingOptions = .preferredContentSize
    return content
  }

  private func topBarIcon() -> NSImage? {
    let renderer = ImageRenderer(content: Mascot(isGlyph: true).frame(width: 18, height: 18))
    renderer.scale = 2
    let icon = renderer.nsImage
    icon?.isTemplate = true
    return icon
  }

  private func showWindow() {
    model.panelWillOpen()
    NSApp.activate(ignoringOtherApps: true)
    window.makeKeyAndOrderFront(nil)
  }

  private func showAfterError() {
    if model.placement.inDock && window.isVisible {
      window.makeKeyAndOrderFront(nil)
    } else {
      model.placement.inTopBar ? show() : showWindow()
    }
  }

  private func placementChanged() {
    popover.performClose(nil)
    item.isVisible = model.placement.inTopBar
    if model.placement.inDock {
      NSApp.setActivationPolicy(.regular)
      showWindow()
    } else {
      window.close()
      NSApp.setActivationPolicy(.accessory)
    }
  }

  @objc private func showAbout() {
    model.showingAbout = true
    if !popover.isShown { model.placement.inDock ? showWindow() : show() }
  }

  private func chooseKey() -> String? {
    let picker = NSOpenPanel()
    picker.directoryURL = .homeDirectory.appending(path: ".ssh")
    picker.showsHiddenFiles = true
    picker.prompt = "Use Key"
    popover.behavior = .applicationDefined
    defer { popover.behavior = .transient }
    return picker.runModal() == .OK ? picker.url?.path : nil
  }

  // Without a menu, Command-V and the other editing shortcuts do nothing in text fields.
  private func mainMenu() -> NSMenu {
    let edit = NSMenu(title: "Edit")
    edit.addItem(withTitle: "Undo", action: Selector(("undo:")), keyEquivalent: "z")
    edit.addItem(withTitle: "Cut", action: #selector(NSText.cut), keyEquivalent: "x")
    edit.addItem(withTitle: "Copy", action: #selector(NSText.copy(_:)), keyEquivalent: "c")
    edit.addItem(withTitle: "Paste", action: #selector(NSText.paste), keyEquivalent: "v")
    edit.addItem(withTitle: "Select All", action: #selector(NSText.selectAll), keyEquivalent: "a")
    let app = NSMenu()
    app.addItem(withTitle: "About Svrnas", action: #selector(showAbout), keyEquivalent: "")
      .target = self
    app.addItem(.separator())
    app.addItem(
      withTitle: "Close Window", action: #selector(NSWindow.performClose), keyEquivalent: "w")
    app.addItem(
      withTitle: "Quit Svrnas", action: #selector(NSApplication.terminate), keyEquivalent: "q")
    let main = NSMenu()
    for menu in [app, edit] {
      let holder = NSMenuItem()
      holder.submenu = menu
      main.addItem(holder)
    }
    return main
  }
}
