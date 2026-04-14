import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:video_player/video_player.dart';

class FeedbackVideoPlayerCard extends StatefulWidget {
  const FeedbackVideoPlayerCard({required this.videoUrl, super.key});

  final String videoUrl;

  @override
  State<FeedbackVideoPlayerCard> createState() =>
      _FeedbackVideoPlayerCardState();
}

class _FeedbackVideoPlayerCardState extends State<FeedbackVideoPlayerCard> {
  late final VideoPlayerController _controller;
  late final Future<void> _initializeFuture;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
    _initializeFuture = _controller.initialize().catchError((_) {
      if (!mounted) {
        return;
      }

      setState(() {
        _hasError = true;
      });
    });
    _controller.setLooping(false);
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: FutureBuilder<void>(
        future: _initializeFuture,
        builder: (context, snapshot) {
          if (_hasError || snapshot.hasError) {
            return SizedBox(
              height: 180.h,
              child: Center(
                child: Text(
                  context.l10n.feedbackDetailVideoError,
                  style: context.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState != ConnectionState.done) {
            return SizedBox(
              height: 180.h,
              child: const Center(
                child: CircularProgressIndicator.adaptive(),
              ),
            );
          }

          return Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio == 0
                      ? 16 / 9
                      : _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
              ),
              14.vertSpacing,
              Row(
                children: [
                  FilledButton.icon(
                    onPressed: _togglePlayback,
                    icon: Icon(
                      _controller.value.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      _controller.value.isPlaying
                          ? context.l10n.feedbackDetailAudioPause
                          : context.l10n.feedbackDetailAudioPlay,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _formatDuration(_controller.value.position),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  void _togglePlayback() {
    if (_controller.value.isPlaying) {
      unawaited(_controller.pause());
      return;
    }

    unawaited(_controller.play());
  }

  void _handleControllerChanged() {
    if (!mounted) {
      return;
    }

    setState(() {});
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
