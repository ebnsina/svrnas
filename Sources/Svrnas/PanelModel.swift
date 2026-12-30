import Observation
import SvrnasCore
import SwiftUI

@MainActor @Observable
final class PanelModel {
  let store = ServerStore()
  var query = "" { didSet { selection = 0 } }
  var selection = 0
  /// The add or edit form; nil shows the list. Kept when the panel closes, so copying a password elsewhere loses nothing.
  var form: ServerForm?
  var showingAbout = false
  var placement = Placement.saved() {
    didSet {
      placement.save()
      placementChanged()
    }
  }
  var error: String?
  private(set) var connecting: Server.ID?
  private(set) var openCount = 0

  @ObservationIgnored var closePanel: () -> Void = {}
  @ObservationIgnored var showPanel: () -> Void = {}
  @ObservationIgnored var placementChanged: () -> Void = {}
  @ObservationIgnored var chooseKey: () -> String? = { nil }

  var results: [Server] { store.servers.filter { $0.matches(query) } }

  /// The Rex block last used for each server, kept across restarts of the app.
  private var openTabs: [Server.ID: String] {
    get {
      let saved = UserDefaults.standard.dictionary(forKey: "openTabs") as? [String: String] ?? [:]
      return Dictionary(uniqueKeysWithValues: saved.compactMap { id, block in
        UUID(uuidString: id).map { ($0, block) }
      })
    }
    set {
      let saved = Dictionary(uniqueKeysWithValues: newValue.map { ($0.uuidString, $1) })
      UserDefaults.standard.set(saved, forKey: "openTabs")
    }
  }

  func panelWillOpen() {
    openCount += 1
    if form == nil { query = "" }
    // The form is kept while the panel is closed, but someone else may be looking when it opens again.
    form?.showsPassword = false
  }

  func moveSelection(by step: Int) {
    selection = min(max(selection + step, 0), max(results.count - 1, 0))
  }

  func connectSelected() {
    if results.indices.contains(selection) { connect(results[selection]) }
  }

  func connect(_ server: Server) {
    guard connecting == nil else { return }
    connecting = server.id
    error = nil
    Task {
      do {
        guard let program = Bundle.main.executablePath else {
          throw UserError("Svrnas can't find its own files. Install it again.")
        }
        let tab = try await Rex.tab(for: server, known: openTabs[server.id], program: program)
        openTabs[server.id] = tab.block
        try await Rex.show(tab, name: server.name)
        closePanel()
      } catch {
        self.error = error.localizedDescription
        showPanel()
      }
      connecting = nil
    }
  }

  func edit(_ server: Server?) {
    error = nil
    form = ServerForm(editing: server)
  }

  func closeForm() {
    error = nil
    form = nil
  }

  func saveForm() {
    guard let form else { return }
    attempt {
      try store.save(form.validated(), password: form.newPassword, key: form.pastedKey())
    }
  }

  func deleteEdited() {
    guard let server = form?.editing else { return }
    attempt { try store.delete(server) }
  }

  private func attempt(_ change: () throws -> Void) {
    do {
      try change()
      query = ""
      closeForm()
    } catch {
      self.error = error.localizedDescription
    }
  }
}
