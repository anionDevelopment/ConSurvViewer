import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../l10n/generated/app_localizations.dart';
import 'camera_api.dart';

/// Creates the widget which plays a live stream. The app plays it with [LiveStreamPlayer]; a test replaces it by a
/// widget which needs no platform-video-player.
typedef LiveStreamBuilder = Widget Function(BuildContext context, LiveStreamSource source);

/// Plays a live stream (HLS) as soon as it is shown and stops when it is removed.
class LiveStreamPlayer extends StatefulWidget {
  const LiveStreamPlayer({super.key, required this.source});

  final LiveStreamSource source;

  /// The [LiveStreamBuilder] of the app.
  static Widget build(BuildContext context, LiveStreamSource source) => LiveStreamPlayer(source: source);

  @override
  State<LiveStreamPlayer> createState() => _LiveStreamPlayerState();
}

class _LiveStreamPlayerState extends State<LiveStreamPlayer> {
  late final VideoPlayerController _controller = VideoPlayerController.networkUrl(
    widget.source.uri,
    httpHeaders: widget.source.headers,
  );

  @override
  void initState() {
    super.initState();
    _controller.initialize().then((_) {
      if (mounted) {
        _controller.play();
      }
    }).catchError((Object _) {
      // The error is reported by the controller (see its value), which the build-method observes.
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: _controller,
      builder: (BuildContext context, VideoPlayerValue value, Widget? child) {
        if (value.hasError) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: SelectableText('${AppLocalizations.of(context)!.liveStreamPlaybackFailed}: ${value.errorDescription ?? ''}'),
            ),
          );
        }
        if (!value.isInitialized) {
          return const Center(child: CircularProgressIndicator());
        }
        return Center(
          child: AspectRatio(aspectRatio: value.aspectRatio, child: VideoPlayer(_controller)),
        );
      },
    );
  }
}
