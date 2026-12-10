import 'package:flutter/material.dart';

import 'server_status.dart';

/// Shows the [ServerStatus] of a server as an icon: a green check-mark if the server is available, a yellow warning if
/// it does not accept the access-token or the tls-connection failed, a red cross if it is not reachable and a grey
/// clock while it is checked. The reason of a failed check is shown as tooltip.
///
/// The colors are fixed instead of being taken from the color-scheme, because they carry a meaning (green, yellow and
/// red) which has to be the same in the light and in the dark theme.
class ServerStatusIndicator extends StatelessWidget {
  const ServerStatusIndicator({super.key, required this.status});

  static const Color availableColor = Color(0xFF2E7D32);
  static const Color accessFailedColor = Color(0xFFF9A825);
  static const Color unreachableColor = Color(0xFFC62828);
  static const Color checkingColor = Color(0xFF9E9E9E);

  final ServerStatus status;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, String description) = switch (status.state) {
      ServerState.available => (Icons.check_circle, availableColor, 'Available'),
      ServerState.accessFailed => (Icons.warning, accessFailedColor, 'Access-token not accepted or tls-problem'),
      ServerState.unreachable => (Icons.cancel, unreachableColor, 'Not reachable'),
      ServerState.checking => (Icons.schedule, checkingColor, 'Checking'),
    };
    return Tooltip(
      message: status.message.isEmpty ? description : '$description: ${status.message}',
      child: Icon(icon, color: color, semanticLabel: description),
    );
  }
}
