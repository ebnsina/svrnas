import Foundation

/// Where Svrnas can be opened from. There is no "nowhere", so it can always be reached.
enum Placement: String, CaseIterable {
  case topBar, dock, both

  var inTopBar: Bool { self != .dock }
  var inDock: Bool { self != .topBar }

  var title: String {
    switch self {
    case .topBar: "Top Bar"
    case .dock: "Dock"
    case .both: "Top Bar and Dock"
    }
  }

  /// Versions before 1.5 only saved whether the Dock was on.
  static func saved(in defaults: UserDefaults = .standard) -> Placement {
    defaults.string(forKey: "placement").flatMap(Placement.init)
      ?? (defaults.bool(forKey: "showsInDock") ? .both : .topBar)
  }

  func save(in defaults: UserDefaults = .standard) {
    defaults.set(rawValue, forKey: "placement")
  }
}
