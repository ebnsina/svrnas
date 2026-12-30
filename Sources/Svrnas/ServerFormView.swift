import SvrnasCore
import SwiftUI

struct ServerFormView: View {
  let model: PanelModel
  @Binding var form: ServerForm
  @State private var confirmingDelete = false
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
        field("Private key", switchTo: "Use a file instead") {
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
        field("Key file", switchTo: "Paste a key instead") {
          HStack {
            TextField("Key file", text: $form.keyPath, prompt: Text("~/.ssh/id_ed25519"))
            Button("Choose…") { if let path = model.chooseKey() { form.keyPath = path } }
          }
        }
      }
    } else {
      field("Password") {
        SecureField(
          "Password", text: $form.password,
          prompt: Text(form.hasSavedPassword ? "Leave empty to keep the saved one" : ""))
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

  /// `switchTo` adds a link that swaps between choosing a key file and pasting a key.
  private func field(
    _ label: String, switchTo other: String? = nil, @ViewBuilder control: () -> some View
  ) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      HStack {
        Text(label).foregroundStyle(.secondary).accessibilityHidden(true)
        if let other {
          Spacer()
          Button(other) { form.pastesKey.toggle() }.buttonStyle(.link)
        }
      }
      .font(.callout)
      control().textFieldStyle(.roundedBorder).labelsHidden()
    }
  }
}
