/// What Rex says a terminal pane is running.
struct PaneStatus: Decodable {
  struct Program: Decodable {
    let pid: Int
    let argv0: String?
  }
  /// The program the pane was started with.
  let child: Program?
  /// The program that has the keyboard.
  let foreground: Program?

  /// Only the login shell of a normal pane has a leading dash, so scripts and Svrnas's own tabs never count.
  var isAtPrompt: Bool {
    ["-zsh", "-bash", "-fish"].contains(foreground?.argv0)
  }

  /// `processes` is ps output: process id, parent id and command on each line. The whole command must match,
  /// since the pane may since have been used for another server.
  func isConnected(to server: Server, processes: String) -> Bool {
    let command = ([SSHCommand.program] + SSHCommand.arguments(for: server)).joined(separator: " ")
    return processes.split(separator: "\n").contains { line in
      let parts = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true)
      guard parts.count == 3, parts[2].drop(while: { $0 == " " }) == command,
        let pid = Int(parts[0]), let parent = Int(parts[1])
      else { return false }
      // ssh runs under a small shell: the foreground program at a prompt, the pane's own in Svrnas's tab.
      // Versions before 1.7 ran ssh itself at a prompt.
      return pid == foreground?.pid || parent == foreground?.pid || parent == child?.pid
    }
  }
}
