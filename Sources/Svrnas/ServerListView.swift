import SvrnasCore
import SwiftUI

struct ServerListView: View {
  @Bindable var model: PanelModel
  @FocusState private var searchFocused: Bool
  private let rowHeight: CGFloat = 52
  private let rowSpacing: CGFloat = 2
  private let visibleRows = 7

  var body: some View {
    HStack(spacing: 8) {
      TextField("Find a server", text: $model.query)
        .textFieldStyle(.roundedBorder)
        .controlSize(.large)
        .focused($searchFocused)
        .onKeyPress(.downArrow) { model.moveSelection(by: 1); return .handled }
        .onKeyPress(.upArrow) { model.moveSelection(by: -1); return .handled }
        .onSubmit(model.connectSelected)
      Button { model.edit(nil) } label: { Image(systemName: "plus") }
        .controlSize(.large)
        .keyboardShortcut("n")
        .help("Add a server")
        .accessibilityLabel("Add a server")
    }
    .onAppear { searchFocused = true }
    .onChange(of: model.openCount) { searchFocused = true }

    ErrorText(message: model.store.loadError?.message ?? model.error)

    if model.results.isEmpty {
      emptyState
    } else {
      list
    }
    footer
  }

  private var footer: some View {
    HStack {
      if !model.store.servers.isEmpty {
        Text("^[\(model.store.servers.count) server](inflect: true)")
          .font(.callout)
          .foregroundStyle(.secondary)
      }
      Spacer()
      Menu {
        Toggle("Show in Dock", isOn: $model.showsInDock)
        Divider()
        Button("About Svrnas") { model.showingAbout = true }
        Button("Quit Svrnas") { NSApp.terminate(nil) }
      } label: {
        Image(systemName: "gearshape")
      }
      .menuStyle(.borderlessButton)
      .menuIndicator(.hidden)
      .fixedSize()
      .help("Settings")
      .accessibilityLabel("Settings")
    }
    .padding(.horizontal, 4)
  }

  @ViewBuilder private var emptyState: some View {
    if model.store.servers.isEmpty {
      if model.store.loadError == nil {
        VStack(spacing: 8) {
          AppIconArt().frame(width: 80, height: 80)
          Text("No servers yet").font(.headline)
          Text("Add one and it's a click away from here.").foregroundStyle(.secondary)
          Button("Add Server") { model.edit(nil) }.padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
      }
    } else {
      Text("No server matches “\(model.query)”.")
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }
  }

  private var listHeight: CGFloat {
    let rows = CGFloat(min(model.results.count, visibleRows))
    return rows * rowHeight + (rows - 1) * rowSpacing
  }

  private var list: some View {
    ScrollViewReader { scroll in
      ScrollView {
        VStack(spacing: rowSpacing) {
          ForEach(Array(model.results.enumerated()), id: \.element.id) { index, server in
            ServerRow(
              server: server, isSelected: index == model.selection,
              isConnecting: model.connecting == server.id,
              connect: { model.connect(server) }, edit: { model.edit(server) }
            )
            .frame(height: rowHeight)
            .onHover { if $0 { model.selection = index } }
          }
        }
      }
      .frame(height: listHeight)
      .onChange(of: model.selection) {
        if model.results.indices.contains(model.selection) {
          scroll.scrollTo(model.results[model.selection].id)
        }
      }
    }
  }
}

private struct ServerRow: View {
  let server: Server
  let isSelected: Bool
  let isConnecting: Bool
  let connect: () -> Void
  let edit: () -> Void

  var body: some View {
    HStack(spacing: 4) {
      Button(action: connect) {
        HStack(spacing: 10) {
          ServerTile(server: server)
          VStack(alignment: .leading, spacing: 2) {
            Text(server.name).fontWeight(.semibold)
            Text(verbatim: "\(server.username)@\(server.address)")
              .font(.callout)
              .foregroundStyle(.secondary)
          }
          .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      .accessibilityLabel("Connect to \(server.name)")

      if isConnecting {
        ProgressView().controlSize(.small).frame(width: 28)
      } else {
        // Quiet until its row is selected, but always there for the mouse and VoiceOver.
        Button(action: edit) {
          Image(systemName: "pencil")
            .foregroundStyle(isSelected ? .secondary : .quaternary)
            .frame(width: 28, height: 28)
            .contentShape(.rect)
        }
        .help("Edit \(server.name)")
        .accessibilityLabel("Edit \(server.name)")
      }
    }
    .buttonStyle(.plain)
    .padding(.horizontal, 8)
    .background(
      isSelected ? AnyShapeStyle(.quaternary) : AnyShapeStyle(.clear), in: .rect(cornerRadius: 10))
  }
}

/// The first letter of the name on a color that stays with the server.
private struct ServerTile: View {
  let server: Server
  private static let colors: [Color] = [.blue, .purple, .pink, .orange, .teal, .indigo, .green, .red]

  var body: some View {
    Text(server.name.prefix(1).uppercased())
      .font(.system(size: 16, weight: .bold, design: .rounded))
      .foregroundStyle(.white)
      .frame(width: 34, height: 34)
      .background(
        Self.colors[Int(server.id.uuid.0) % Self.colors.count].gradient, in: .rect(cornerRadius: 9)
      )
      .accessibilityHidden(true)
  }
}
