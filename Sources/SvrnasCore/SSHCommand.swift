import Foundation

public enum SSHCommand {
  public static let serverIDVariable = "SVRNAS_SERVER_ID"

  /// Shown when ssh itself fails, since its own message doesn't say where to fix it.
  static let help = """
    If it says Permission denied, the server refused the username, password or key saved in Svrnas. \
    To enter it again, open Svrnas and click the pencil next to this server.
    """

  /// At a prompt: the login, then the help when ssh failed (255).
  static let promptScript = """
    /usr/bin/ssh "$@"
    code=$?
    [ $code -eq 255 ] && printf '\\n\(help)\\n'
    exit $code
    """

  // Closes the tab after a normal logout, but keeps it when ssh itself failed (255) so the reason stays readable.
  static let script = """
    /usr/bin/ssh "$@"
    [ $? -eq 255 ] || exit 0
    printf '\\nThe connection ended or could not be made. \(help)\\n\\nPress Return to close this tab.'
    read -r _
    """

  static let program = "/usr/bin/ssh"

  /// The command for a new tab.
  static func tabCommand(for server: Server) -> [String] {
    ["/bin/sh", "-c", script, "ssh"] + arguments(for: server)
  }

  /// The line typed at a prompt: clears what is there, and starts with a space to stay out of the shell's history.
  static func promptLine(for server: Server, app: String) -> String {
    let quoted = "'" + app.replacingOccurrences(of: "'", with: #"'\''"#) + "'"
    return "\u{15} \(quoted) connect \(server.id.uuidString)\r"
  }

  /// Turns this process into a shell that runs the server's ssh login. Returns only by throwing.
  public static func become(_ server: Server, askpass: String) throws -> Never {
    for setting in environment(for: server, askpass: askpass) {
      let pair = setting.split(separator: "=", maxSplits: 1).map(String.init)
      setenv(pair[0], pair[1], 1)
    }
    let command = ["/bin/sh", "-c", promptScript, "ssh"] + arguments(for: server)
    var arguments = command.map { strdup($0) }
    arguments.append(nil)
    execv(command[0], arguments)
    throw UserError("ssh couldn't start: \(String(cString: strerror(errno)))")
  }

  static func arguments(for server: Server) -> [String] {
    var ssh = [
      "-l", server.username, "-p", String(server.port),
      // First visit trusts the server; a changed identity later is refused.
      "-o", "StrictHostKeyChecking=accept-new",
    ]
    if let key = server.keyPath {
      ssh += [
        // ssh expands % codes in key paths.
        "-i", key.replacingOccurrences(of: "%", with: "%%"), "-o", "IdentitiesOnly=yes",
        "-o", "AddKeysToAgent=yes", "-o", "UseKeychain=yes",
      ]
    } else {
      ssh += [
        // Ignoring ~/.ssh/config keeps a jump host from being offered this server's password.
        "-F", "none", "-o", "PubkeyAuthentication=no", "-o", "NumberOfPasswordPrompts=1",
        "-o", "PreferredAuthentications=password,keyboard-interactive",
      ]
    }
    return ssh + ["--", server.address]
  }

  /// ssh runs the app itself to get the password; only the server's id travels in the environment.
  public static func environment(for server: Server, askpass: String) -> [String] {
    guard server.keyPath == nil else { return [] }
    return [
      "SSH_ASKPASS=\(askpass)", "SSH_ASKPASS_REQUIRE=force",
      "\(serverIDVariable)=\(server.id.uuidString)",
    ]
  }

  /// Answers ssh's question. Anything but a password question (a one-time code, say) gets no answer.
  public static func answer(prompt: String, server: Server, keychain: Keychain = Keychain())
    throws -> String
  {
    try answer(
      prompt: prompt, server: server, asker: RunningProgram(pid: getppid()), keychain: keychain)
  }

  static func answer(
    prompt: String, server: Server, asker: RunningProgram?, keychain: Keychain
  ) throws -> String {
    // The Keychain trusts Svrnas, so without this any program could start Svrnas and be given the password.
    guard asker == RunningProgram(path: program, arguments: [program] + arguments(for: server))
    else { throw UserError("Only a login started by Svrnas can use the saved password.") }
    guard prompt.localizedCaseInsensitiveContains("password") else {
      throw UserError("This server asked for something other than a password: \(prompt)")
    }
    return try keychain.password(for: server.id)
  }
}
