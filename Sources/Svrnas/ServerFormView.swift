import SvrnasCore
import SwiftUI

struct ServerFormView: View {
  let model: PanelModel
  @Binding var form: ServerForm
  @State private var confirmingDelete = false
  @State private var showsPassword = false
  @FocusState private var addressFocused: Bool

  var body: some View {
    Text(form.editing == nil ? "New Server" : "Edit Server").font(.headline)

    HStack(alignment: .bottom, spacing: 8) {
      field("Address") {
        TextField("Address", text: $form.address, prompt: Text("IP or hostname"))
          .focused($addressFocused)
      }
      field("Port") { TextField("Port", text: $form.port) }.frame(width: 64)
    }
    field("Name") { TextField("Name", text: $form.name, prompt: Text("Same as the address")) }
    field("Username") { TextField("Username", text: $form.username, prompt: Text("root")) }

    Picker("Log in with", selection: $form.usesKey) {
      Text("Password").tag(false)
      Text("SSH key").tag(true)
    }
    .pickerStyle(.segmented)
    .labelsHidden()

    if form.usesKey {
      if form.pastesKey {
        field("Private key", link: "Use a file instead", action: { form.pastesKey = false }) {
          TextEditor(text: $form.keyText)
            .font(.system(size: 11, design: .monospaced))
            .autocorrectionDisabled()
            .scrollContentBackground(.hidden)
            .padding(6)
            .frame(height: 110)
            .background(.primary.opacity(0.06), in: .rect(cornerRadius: 6))
            .accessibilityLabel("Private key")
        }
        field("Save as, in your .ssh folder") {
          TextField("File name", text: $form.keyFileName, prompt: Text(form.suggestedKeyFileName))
        }
      } else {
        field("Key file", link: "Paste a key instead", action: { form.pastesKey = true }) {
          HStack {
            TextField("Key file", text: $form.keyPath, prompt: Text("~/.ssh/id_ed25519"))
            Button("Choose…") { if let path = model.chooseKey() { form.keyPath = path } }
          }
        }
      }
    } else {
      // The saved password is never shown, so there is nothing to show until one is typed.
      field(
        "Password",
        link: form.password.isEmpty ? nil : showsPassword ? "Hide password" : "Show password",
        action: { showsPassword.toggle() }
      ) {
        let prompt = Text(form.hasSavedPassword ? "Leave empty to keep the saved one" : "")
        if showsPassword {
          TextField("Password", text: $form.password, prompt: prompt).autocorrectionDisabled()
        } else {
          SecureField("Password", text: $form.password, prompt: prompt)
        }
      }
      if let warning = form.passwordWarning {
        Label(warning, systemImage: "exclamationmark.triangle")
          .font(.callout)
          .fixedSize(horizontal: false, vertical: true)
      }
    }

    ErrorText(message: model.error)
    actions.onAppear { addressFocused = true }
  }

  @ViewBuilder private var actions: some View {
    if confirmingDelete {
      HStack {
        Text("Delete this server?")
        Spacer()
        Button("Cancel") { confirmingDelete = false }.keyboardShortcut(.cancelAction)
        Button("Delete", role: .destructive, action: model.deleteEdited)
      }
    } else {
      HStack {
        if form.editing != nil {
          Button("Delete…", role: .destructive) { confirmingDelete = true }
        }
        Spacer()
        Button("Cancel", action: model.closeForm).keyboardShortcut(.cancelAction)
        Button("Save", action: model.saveForm).keyboardShortcut(.defaultAction)
      }
    }
  }

  /// `link` adds a text button at the end of the label's line.
  private func field(
    _ label: String, link: String? = nil, action: @escaping () -> Void = {},
    @ViewBuilder control: () -> some View
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(label).foregroundStyle(.secondary).accessibilityHidden(true)
        if let link {
          Spacer()
          Button(link, action: action).buttonStyle(.link)
        }
      }
      .font(.callout)
      control().textFieldStyle(.roundedBorder).labelsHidden()
    }
  }
}
