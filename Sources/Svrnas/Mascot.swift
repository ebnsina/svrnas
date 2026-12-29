import SwiftUI

/// The smiling server. Also compiled by scripts/icon/build.sh to draw the app icon.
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

  private func smile(y: CGFloat, width: CGFloat, depth: CGFloat) -> Path {
    Path { path in
      path.move(to: CGPoint(x: 50 - width / 2, y: y))
      path.addQuadCurve(
        to: CGPoint(x: 50 + width / 2, y: y), control: CGPoint(x: 50, y: y + depth))
    }
  }

  private func drawColor(_ context: inout GraphicsContext) {
    let ink = Color(red: 0.13, green: 0.15, blue: 0.30)
    let shade = Color(red: 0.80, green: 0.85, blue: 0.97)
    let blush = Color(red: 1.0, green: 0.62, blue: 0.68)
    // Feet, antenna, then the two stacked units.
    context.fill(box(25, 84, 14, 9, 4), with: .color(ink))
    context.fill(box(61, 84, 14, 9, 4), with: .color(ink))
    context.fill(box(48, 9, 4, 13, 2), with: .color(ink))
    context.fill(dot(50, 9, 5.5), with: .color(blush))
    context.fill(box(12, 62, 76, 26, 10), with: .color(shade))
    context.fill(box(12, 19, 76, 46, 15), with: .color(.white))
    // Face.
    for x in [34.0, 66.0] {
      context.fill(dot(x, 39, 5.5), with: .color(ink))
      context.fill(dot(x + 1.8, 37, 1.8), with: .color(.white))
    }
    for x in [23.0, 77.0] { context.fill(dot(x, 49, 4.2), with: .color(blush)) }
    context.stroke(
      smile(y: 47, width: 15, depth: 12), with: .color(ink),
      style: StrokeStyle(lineWidth: 3.6, lineCap: .round))
    // Lights and vents.
    context.fill(dot(25, 76, 3.6), with: .color(Color(red: 0.20, green: 0.80, blue: 0.52)))
    context.fill(dot(36, 76, 3.6), with: .color(Color(red: 1.0, green: 0.76, blue: 0.25)))
    context.fill(box(52, 74, 25, 4, 2), with: .color(ink.opacity(0.35)))
  }

  private func drawGlyph(_ context: inout GraphicsContext) {
    context.fill(box(46, 4, 8, 16, 4), with: .color(.black))
    context.fill(box(6, 16, 88, 50, 17), with: .color(.black))
    context.fill(box(6, 72, 88, 22, 10), with: .color(.black))
    context.blendMode = .destinationOut
    for x in [32.0, 68.0] { context.fill(dot(x, 36, 7), with: .color(.black)) }
    context.stroke(
      smile(y: 47, width: 22, depth: 16), with: .color(.black),
      style: StrokeStyle(lineWidth: 6.5, lineCap: .round))
    context.fill(dot(24, 83, 5), with: .color(.black))
  }
}

/// The mascot on its rounded background, with the margin macOS app icons have.
struct AppIconArt: View {
  var body: some View {
    GeometryReader { area in
      let side = area.size.width
      RoundedRectangle(cornerRadius: side * 0.182, style: .continuous)
        .fill(
          LinearGradient(
            colors: [
              Color(red: 0.49, green: 0.67, blue: 1.0), Color(red: 0.42, green: 0.40, blue: 0.95),
            ], startPoint: .top, endPoint: .bottom)
        )
        .overlay(Mascot().padding(side * 0.06))
        .padding(side * 0.098)
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}
