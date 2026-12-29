import Foundation
import Security

public struct Keychain: Sendable {
  private let service: String
  public init(service: String = "com.ebnsina.svrnas") { self.service = service }

  private func query(_ id: UUID) -> [CFString: Any] {
    [
      kSecClass: kSecClassGenericPassword, kSecAttrService: service,
      kSecAttrAccount: id.uuidString,
    ]
  }

  public func save(_ password: String, for id: UUID, label: String) throws {
    let values: [CFString: Any] = [
      kSecValueData: Data(password.utf8), kSecAttrLabel: "Svrnas: \(label)",
    ]
    var status = SecItemUpdate(query(id) as CFDictionary, values as CFDictionary)
    if status == errSecItemNotFound {
      status = SecItemAdd(query(id).merging(values) { $1 } as CFDictionary, nil)
    }
    try check(status, "save the password")
  }

  public func password(for id: UUID) throws -> String {
    var item: CFTypeRef?
    let request = query(id).merging([kSecReturnData: true]) { $1 }
    try check(SecItemCopyMatching(request as CFDictionary, &item), "read the saved password")
    guard let data = item as? Data, let password = String(data: data, encoding: .utf8) else {
      throw UserError("The saved password can't be read. Edit the server and enter it again.")
    }
    return password
  }

  public func delete(_ id: UUID) throws {
    let status = SecItemDelete(query(id) as CFDictionary)
    if status != errSecItemNotFound { try check(status, "delete the saved password") }
  }

  private func check(_ status: OSStatus, _ action: String) throws {
    guard status != errSecSuccess else { return }
    let reason = SecCopyErrorMessageString(status, nil) as String? ?? "error \(status)"
    throw UserError("Couldn't \(action) in your Mac's Keychain: \(reason)")
  }
}
