import Foundation
import Testing

@testable import SvrnasCore

private func filledForm(_ change: (inout ServerForm) -> Void = { _ in }) -> ServerForm {
  var form = ServerForm()
  form.name = "Blog server"
  form.address = " 10.0.0.5 "
  form.username = "ubuntu"
  form.password = "s3cret"
  change(&form)
  return form
}

@Suite struct FormTests {
  @Test func trimsAndKeepsWhatWasTyped() throws {
    let server = try filledForm().validated()
    #expect(server.address == "10.0.0.5")
    #expect(server.port == 22)
    #expect(server.keyPath == nil)
  }

  @Test func emptyNameBecomesTheAddress() throws {
    #expect(try filledForm { $0.name = " " }.validated().name == "10.0.0.5")
  }

  @Test(arguments: ["", "0", "65536", "ssh", "-1"]) func rejectsBadPort(port: String) {
    #expect(throws: UserError.self) { try filledForm { $0.port = port }.validated() }
  }

  @Test(arguments: ["", "  ", "-oProxyCommand=evil", "a b", "root@host"])
  func rejectsBadAddress(address: String) {
    #expect(throws: UserError.self) { try filledForm { $0.address = address }.validated() }
  }

  @Test func rejectsDashesSshOrRexWouldReadAsOptions() {
    #expect(throws: UserError.self) { try filledForm { $0.username = "-v" }.validated() }
    #expect(throws: UserError.self) { try filledForm { $0.name = "--json" }.validated() }
  }

  @Test func newServerNeedsAPasswordButEditingKeepsTheSavedOne() throws {
    #expect(throws: UserError.self) { try filledForm { $0.password = "" }.validated() }
    let saved = try filledForm().validated()
    let edit = ServerForm(editing: saved)
    #expect(try edit.validated() == saved)
    #expect(edit.newPassword == nil)
  }

  @Test func switchingFromKeyToPasswordNeedsAPassword() {
    var edit = ServerForm(
      editing: Server(name: "a", address: "a", username: "a", keyPath: "/etc/hosts"))
    edit.usesKey = false
    #expect(throws: UserError.self) { try edit.validated() }
  }

  @Test func keyFileMustExist() throws {
    #expect(throws: UserError.self) {
      try filledForm { $0.usesKey = true; $0.keyPath = "/nope" }.validated()
    }
    #expect(throws: UserError.self) {
      try filledForm { $0.usesKey = true; $0.keyPath = "~" }.validated()
    }
    let form = filledForm { $0.usesKey = true; $0.keyPath = "/etc/hosts" }
    #expect(try form.validated().keyPath == "/etc/hosts")
    #expect(form.newPassword == nil)
  }
}

@Suite struct SearchTests {
  let server = Server(name: "Blog server", address: "10.0.0.5", username: "ubuntu")

  @Test(arguments: ["", "blog", "SERVER blog", "10.0", "ubu"]) func matches(query: String) {
    #expect(server.matches(query))
  }
  @Test func doesNotMatch() { #expect(!server.matches("blog staging")) }
}

@Suite @MainActor struct StoreTests {
  let file = URL.temporaryDirectory.appending(path: "svrnas-\(UUID())/servers.json")
  let keychain = Keychain(service: "com.ebnsina.svrnas.tests")

  @Test func savesEditsAndDeletes() throws {
    defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
    let store = ServerStore(file: file, keychain: keychain)
    var server = try filledForm().validated()
    defer { try? keychain.delete(server.id) }
    try store.save(server, password: "s3cret ü")
    #expect(try keychain.password(for: server.id) == "s3cret ü")
    #expect(try !String(contentsOf: file, encoding: .utf8).contains("s3cret"))

    server.name = "Renamed"
    try store.save(server, password: nil)
    #expect(ServerStore(file: file, keychain: keychain).servers == [server])
    #expect(try keychain.password(for: server.id) == "s3cret ü")

    try store.delete(server)
    #expect(ServerStore(file: file, keychain: keychain).servers.isEmpty)
    #expect(throws: UserError.self) { try keychain.password(for: server.id) }
  }

  @Test func switchingToAKeyForgetsThePassword() throws {
    defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
    let store = ServerStore(file: file, keychain: keychain)
    var server = try filledForm().validated()
    try store.save(server, password: "x")
    server.keyPath = "/etc/hosts"
    try store.save(server, password: nil)
    #expect(throws: UserError.self) { try keychain.password(for: server.id) }
  }

  @Test func unreadableListIsNeverOverwritten() throws {
    defer { try? FileManager.default.removeItem(at: file.deletingLastPathComponent()) }
    try FileManager.default.createDirectory(
      at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try Data("broken".utf8).write(to: file)
    let store = ServerStore(file: file, keychain: keychain)
    #expect(store.loadError != nil)
    #expect(throws: UserError.self) { try store.save(filledForm().validated(), password: "x") }
    #expect(try String(contentsOf: file, encoding: .utf8) == "broken")
  }
}

@Suite struct CommandTests {
  let server = Server(name: "Blog server", address: "10.0.0.5", port: 2222, username: "ubuntu")

  @Test func passwordServerAsksTheAppAndIgnoresSshConfig() {
    let arguments = Rex.tabArguments(for: server, session: "session:1", askpass: "/A pp/Svrnas")
    #expect(arguments.starts(with: ["window", "new", "Blog server", "-s", "session:1"]))
    #expect(arguments.contains("SSH_ASKPASS=/A pp/Svrnas"))
    #expect(arguments.contains("SVRNAS_SERVER_ID=\(server.id.uuidString)"))
    #expect(arguments.contains("none"))
    #expect(arguments.suffix(2) == ["--", "10.0.0.5"])
  }

  @Test func keyServerUsesTheKeyAndNoPassword() {
    var server = server
    server.keyPath = "/keys/100% mine"
    let arguments = Rex.tabArguments(for: server, session: "s", askpass: "/x")
    #expect(arguments.contains("/keys/100%% mine"))
    #expect(!arguments.contains("--env"))
  }

  @Test func onlyPasswordQuestionsAreAnswered() {
    #expect(throws: UserError.self) {
      try SSHCommand.answer(prompt: "Verification code:", serverID: server.id.uuidString)
    }
  }

  @Test func picksTheSessionShownByRexOnThisMac() throws {
    let json = """
      {"clients":[{"client_id":"a","principal":{"transport":"unix"}},
      {"client_id":"b","info":{"kind":"app"},"principal":{"transport":"tcp"},"session_ids":["session:remote"]},
      {"client_id":"c","info":{"kind":"app"},"principal":{"transport":"unix"},"session_ids":["session:here"]}]}
      """
    #expect(try Rex.app(inClients: Data(json.utf8)) == Rex.App(client: "c", session: "session:here"))
    #expect(try Rex.app(inClients: Data(#"{"clients":[]}"#.utf8)) == nil)
  }

  private func status(_ json: String) throws -> PaneStatus {
    try JSONDecoder().decode(PaneStatus.self, from: Data(json.utf8))
  }

  private func ps(_ pid: Int, _ parent: Int, _ server: Server) -> String {
    let command = (["/usr/bin/ssh"] + SSHCommand.arguments(for: server)).joined(separator: " ")
    return "    1     0 /sbin/launchd\n\(pid)  \(parent) \(command)\n"
  }

  // Clicking a connected server opened a second tab, because Rex reports the shell rather than ssh.
  @Test func aServerInItsOwnTabIsReusedOnlyWhileConnected() throws {
    let tab = try status(
      #"{"child":{"pid":42,"argv0":"/bin/sh"},"foreground":{"pid":42,"argv0":"/bin/sh"}}"#)
    #expect(tab.isConnected(to: server, processes: ps(50, 42, server)))
    #expect(!tab.isConnected(to: server, processes: ps(50, 43, server)))
    #expect(!tab.isConnected(to: server, processes: "42 1 /bin/sh -c x\n"))
  }

  @Test func aPaneNowUsedForAnotherServerIsNotReused() throws {
    let pane = try status(
      #"{"child":{"pid":1,"name":"login"},"foreground":{"pid":50,"argv0":"/usr/bin/ssh"}}"#)
    var other = server
    other.address = "10.0.0.6"
    #expect(pane.isConnected(to: server, processes: ps(50, 40, server)))
    #expect(!pane.isConnected(to: server, processes: ps(50, 40, other)))
  }

  @Test(arguments: [
    (#"{"child":{"pid":1},"foreground":{"pid":2,"argv0":"-zsh"}}"#, true),
    (#"{"child":{"pid":1},"foreground":{"pid":2,"argv0":"claude"}}"#, false),
    (#"{"child":{"pid":1},"foreground":{"pid":2,"argv0":"/usr/bin/ssh"}}"#, false),
    (#"{"child":{"pid":1,"argv0":"/bin/sh"},"foreground":{"pid":1,"argv0":"/bin/sh"}}"#, false),
    (#"{"child":null,"foreground":null}"#, false),
  ]) func onlyAWaitingPromptIsTypedInto(json: String, free: Bool) throws {
    #expect(try status(json).isAtPrompt == free)
  }

  @Test func looksOnlyAtTheTabOnScreenStartingWithTheFocusedPane() throws {
    let json = """
      {"session_id":"s","active_window_id":"w2","windows":[
      {"window_id":"w1","focused_block_id":"x","layers":[{"blocks":[{"block_id":"x"}]}]},
      {"window_id":"w2","focused_block_id":"b","layers":[{"blocks":[{"block_id":"a"},{"block_id":"b"}]}]}]}
      """
    let panes = try Rex.visiblePanes(inSession: Data(json.utf8))
    #expect(panes.map(\.block) == ["b", "a"])
    #expect(panes.allSatisfy { $0.window == "w2" && $0.session == "s" })
  }

  @Test func theTypedLineIsSafeForTheShell() {
    let line = SSHCommand.promptLine(for: server, app: "/It's here/Svrnas")
    #expect(line == "\u{15} '/It'\\''s here/Svrnas' connect \(server.id.uuidString)\r")
  }

  @Test func newAndReusedTabsPointAtTheSamePlace() throws {
    let created = #"{"window_id":"window:1","block_ids":["block:1"],"revision":7}"#
    let inspected =
      #"{"session_id":"session:1","block":{"block_id":"block:1","window_id":"window:1"}}"#
    #expect(
      try Rex.newTab(from: Data(created.utf8), session: "session:1")
        == Rex.existingTab(from: Data(inspected.utf8)))
  }
}
