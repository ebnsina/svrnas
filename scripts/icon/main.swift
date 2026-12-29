import AppKit
import SwiftUI

// Writes the PNG sizes macOS expects into the folder given as the first argument.
let folder = URL(filePath: CommandLine.arguments[1])
for points in [16, 32, 128, 256, 512] {
  for scale in [1, 2] {
    let renderer = ImageRenderer(
      content: AppIconArt().frame(width: CGFloat(points), height: CGFloat(points)))
    renderer.scale = CGFloat(scale)
    let png = NSBitmapImageRep(cgImage: renderer.cgImage!).representation(using: .png, properties: [:])!
    let suffix = scale == 2 ? "@2x" : ""
    try png.write(to: folder.appending(path: "icon_\(points)x\(points)\(suffix).png"))
  }
}
