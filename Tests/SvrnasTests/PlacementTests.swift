import Foundation
import Testing

@testable import Svrnas

@Test func thePlacementIsRememberedAndTheOldDockSettingCarriesOver() throws {
  let name = "svrnas-tests-\(UUID())"
  let defaults = try #require(UserDefaults(suiteName: name))
  defer { defaults.removePersistentDomain(forName: name) }
  #expect(Placement.saved(in: defaults) == .topBar)
  defaults.set(true, forKey: "showsInDock")
  #expect(Placement.saved(in: defaults) == .both)
  for placement in Placement.allCases {
    placement.save(in: defaults)
    #expect(Placement.saved(in: defaults) == placement)
    #expect(placement.inTopBar || placement.inDock)
  }
}
