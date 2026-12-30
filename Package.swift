// swift-tools-version: 6.0
import PackageDescription

let package = Package(
  name: "Svrnas",
  platforms: [.macOS(.v14)],
  targets: [
    .target(name: "SvrnasCore"),
    .executableTarget(name: "Svrnas", dependencies: ["SvrnasCore"]),
    .testTarget(name: "SvrnasTests", dependencies: ["Svrnas"]),
    .testTarget(name: "SvrnasCoreTests", dependencies: ["SvrnasCore"]),
  ]
)
