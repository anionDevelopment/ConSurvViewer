import 'con_surv_server.dart';

/// The major-version of the api of ConSurv which the app uses.
const int conSurvApiMajorVersion = 3;

/// The name of the http-header in which ConSurv expects the access-token.
const String accessTokenHeaderName = 'X-AccessToken';

/// The uri of [relativePath] (for example "CameraController/Cameras") in the api of [server], or null if the url of the
/// server is not a valid http- or https-url. The path of the url of the server is kept, so a server can be located below
/// a path.
Uri? conSurvApiUri(ConSurvServer server, String relativePath) {
  final Uri? baseUri = Uri.tryParse(server.url);
  if (baseUri == null || !(baseUri.isScheme('http') || baseUri.isScheme('https')) || baseUri.host.isEmpty) {
    return null;
  }
  final String basePath = baseUri.path.endsWith('/') ? baseUri.path.substring(0, baseUri.path.length - 1) : baseUri.path;
  return baseUri.replace(path: '$basePath/API/v$conSurvApiMajorVersion/$relativePath');
}
