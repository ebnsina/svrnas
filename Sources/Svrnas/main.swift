import AppKit
import SvrnasCore

// ssh starts this same program to ask for the password; see SSHCommand.environment.
if let id = ProcessInfo.processInfo.environment[SSHCommand.serverIDVariable] {
  do {
    print(try SSHCommand.answer(prompt: CommandLine.arguments.dropFirst().joined(), serverID: id))
    exit(0)
  } catch {
    FileHandle.standardError.write(Data("Svrnas: \(error.localizedDescription)\n".utf8))
    exit(1)
  }
}

// Typed at a prompt in Rex by Rex.tab: this process becomes the server's ssh login.
if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "connect" {
  do {
    let store = ServerStore()
    if let error = store.loadError { throw error }
    guard let server = store.servers.first(where: { $0.id.uuidString == CommandLine.arguments[2] }),
      let program = Bundle.main.executablePath
    else { throw UserError("This server is no longer saved in Svrnas.") }
    try SSHCommand.become(server, askpass: program)
  } catch {
    FileHandle.standardError.write(Data("Svrnas: \(error.localizedDescription)\n".utf8))
    exit(1)
  }
}

let delegate = AppDelegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.setActivationPolicy(.accessory)
NSApplication.shared.run()
