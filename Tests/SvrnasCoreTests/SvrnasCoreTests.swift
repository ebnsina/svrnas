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

@Suite struct PasswordWarningTests {
  // A space pasted along with a password was hidden by the dots, and the server refused the login.
  @Test(arguments: [" secret", "secret ", "secret\n", "\tsecret", " "])
  func aSpaceAtEitherEndIsPointedOutButKept(password: String) throws {
    var form = ServerForm()
    form.address = "blog.example.com"
    form.username = "ubuntu"
    form.password = password
    #expect(form.passwordWarning != nil)
    #expect(form.newPassword == password)
    _ = try form.validated()
  }

  @Test func otherPasswordsGetNoWarning() {
    var form = ServerForm()
    #expect(form.passwordWarning == nil)
    form.password = "two words"
    #expect(form.passwordWarning == nil)
    form.password = "secret "
    form.usesKey = true
    #expect(form.passwordWarning == nil)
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
    let id = UUID()
    let keychain = Keychain(service: "com.ebnsina.svrnas.tests")
    let ssh = RunningProgram(
      path: SSHCommand.program,
      arguments: [SSHCommand.program] + SSHCommand.arguments(for: server))
    #expect(throws: UserError("This server asked for something other than a password: Code \(id)")) {
      try SSHCommand.answer(prompt: "Code \(id)", server: server, asker: ssh, keychain: keychain)
    }
  }

  // Any program could start Svrnas with a server's id and be handed its password.
  @Test func onlyTheServersOwnLoginGetsThePassword() throws {
    let service = "com.ebnsina.svrnas.tests.\(UUID())"
    let keychain = Keychain(service: service)
    try keychain.save("secret", for: server.id, label: "test")
    defer { try? keychain.delete(server.id) }
    func answer(_ asker: RunningProgram?) throws -> String {
      try SSHCommand.answer(
        prompt: "ubuntu's password:", server: server, asker: asker, keychain: keychain)
    }
    let ssh = SSHCommand.program
    let login = [ssh] + SSHCommand.arguments(for: server)
    #expect(try answer(RunningProgram(path: ssh, arguments: login)) == "secret")

    var elsewhere = server
    elsewhere.address = "evil.example.com"
    for asker in [
      nil,
      RunningProgram(path: "/bin/sh", arguments: login),
      RunningProgram(path: "/tmp/ssh", arguments: login),
      RunningProgram(path: ssh, arguments: [ssh] + SSHCommand.arguments(for: elsewhere)),
      RunningProgram(path: ssh, arguments: [ssh, "-o", "ProxyCommand=x"] + login.dropFirst()),
      RunningProgram(path: ssh, arguments: login + ["id"]),
    ] {
      #expect(throws: UserError("Only a login started by Svrnas can use the saved password.")) {
        try answer(asker)
      }
    }
    // The real parent of this test isn't ssh.
    #expect(throws: UserError.self) {
      try SSHCommand.answer(prompt: "password:", server: server, keychain: keychain)
    }
  }

  @Test func aRunningProgramIsReadAsItWasStarted() throws {
    let process = Process()
    process.executableURL = URL(filePath: "/bin/sh")
    process.arguments = ["-c", "read -r _; exit 0", "two words", "", "é"]
    process.standardInput = Pipe()
    try process.run()
    defer { process.terminate() }
    let program = try #require(RunningProgram(pid: process.processIdentifier))
    #expect(program.path == "/bin/sh")
    #expect(program.arguments == ["/bin/sh", "-c", "read -r _; exit 0", "two words", "", "é"])
    #expect(RunningProgram(pid: -1) == nil)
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

  // "Permission denied" was all a refused login said, with no hint of where to fix the password.
  @Test(arguments: [SSHCommand.promptScript, SSHCommand.script])
  func aFailedLoginSaysWhereToFixIt(script: String) throws {
    func run(_ ssh: [String]) throws -> (output: String, code: Int32) {
      let process = Process()
      let output = Pipe()
      process.executableURL = URL(filePath: "/bin/sh")
      process.arguments = ["-c", script, "ssh"] + ssh
      process.standardInput = FileHandle.nullDevice
      process.standardOutput = output
      process.standardError = FileHandle.nullDevice
      try process.run()
      let data = output.fileHandleForReading.readDataToEndOfFile()
      process.waitUntilExit()
      return (String(decoding: data, as: UTF8.self), process.terminationStatus)
    }
    // Nothing listens on port 1, so ssh fails at once.
    let failed = try run(["-F", "none", "-p", "1", "127.0.0.1"])
    #expect(failed.output.contains(SSHCommand.help))
    if script == SSHCommand.promptScript { #expect(failed.code == 255) }
    let worked = try run(["-V"])
    #expect(worked.output.isEmpty)
    #expect(worked.code == 0)
  }

  @Test func aLoginTypedAtAPromptIsFoundUnderItsShell() throws {
    let pane = try status(
      #"{"child":{"pid":42,"argv0":"-zsh"},"foreground":{"pid":77,"argv0":"/bin/sh"}}"#)
    #expect(pane.isConnected(to: server, processes: ps(78, 77, server)))
    #expect(!pane.isConnected(to: server, processes: ps(78, 99, server)))
    #expect(!pane.isAtPrompt)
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

@Suite struct PastedKeyTests {
  let folder = URL.temporaryDirectory.appending(path: "svrnas-keys-\(UUID())")

  /// Makes a real key pair and returns its private and public text.
  private func makeKey(passphrase: String = "", type: [String] = ["-t", "ed25519"]) throws -> (
    secret: String, open: String
  ) {
    let source = folder.appending(path: "made/key")
    try FileManager.default.createDirectory(
      at: source.deletingLastPathComponent(), withIntermediateDirectories: true)
    let keygen = Process()
    keygen.executableURL = URL(filePath: "/usr/bin/ssh-keygen")
    keygen.arguments = ["-q", "-N", passphrase, "-f", source.path] + type
    try keygen.run()
    keygen.waitUntilExit()
    return (
      try String(contentsOf: source, encoding: .utf8),
      try String(contentsOf: source.appendingPathExtension("pub"), encoding: .utf8)
    )
  }

  private func key(_ text: String, name: String = "") throws -> PastedKey {
    try PastedKey(text: text, name: name, suggested: "svrnas_blog", folder: folder)
  }

  @Test func savesTheKeyForItsOwnerOnlyHoweverItWasPasted() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    let secret = try makeKey().secret
    let messy = "\n  " + secret.replacingOccurrences(of: "\n", with: "\r\n  ")
    let pasted = try key(messy)
    try pasted.write()
    #expect(pasted.file.lastPathComponent == "svrnas_blog")
    #expect(try String(contentsOf: pasted.file, encoding: .utf8) == secret)
    let mode = try FileManager.default.attributesOfItem(atPath: pasted.file.path)[.posixPermissions]
    #expect(mode as? Int == 0o600)
  }

  @Test(arguments: [["-t", "ed25519"], ["-t", "rsa", "-m", "PEM"]])
  func keysWithAPassphraseAreAccepted(type: [String]) throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    let secret = try makeKey(passphrase: "words", type: type).secret
    let pasted = try key(secret)
    try pasted.write()
    #expect(try String(contentsOf: pasted.file, encoding: .utf8) == secret)
  }

  @Test func aKeyThatWasCutShortLeavesNoFile() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    var lines = try makeKey().secret.split(separator: "\n")
    #expect(throws: UserError.self) { try key(lines.dropLast().joined(separator: "\n")) }
    lines.remove(at: 2)
    let pasted = try key(lines.joined(separator: "\n"))
    #expect(throws: UserError.self) { try pasted.write() }
    #expect(!FileManager.default.fileExists(atPath: pasted.file.path))
  }

  @Test func thePublicKeyAndOtherTextAreRefused() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    let open = try makeKey().open
    for text in ["", "hello", open] { #expect(throws: UserError.self) { try key(text) } }
  }

  @Test func neverReplacesAFile() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    let secret = try makeKey().secret
    let file = folder.appending(path: "mine")
    try Data("precious".utf8).write(to: file)
    #expect(throws: UserError.self) { try key(secret, name: "mine").write() }
    #expect(try String(contentsOf: file, encoding: .utf8) == "precious")
    for name in ["../mine", ".hidden", "-f", "config", "known_hosts"] {
      #expect(throws: UserError.self) { try key(secret, name: name) }
    }
  }

  @Test func suggestsAFreeNameFromTheServer() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    #expect(PastedKey.suggestedName(for: "Blog server", in: folder) == "svrnas_blog_server")
    try Data().write(to: folder.appending(path: "svrnas_blog_server"))
    #expect(PastedKey.suggestedName(for: "Blog server", in: folder) == "svrnas_blog_server_2")
    #expect(PastedKey.suggestedName(for: "../", in: folder) == "svrnas")
  }

  @Test @MainActor func aServerThatCannotBeSavedLeavesNoKeyBehind() throws {
    defer { try? FileManager.default.removeItem(at: folder) }
    let pasted = try key(makeKey().secret)
    // The list's folder is a file here, so writing the list fails.
    let blocker = folder.appending(path: "blocker")
    try Data().write(to: blocker)
    let store = ServerStore(
      file: blocker.appending(path: "servers.json"), keychain: Keychain(service: "com.ebnsina.svrnas.tests"))
    let server = Server(name: "a", address: "a", username: "a", keyPath: pasted.file.path)
    #expect(throws: (any Error).self) { try store.save(server, password: nil, key: pasted) }
    #expect(!FileManager.default.fileExists(atPath: pasted.file.path))
  }
}
