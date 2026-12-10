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

/// The result of the check whether a configured ConSurv-server can be used by the app.
class ServerStatus {
  const ServerStatus._(this.state, this.message);

  static const ServerStatus checking = ServerStatus._(ServerState.checking, '');

  static const ServerStatus available = ServerStatus._(ServerState.available, '');

  factory ServerStatus.accessFailed(String message) => ServerStatus._(ServerState.accessFailed, message);

  factory ServerStatus.unreachable(String message) => ServerStatus._(ServerState.unreachable, message);

  final ServerState state;

  /// Describes why the check failed. It is empty if the check did not fail.
  final String message;

  bool get isAvailable => state == ServerState.available;
}
