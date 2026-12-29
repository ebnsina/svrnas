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
      field("Key file") {
        HStack {
          TextField("Key file", text: $form.keyPath, prompt: Text("~/.ssh/id_ed25519"))
          Button("Choose…") { if let path = model.chooseKey() { form.keyPath = path } }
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

  private func field(_ label: String, @ViewBuilder control: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 4) {
      Text(label).font(.callout).foregroundStyle(.secondary).accessibilityHidden(true)
      control().textFieldStyle(.roundedBorder).labelsHidden()
    }
  }
}
