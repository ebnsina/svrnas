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
      Image(systemName: "magnifyingglass")
        .foregroundStyle(.secondary)
        .accessibilityHidden(true)
      TextField("Find a server", text: $model.query)
        .textFieldStyle(.plain)
        .focused($searchFocused)
        .onKeyPress(.downArrow) { model.moveSelection(by: 1); return .handled }
        .onKeyPress(.upArrow) { model.moveSelection(by: -1); return .handled }
        .onSubmit(model.connectSelected)
      Button { model.edit(nil) } label: {
        Image(systemName: "plus")
          .foregroundStyle(.secondary)
          .frame(width: 28, height: 28)
          .contentShape(.rect)
      }
      .buttonStyle(.plain)
      .keyboardShortcut("n")
      .help("Add a server")
      .accessibilityLabel("Add a server")
    }
    .font(.system(size: 16))
    .padding(.leading, 8)
    .padding(.trailing, 4)
    .onAppear(perform: focusSearch)
    .onChange(of: model.openCount, focusSearch)

    ErrorText(message: model.store.loadError?.message ?? model.error)

    if model.results.isEmpty {
      emptyState
    } else {
      list
    }
    footer
  }

  // Reopening the panel gives the keyboard to the first control macOS picks, so take it back once that is done.
  private func focusSearch() {
    searchFocused = false
    Task { searchFocused = true }
  }

  private var footer: some View {
    HStack {
      if !model.store.servers.isEmpty {
        Text("^[\(model.store.servers.count) server](inflect: true)")
          .font(.caption)
          .foregroundStyle(.secondary)
      }
      Spacer()
      Menu {
        Picker("Show Svrnas in", selection: $model.placement) {
          ForEach(Placement.allCases, id: \.self) { Text($0.title) }
        }
        .pickerStyle(.inline)
        Divider()
        Button("About Svrnas") { model.showingAbout = true }
        Button("Quit Svrnas") { NSApp.terminate(nil) }
      } label: {
        Image(systemName: "gearshape").foregroundStyle(.secondary)
      }
      .menuStyle(.borderlessButton)
      .menuIndicator(.hidden)
      .fixedSize()
      .help("Settings")
      .accessibilityLabel("Settings")
    }
    .padding(.horizontal, 8)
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
              connect: { model.connect(server) }, edit: { model.edit(server) },
              select: { model.selection = index }
            )
            .frame(height: rowHeight)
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
  let select: () -> Void
  @FocusState private var isFocused: Bool

  var body: some View {
    HStack(spacing: 4) {
      Button(action: connect) {
        HStack(spacing: 10) {
          ServerTile(server: server)
          VStack(alignment: .leading, spacing: 1) {
            Text(server.name).font(.system(size: 14, weight: .medium))
            Text(verbatim: "\(server.username)@\(server.address)")
              .font(.system(size: 12))
              .foregroundStyle(.secondary)
          }
          .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .contentShape(.rect)
      }
      // The row's highlight follows the keyboard, so the system's frame around part of it isn't needed.
      .focused($isFocused)
      .focusEffectDisabled()
      .accessibilityLabel("Connect to \(server.name)")
      .accessibilityAction(named: "Edit", edit)

      if isConnecting {
        ProgressView().controlSize(.small).frame(width: 28)
      } else if isSelected {
        Button(action: edit) {
          Image(systemName: "pencil")
            .foregroundStyle(.secondary)
            .frame(width: 28, height: 28)
            .contentShape(.rect)
        }
        .help("Edit \(server.name)")
        .accessibilityLabel("Edit \(server.name)")
      }
    }
    .buttonStyle(.plain)
    .padding(.horizontal, 8)
    .background(.primary.opacity(isSelected ? 0.09 : 0), in: .rect(cornerRadius: 10))
    .onHover { if $0 { select() } }
    .onChange(of: isFocused) { if isFocused { select() } }
    .contextMenu {
      Button("Connect", action: connect)
      Button("Edit…", action: edit)
    }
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
