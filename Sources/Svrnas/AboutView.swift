import SwiftUI

struct AboutView: View {
  let close: () -> Void
  private let version =
    Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String

  var body: some View {
    VStack(spacing: 4) {
      AppIconArt().frame(width: 104, height: 104)
      Text("Svrnas").font(.title2.bold())
      if let version { Text("Version \(version)").foregroundStyle(.secondary) }
      Text("Your servers, one click away.").padding(.top, 8)
      Text("Built by Ebn Sina").fontWeight(.medium).padding(.top, 8)
    }
    .frame(maxWidth: .infinity)
    .padding(.vertical, 8)

    HStack {
      Spacer()
      Button("Done", action: close).keyboardShortcut(.defaultAction)
    }
    .background {
      Button("", action: close).keyboardShortcut(.cancelAction).opacity(0).accessibilityHidden(true)
    }
  }
}
