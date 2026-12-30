import SwiftUI

/// The little server. Also compiled by scripts/icon/build.sh to draw the app icon.
struct Mascot: View {
  /// One color with see-through features, for the top bar.
  var isGlyph = false

  var body: some View {
    Canvas { context, size in
      context.scaleBy(x: size.width / 100, y: size.height / 100)
      isGlyph ? drawGlyph(&context) : drawColor(&context)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }

  private func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat) -> Path {
    Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r, style: .continuous)
  }

  private func dot(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
    Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
  }

  /// Two stacked units, two eyes and one light. The website's Character.svelte has the same shapes.
  private var units: [Path] { [box(8, 8, 84, 54, 23), box(8, 66, 84, 28, 14)] }
  private var features: [Path] { [box(33, 26, 10, 22, 5), box(57, 26, 10, 22, 5), dot(75, 80, 5)] }

  private func drawColor(_ context: inout GraphicsContext) {
    for unit in units { context.fill(unit, with: .color(.white)) }
    for feature in features { context.fill(feature, with: .color(.mascotForest)) }
  }

  private func drawGlyph(_ context: inout GraphicsContext) {
    for unit in units { context.fill(unit, with: .color(.black)) }
    context.blendMode = .destinationOut
    for feature in features { context.fill(feature, with: .color(.black)) }
  }
}

extension Color {
  fileprivate static let mascotForest = Color(red: 0.059, green: 0.169, blue: 0.129)
}

/// The mascot on its rounded background, with the margin macOS app icons have.
struct AppIconArt: View {
  var body: some View {
    GeometryReader { area in
      let side = area.size.width
      RoundedRectangle(cornerRadius: side * 0.182, style: .continuous)
        .fill(Color.mascotForest)
        .overlay(Mascot().padding(side * 0.11))
        .padding(side * 0.098)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}
