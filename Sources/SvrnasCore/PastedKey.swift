import Foundation

/// A private key someone pasted, to be saved as a file ssh can use.
public struct PastedKey: Equatable, Sendable {
  public static let folder = URL.homeDirectory.appending(path: ".ssh")
  public let file: URL
  private let text: String

  /// `name` is the file's name; empty uses the suggested one.
  init(text: String, name: String, suggested: String, folder: URL = folder) throws {
    let lines = text.components(separatedBy: .newlines)
      .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    guard let first = lines.first, let last = lines.last else {
      throw UserError("Paste the private key.")
    }
    if ["ssh-", "ecdsa-", "sk-"].contains(where: first.hasPrefix) {
      throw UserError("That is the public key. Paste the private one, which starts with -----BEGIN.")
    }
    guard first.hasPrefix("-----BEGIN "), first.hasSuffix("PRIVATE KEY-----"),
      last == first.replacingOccurrences(of: "BEGIN", with: "END")
    else {
      throw UserError(
        "That isn't a whole private key. Copy all of it, from the -----BEGIN line to the -----END line."
      )
    }
    // Encrypted keys in the older format need the empty line after their headers.
    var body = lines
    if let header = body.lastIndex(where: { $0.contains(": ") }) { body.insert("", at: header + 1) }
    self.text = body.joined(separator: "\n") + "\n"

    let name = name.trimmingCharacters(in: .whitespaces)
    let reserved = ["config", "known_hosts", "authorized_keys", "environment", "rc"]
    guard !name.contains("/"), !name.hasPrefix("."), !name.hasPrefix("-"), !reserved.contains(name)
    else { throw UserError("Choose another file name. That one can't be used for a key.") }
    file = folder.appending(path: name.isEmpty ? suggested : name)
  }

  /// A free file name made from the server's name, like "svrnas_blog".
  static func suggestedName(for server: String, in folder: URL = folder) -> String {
    let words = server.lowercased().split { !($0.isASCII && ($0.isLetter || $0.isNumber)) }
    let base = (["svrnas"] + words.map(String.init)).joined(separator: "_")
    var name = base
    var number = 2
    while FileManager.default.fileExists(atPath: folder.appending(path: name).path) {
      name = "\(base)_\(number)"
      number += 1
    }
    return name
  }

  /// Saves the key so only its owner can read it. Never replaces a file.
  func write() throws {
    try FileManager.default.createDirectory(
      at: file.deletingLastPathComponent(), withIntermediateDirectories: true,
      attributes: [.posixPermissions: 0o700])
    let descriptor = open(file.path, O_WRONLY | O_CREAT | O_EXCL, 0o600)
    guard descriptor >= 0 else {
      throw errno == EEXIST
        ? UserError("\(file.lastPathComponent) already exists in .ssh. Choose another file name.")
        : UserError("The key couldn't be saved: \(String(cString: strerror(errno)))")
    }
    do {
      let handle = FileHandle(fileDescriptor: descriptor, closeOnDealloc: true)
      try handle.write(contentsOf: Data(text.utf8))
      try handle.close()
      try check()
    } catch {
      remove()
      throw error
    }
  }

  func remove() {
    do { try FileManager.default.removeItem(at: file) } catch {
      NSLog("Svrnas: can't remove %@: %@", file.path, error.localizedDescription)
    }
  }

  /// Asks ssh-keygen to read the key, which catches one that was cut short. A key with a passphrase is fine.
  private func check() throws {
    let process = Process()
    let errors = Pipe()
    process.executableURL = URL(filePath: "/usr/bin/ssh-keygen")
    process.arguments = ["-y", "-P", "", "-f", file.path]
    process.standardInput = FileHandle.nullDevice
    process.standardOutput = FileHandle.nullDevice
    process.standardError = errors
    try process.run()
    let message = String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    process.waitUntilExit()
    guard process.terminationStatus == 0 || message.contains("passphrase") else {
      throw UserError("That key can't be read. Part of it may be missing, so copy it again.")
    }
  }
}
