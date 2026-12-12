import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'server_status.dart';

/// Shows the [ServerStatus] of a server as an icon: a green check-mark if the server is available, a yellow warning if
/// it does not accept the access-token or the tls-connection failed, a red cross if it is not reachable and a grey
/// clock while it is checked. Pressing the icon of a failed check shows the complete error, which can be copied.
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
    final Icon statusIcon = Icon(icon, color: color, semanticLabel: description);
    // Every state takes the size of a button, so that the servers of a list stay aligned.
    return SizedBox.square(
      dimension: kMinInteractiveDimension,
      child: status.message.isEmpty
          ? Tooltip(message: description, child: Center(child: statusIcon))
          : IconButton(tooltip: description, icon: statusIcon, onPressed: () => _showError(context, description)),
    );
  }

  Future<void> _showError(BuildContext context, String description) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(description),
        content: SingleChildScrollView(child: SelectableText(status.message)),
        actions: <Widget>[
          TextButton(onPressed: () => Clipboard.setData(ClipboardData(text: status.message)), child: const Text('Copy')),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
        ],
      ),
    );
  }
}
