import Foundation
import Observation

/// The saved servers: details in a JSON file, passwords in the Keychain.
@MainActor @Observable
public final class ServerStore {
  public private(set) var servers: [Server] = []
  public private(set) var loadError: UserError?
  private let file: URL
  private let keychain: Keychain

  public init(
    file: URL = .applicationSupportDirectory.appending(path: "Svrnas/servers.json"),
    keychain: Keychain = Keychain()
  ) {
    self.file = file
    self.keychain = keychain
    guard FileManager.default.fileExists(atPath: file.path) else { return }
    do {
      servers = try JSONDecoder().decode([Server].self, from: Data(contentsOf: file))
    } catch {
      NSLog("Svrnas: can't read %@: %@", file.path, String(describing: error))
      loadError = UserError(
        "Your server list can't be read, so nothing will be changed. The file is \(file.path).")
    }
  }

  public func save(_ server: Server, password: String?, key: PastedKey? = nil) throws {
    if let loadError { throw loadError }
    if let password { try keychain.save(password, for: server.id, label: server.name) }
    try key?.write()
    do {
      try write(servers.filter { $0.id != server.id } + [server])
    } catch {
      key?.remove()
      throw error
    }
    if server.keyPath != nil { try keychain.delete(server.id) }
  }

  public func delete(_ server: Server) throws {
    if let loadError { throw loadError }
    try write(servers.filter { $0.id != server.id })
    try keychain.delete(server.id)
  }

  private func write(_ list: [Server]) throws {
    let sorted = list.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    try FileManager.default.createDirectory(
      at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
    try encoder.encode(sorted).write(to: file, options: .atomic)
    servers = sorted
  }
}
