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

/// Showing the password swaps the hidden field for a readable one, which must keep the text.
@Test @MainActor func aShownPasswordKeepsItsTextAndIsHiddenWhenThePanelReopens() async throws {
  _ = NSApplication.shared
  let model = PanelModel()
  let window = NSWindow(contentViewController: NSHostingController(rootView: PanelView(model: model)))
  func fields(in view: NSView) -> [NSTextField] {
    [view as? NSTextField].compactMap { $0 } + view.subviews.flatMap(fields)
  }
  func expectPassword(hidden: Bool) async throws {
    window.layoutIfNeeded()
    try await Task.sleep(for: .milliseconds(100))
    let field = try #require(fields(in: window.contentView!).last { $0.isEditable })
    #expect(field is NSSecureTextField == hidden)
    #expect(field.stringValue == "secret ")
  }
  model.edit(nil)
  model.form?.password = "secret "
  try await expectPassword(hidden: true)
  model.form?.showsPassword = true
  try await expectPassword(hidden: false)
  model.panelWillOpen()
  try await expectPassword(hidden: true)
}
