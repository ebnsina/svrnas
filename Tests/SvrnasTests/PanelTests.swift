import AppKit
import SwiftUI
import Testing

@testable import Svrnas

/// Saving or canceling the form used to quit the app, taking its icon out of the top bar.
@Test(arguments: [(false, false), (true, false), (true, true)])
@MainActor func closingTheFormKeepsTheAppRunning(usesKey: Bool, pastesKey: Bool) async throws {
  _ = NSApplication.shared
  let model = PanelModel()
  let window = NSWindow(contentViewController: NSHostingController(rootView: PanelView(model: model)))
  let redraw = {
    window.layoutIfNeeded()
    window.displayIfNeeded()
    try await Task.sleep(for: .milliseconds(30))
  }
  for _ in 1...3 {
    model.edit(nil)
    model.form?.usesKey = usesKey
    model.form?.pastesKey = pastesKey
    try await redraw()
    model.form?.keyText = "text"
    model.form?.address = "blog.example.com"
    model.closeForm()
    try await redraw()
    #expect(model.form == nil)
  }
}

/// The link swaps the hidden field for a readable one, which must keep the text.
@Test @MainActor func showingAndHidingThePasswordKeepsTheText() async throws {
  _ = NSApplication.shared
  let model = PanelModel()
  let window = NSWindow(contentViewController: NSHostingController(rootView: PanelView(model: model)))
  // Clicks only work in a window that is open, so it opens outside the screen and behind the others.
  window.styleMask = [.borderless]
  window.setFrameOrigin(NSPoint(x: -6000, y: -6000))
  window.orderBack(nil)
  defer { window.orderOut(nil) }
  model.edit(nil)
  model.form?.password = "secret "

  func fields(in view: NSView) -> [NSTextField] {
    [view as? NSTextField].compactMap { $0 } + view.subviews.flatMap(fields)
  }
  func passwordField() async throws -> NSTextField {
    try await Task.sleep(for: .milliseconds(300))
    window.layoutIfNeeded()
    return try #require(fields(in: window.contentView!).last { $0.isEditable })
  }
  for hidden in [true, false] {
    let field = try await passwordField()
    #expect(field is NSSecureTextField == hidden)
    let box = field.convert(field.bounds, to: nil)
    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
      window.sendEvent(
        try #require(
          NSEvent.mouseEvent(
            with: type, location: NSPoint(x: box.maxX - 25, y: box.maxY + 12), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
      try await Task.sleep(for: .milliseconds(50))
    }
    let swapped = try await passwordField()
    #expect(swapped is NSSecureTextField != hidden)
    #expect(swapped.stringValue == "secret ")
  }
}
