import Darwin
import Foundation

/// A program running on this Mac, as the system reports it.
struct RunningProgram: Equatable {
  let path: String
  let arguments: [String]

  init(path: String, arguments: [String]) {
    self.path = path
    self.arguments = arguments
  }

  /// Nil when the program has ended or belongs to someone else.
  init?(pid: pid_t) {
    var path = [UInt8](repeating: 0, count: Int(MAXPATHLEN) * 4)
    let length = Int(proc_pidpath(pid, &path, UInt32(path.count)))
    guard length > 0 else { return nil }

    var name = [CTL_KERN, KERN_PROCARGS2, pid]
    var size = 0
    guard sysctl(&name, 3, nil, &size, nil, 0) == 0 else { return nil }
    var bytes = [UInt8](repeating: 0, count: size)
    guard sysctl(&name, 3, &bytes, &size, nil, 0) == 0, size > 4 else { return nil }

    // The number of arguments, the program's path, padding, then each argument, all ending in a zero.
    let count = Int(bytes.withUnsafeBytes { $0.loadUnaligned(as: Int32.self) })
    let rest = bytes[4..<size].drop { $0 != 0 }.drop { $0 == 0 }
    let words = rest.split(separator: 0, maxSplits: count, omittingEmptySubsequences: false)
    guard count > 0, words.count >= count else { return nil }
    self.path = String(decoding: path.prefix(length), as: UTF8.self)
    arguments = words.prefix(count).map { String(decoding: $0, as: UTF8.self) }
  }
}
