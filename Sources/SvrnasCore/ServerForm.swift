import Foundation

/// What the person typed, before it is known to be a usable server.
public struct ServerForm: Equatable, Sendable {
  public var name = ""
  public var address = ""
  public var port = "22"
  public var username = ""
  public var usesKey = false
  public var password = ""
  public var showsPassword = false
  public var keyPath = ""
  public var pastesKey = false
  public var keyText = ""
  public var keyFileName = ""
  public let editing: Server?

  public init(editing server: Server? = nil) {
    editing = server
    guard let server else { return }
    name = server.name
    address = server.address
    port = String(server.port)
    username = server.username
    usesKey = server.keyPath != nil
    keyPath = server.keyPath ?? ""
  }

  public var hasSavedPassword: Bool { editing != nil && editing?.keyPath == nil }

  /// The password to store, or nil when there is none or the saved one stays.
  public var newPassword: String? { usesKey || password.isEmpty ? nil : password }

  /// Only a warning, since a password may really have a space there.
  public var passwordWarning: String? {
    guard let password = newPassword,
      password != password.trimmingCharacters(in: .whitespacesAndNewlines)
    else { return nil }
    return "This password starts or ends with a space. Remove it if it came along when you pasted."
  }

  public var suggestedKeyFileName: String {
    let typed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    return PastedKey.suggestedName(for: typed.isEmpty ? address : typed)
  }

  /// The key to save as a file, or nil when none was pasted.
  public func pastedKey() throws -> PastedKey? {
    guard usesKey && pastesKey else { return nil }
    return try PastedKey(text: keyText, name: keyFileName, suggested: suggestedKeyFileName)
  }

  public func validated() throws -> Server {
    let address = try Self.word(address, label: "address")
    guard !address.contains("@") else {
      throw UserError("Put the part before the @ in Username, not in Address.")
    }
    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let name = trimmedName.isEmpty ? address : trimmedName
    guard !name.hasPrefix("-") else { throw UserError("The name can't start with a dash.") }
    guard let port = Int(port.trimmingCharacters(in: .whitespaces)), (1...65535).contains(port)
    else { throw UserError("The port must be a number from 1 to 65535.") }
    let username = try Self.word(username, label: "username")

    var key: String?
    if let pasted = try pastedKey() {
      key = pasted.file.path
    } else if usesKey {
      let path = (keyPath.trimmingCharacters(in: .whitespaces) as NSString).expandingTildeInPath
      var isFolder: ObjCBool = false
      guard FileManager.default.fileExists(atPath: path, isDirectory: &isFolder), !isFolder.boolValue
      else { throw UserError("Choose your SSH key file. There is no file at that location.") }
      key = path
    } else if password.isEmpty && !hasSavedPassword {
      throw UserError("Enter the password.")
    }
    return Server(
      id: editing?.id ?? UUID(), name: name, address: address, port: port, username: username,
      keyPath: key)
  }

  // A leading dash would be read by ssh as an option instead of a value.
  private static func word(_ text: String, label: String) throws -> String {
    let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else { throw UserError("Enter the \(label).") }
    guard !value.hasPrefix("-"), value.rangeOfCharacter(from: .whitespacesAndNewlines) == nil
    else { throw UserError("The \(label) can't contain spaces or start with a dash.") }
    return value
  }
}
