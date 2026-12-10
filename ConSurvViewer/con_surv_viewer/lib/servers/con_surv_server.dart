/// A ConSurv-server which the user configured in the app: where it is located and with which access-token the app
/// authenticates there.
///
/// Instances are immutable; a change of a server is stored as a new instance with the same [id] (see
/// [ConSurvServer.copyWith]).
class ConSurvServer {
  const ConSurvServer({required this.id, required this.name, required this.url, required this.accessToken});

  /// Identifies the server inside the app. It is generated when the server is added and never changes, so that a
  /// server keeps its identity when its name or its url is changed.
  final String id;

  /// The name under which the user wants to see the server.
  final String name;

  /// The base-url of the server, for example "https://surveillance.example.com".
  final String url;

  /// The access-token which the user generated on the settings-page of the web-ui of the server. It is a secret, so
  /// it is never shown in a list and it is stored encrypted (see [PersistentServerRepository]).
  final String accessToken;

  ConSurvServer copyWith({String? name, String? url, String? accessToken}) {
    return ConSurvServer(
      id: id,
      name: name ?? this.name,
      url: url ?? this.url,
      accessToken: accessToken ?? this.accessToken,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ConSurvServer &&
        other.id == id &&
        other.name == name &&
        other.url == url &&
        other.accessToken == accessToken;
  }

  @override
  int get hashCode => Object.hash(id, name, url, accessToken);
}
