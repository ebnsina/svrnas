import Foundation

/// A message written for the person using the app.
public struct UserError: LocalizedError, Equatable {
  public let message: String
  public init(_ message: String) { self.message = message }
  public var errorDescription: String? { message }
}

public struct Server: Codable, Identifiable, Equatable, Sendable {
  public var id: UUID
  public var name: String
  public var address: String
  public var port: Int
  public var username: String
  /// Path of the SSH key file; nil means the server logs in with a saved password.
  public var keyPath: String?

  public init(
    id: UUID = UUID(), name: String, address: String, port: Int = 22, username: String,
    keyPath: String? = nil
  ) {
    self.id = id
    self.name = name
    self.address = address
    self.port = port
    self.username = username
    self.keyPath = keyPath
  }

  public func matches(_ query: String) -> Bool {
    let words = query.split(separator: " ")
    return words.allSatisfy { word in
      [name, address, username].contains { $0.localizedStandardContains(word) }
    }
  }
}
