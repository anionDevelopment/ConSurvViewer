/// The possible results of the check whether a configured ConSurv-server can be used by the app.
enum ServerState {
  /// The check is still running.
  checking,

  /// The server is reachable and accepts the access-token.
  available,

  /// The server is reachable, but it does not accept the access-token, or the tls-connection to it could not be
  /// established (for example because its certificate is not trusted).
  accessFailed,

  /// The server is not reachable.
  unreachable,
}

/// Why the check of a server failed. The user-interface translates it; what belongs to it (a status-code, an error) is
/// held by [ServerStatus.detail].
enum ServerProblem { invalidUrl, accessTokenNotAccepted, unexpectedStatus, tls, timeout, notReachable, requestFailed }

/// The result of the check whether a configured ConSurv-server can be used by the app.
class ServerStatus {
  const ServerStatus._(this.state, this.problem, this.detail);

  static const ServerStatus checking = ServerStatus._(ServerState.checking, null, '');

  static const ServerStatus available = ServerStatus._(ServerState.available, null, '');

  factory ServerStatus.accessFailed(ServerProblem problem, String detail) => ServerStatus._(ServerState.accessFailed, problem, detail);

  factory ServerStatus.unreachable(ServerProblem problem, String detail) => ServerStatus._(ServerState.unreachable, problem, detail);

  final ServerState state;

  /// Why the check failed, or null if it did not fail.
  final ServerProblem? problem;

  /// What belongs to [problem], for example the received status-code or the error. It is not translated and it is empty
  /// if the check did not fail.
  final String detail;

  bool get isAvailable => state == ServerState.available;
}
