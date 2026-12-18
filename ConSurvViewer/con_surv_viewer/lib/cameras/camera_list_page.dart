import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../l10n/generated/app_localizations.dart';
import '../servers/con_surv_server.dart';
import 'camera.dart';
import 'camera_api.dart';
import 'camera_view_page.dart';

/// Lists the cameras of a server one below the other. Every entry shows the current preview-image on the left and the
/// name and the state of the camera on the right; tapping it opens the live stream of the camera. Pulling the list
/// down loads the cameras and their previews again.
class CameraListPage extends StatefulWidget {
  const CameraListPage({super.key, required this.state, required this.server});

  final AppState state;

  final ConSurvServer server;

  @override
  State<CameraListPage> createState() => _CameraListPageState();
}

class _CameraListPageState extends State<CameraListPage> {
  late final CameraApi _api = widget.state.cameraApis(widget.server);

  late Future<List<Camera>> _cameras = _api.listCameras();

  Future<void> _reload() async {
    final Future<List<Camera>> cameras = _api.listCameras();
    setState(() => _cameras = cameras);
    try {
      await cameras;
    } on ConSurvApiException {
      // Shown by the list itself.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cameraListTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _reload,
          child: FutureBuilder<List<Camera>>(
            future: _cameras,
            builder: (BuildContext context, AsyncSnapshot<List<Camera>> snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return _buildMessage(<Widget>[
                  SelectableText('${l10n.cameraListLoadingFailed}: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: _reload, child: Text(l10n.tryAgain)),
                ]);
              }
              final List<Camera> cameras = snapshot.data!;
              if (cameras.isEmpty) {
                return _buildMessage(<Widget>[Text(l10n.noCameras)]);
              }
              return ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: cameras.length,
                itemBuilder: (BuildContext context, int index) => CameraListEntry(
                  camera: cameras[index],
                  api: _api,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (BuildContext context) =>
                          CameraViewPage(state: widget.state, server: widget.server, camera: cameras[index]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// A message in the middle of the page which can still be pulled down to load again.
  Widget _buildMessage(List<Widget> children) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: <Widget>[Column(children: children)],
    );
  }
}

/// An entry of the camera-list: the preview-image on the left, the name and the state of the camera on the right.
class CameraListEntry extends StatefulWidget {
  const CameraListEntry({super.key, required this.camera, required this.api, required this.onTap});

  static const double previewWidth = 160;

  static const double previewHeight = 90;

  final Camera camera;

  final CameraApi api;

  final VoidCallback onTap;

  @override
  State<CameraListEntry> createState() => _CameraListEntryState();
}

class _CameraListEntryState extends State<CameraListEntry> {
  late final Future<Uint8List> _preview = widget.api.loadPreview(widget.camera.id);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final String state = switch (widget.camera.state) {
      CameraState.idle => l10n.cameraStateIdle,
      CameraState.currentlyRecording => l10n.cameraStateRecording,
      CameraState.unavailable => l10n.cameraStateUnavailable,
      CameraState.unknown => l10n.cameraStateUnknown,
    };
    return InkWell(
      onTap: widget.onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: <Widget>[
            SizedBox(
              width: CameraListEntry.previewWidth,
              height: CameraListEntry.previewHeight,
              child: ClipRRect(borderRadius: BorderRadius.circular(8), child: _buildPreview(l10n)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(widget.camera.name, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('${l10n.cameraStateLabel}: $state'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(AppLocalizations l10n) {
    final ColoredBox placeholder = ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest);
    return FutureBuilder<Uint8List>(
      future: _preview,
      builder: (BuildContext context, AsyncSnapshot<Uint8List> snapshot) {
        if (snapshot.hasError) {
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[placeholder, Center(child: Icon(Icons.videocam_off, semanticLabel: l10n.previewNotAvailable))],
          );
        }
        if (!snapshot.hasData) {
          return placeholder;
        }
        return Image.memory(
          snapshot.data!,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          // Shows the placeholder until the image is decoded.
          frameBuilder: (BuildContext context, Widget child, int? frame, bool wasSynchronouslyLoaded) =>
              frame == null ? placeholder : child,
          errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) => placeholder,
        );
      },
    );
  }
}
