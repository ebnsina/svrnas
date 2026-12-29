import SvrnasCore
import SwiftUI

struct PanelView: View {
  @Bindable var model: PanelModel

  var body: some View {
    VStack(alignment: .leading, spacing: 12) {
      if model.showingAbout {
        AboutView { model.showingAbout = false }
      } else if let form = Binding($model.form) {
        ServerFormView(model: model, form: form)
      } else {
        ServerListView(model: model)
      }
    }
    .padding(12)
    .frame(width: 320)
  }
}

struct ErrorText: View {
  let message: String?

  var body: some View {
    if let message {
      Label(message, systemImage: "exclamationmark.triangle")
        .font(.callout)
        .foregroundStyle(.red)
        .fixedSize(horizontal: false, vertical: true)
        .textSelection(.enabled)
    }
  }
}
