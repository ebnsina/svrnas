import Foundation

/// Opens tabs in the Rex terminal through its command-line tool.
public enum Rex {
  static let appID = "com.superlogical.rex"

  public struct Tab: Equatable, Sendable {
    public let block: String
    let window: String
    let session: String
  }

  struct App: Equatable {
    let client: String
    let session: String
  }

  /// Finds where the server is still connected, or logs in: at a free prompt in the tab on screen, else in a new tab.
  /// `known` is the block used last time; `program` is this app's own executable.
  public static func tab(for server: Server, known: String?, program: String) async throws -> Tab {
    let tool = try locate()
    if let known, let tab = await connectedTab(known, server, tool) { return tab }
    let app = try await runningApp(tool)
    let session = try await run(tool, ["session", "inspect", app.session, "--json"])
    for pane in try visiblePanes(inSession: session) where await isAtPrompt(pane.block, tool) {
      let line = SSHCommand.promptLine(for: server, app: program)
      try await run(tool, ["send", "-b", pane.block, line])
      return pane
    }
    let created = try await run(
      tool, tabArguments(for: server, session: app.session, askpass: program))
    return try newTab(from: created, session: app.session)
  }

  /// Brings Rex forward and moves its window to the tab.
  public static func show(_ tab: Tab, name: String) async throws {
    let tool = try locate()
    let app = try await runningApp(tool)
    try await run("/usr/bin/open", ["-b", appID])
    try await run(tool, ["focus", "-s", tab.session, tab.block])
    // `focus` only changes Rex's server; the window on screen moves through this action.
    do {
      try await run(
        tool,
        [
          "-C", app.client, "do", "session.select", "session_id=\(tab.session)",
          "window_id=\(tab.window)",
        ])
    } catch let error as UserError where error.message.contains("Remote Control") {
      throw UserError(
        "“\(name)” is open in Rex. To go straight to its tab, turn on Remote Control in Rex under Settings → General."
      )
    }
  }

  static func tabArguments(for server: Server, session: String, askpass: String) -> [String] {
    ["window", "new", server.name, "-s", session, "--json"]
      + SSHCommand.environment(for: server, askpass: askpass).flatMap { ["--env", $0] }
      + ["--"] + SSHCommand.tabCommand(for: server)
  }

  private static func connectedTab(_ block: String, _ server: Server, _ tool: String) async -> Tab? {
    // Rex answers with an error once the pane is closed, which means there is nothing to reuse.
    guard let status = try? await status(of: block, tool),
      let processes = try? await run("/bin/ps", ["-axww", "-o", "pid=,ppid=,args="]),
      status.isConnected(to: server, processes: String(decoding: processes, as: UTF8.self)),
      let details = try? await run(tool, ["block", "inspect", block, "--json"])
    else { return nil }
    return try? existingTab(from: details)
  }

  private static func isAtPrompt(_ block: String, _ tool: String) async -> Bool {
    // A pane that can't say what it runs (not a terminal) is not a free prompt.
    (try? await status(of: block, tool))?.isAtPrompt ?? false
  }

  private static func status(of block: String, _ tool: String) async throws -> PaneStatus {
    let json = try await run(tool, ["block", "call", "-b", block, "process"])
    return try JSONDecoder().decode(PaneStatus.self, from: json)
  }

  private static func runningApp(_ tool: String) async throws -> App {
    func find() async throws -> App? {
      try app(inClients: await run(tool, ["client", "ls", "--json"]))
    }
    if let app = try? await find() { return app }
    try await run("/usr/bin/open", ["-b", appID])
    for _ in 0..<40 {
      try await Task.sleep(for: .milliseconds(250))
      if let app = try? await find() { return app }
    }
    throw UserError("Rex didn't open in time. Open Rex, then try again.")
  }

  /// The terminals in the tab on screen, the one in use first.
  static func visiblePanes(inSession json: Data) throws -> [Tab] {
    struct Session: Decodable {
      struct Window: Decodable {
        struct Layer: Decodable {
          struct Block: Decodable { let block_id: String }
          let blocks: [Block]?
        }
        let window_id: String
        let focused_block_id: String?
        let layers: [Layer]
      }
      let session_id: String
      let active_window_id: String?
      let windows: [Window]
    }
    let session = try JSONDecoder().decode(Session.self, from: json)
    guard let window = session.windows.first(where: { $0.window_id == session.active_window_id })
    else { return [] }
    let blocks = window.layers.flatMap { $0.blocks ?? [] }.map(\.block_id)
    let focused = blocks.filter { $0 == window.focused_block_id }
    return (focused + blocks.filter { $0 != window.focused_block_id }).map {
      Tab(block: $0, window: window.window_id, session: session.session_id)
    }
  }

  static func newTab(from json: Data, session: String) throws -> Tab {
    struct Created: Decodable {
      let window_id: String
      let block_ids: [String]
    }
    let created = try JSONDecoder().decode(Created.self, from: json)
    guard let block = created.block_ids.first else {
      throw UserError("Rex opened a tab but didn't say which one.")
    }
    return Tab(block: block, window: created.window_id, session: session)
  }

  static func existingTab(from json: Data) throws -> Tab {
    struct Details: Decodable {
      struct Block: Decodable {
        let block_id: String
        let window_id: String
      }
      let session_id: String
      let block: Block
    }
    let details = try JSONDecoder().decode(Details.self, from: json)
    return Tab(
      block: details.block.block_id, window: details.block.window_id, session: details.session_id)
  }

  // shortcut: takes the first session when Rex shows several windows, revisit if tabs open in the wrong one.
  static func app(inClients json: Data) throws -> App? {
    struct List: Decodable { let clients: [Client] }
    struct Client: Decodable {
      struct Info: Decodable { let kind: String? }
      struct Principal: Decodable { let transport: String? }
      let client_id: String
      let info: Info?
      let principal: Principal?
      let session_ids: [String]?
    }
    // "unix" means the Rex app on this Mac, not one attached from another device.
    for client in try JSONDecoder().decode(List.self, from: json).clients
    where client.info?.kind == "app" && client.principal?.transport == "unix" {
      if let session = client.session_ids?.first {
        return App(client: client.client_id, session: session)
      }
    }
    return nil
  }

  private static func locate() throws -> String {
    let installed = URL.applicationSupportDirectory.appending(
      path: "\(appID)/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex").path
    let bundled = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
    guard let tool = [installed, bundled].first(where: FileManager.default.isExecutableFile)
    else { throw UserError("Rex isn't installed on this Mac. Install Rex, then try again.") }
    return tool
  }

  @discardableResult
  static func run(_ tool: String, _ arguments: [String]) async throws -> Data {
    try await Task.detached {
      let process = Process()
      let output = Pipe()
      let errors = Pipe()
      process.executableURL = URL(filePath: tool)
      process.arguments = arguments
      process.standardOutput = output
      process.standardError = errors
      try process.run()
      let data = output.fileHandleForReading.readDataToEndOfFile()
      let message = errors.fileHandleForReading.readDataToEndOfFile()
      process.waitUntilExit()
      guard process.terminationStatus == 0 else {
        let reason = String(decoding: message, as: UTF8.self)
        NSLog("Svrnas: %@ failed: %@", tool, reason)
        throw UserError("Rex reported a problem. \(reason)")
      }
      return data
    }.value
  }
}
