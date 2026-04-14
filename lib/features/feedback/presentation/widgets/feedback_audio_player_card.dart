import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class FeedbackAudioPlayerCard extends StatefulWidget {
  const FeedbackAudioPlayerCard({required this.audioUrl, super.key});

  final String audioUrl;

  @override
  State<FeedbackAudioPlayerCard> createState() =>
      _FeedbackAudioPlayerCardState();
}

class _FeedbackAudioPlayerCardState extends State<FeedbackAudioPlayerCard> {
  final AudioPlayer _player = AudioPlayer();
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;

  bool _isLoading = false;
  bool _hasError = false;
  PlayerState _playerState = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _playerStateSubscription = _player.onPlayerStateChanged.listen((state) {
      if (!mounted) {
        return;
      }

      setState(() {
        _playerState = state;
      });
    });
    _positionSubscription = _player.onPositionChanged.listen((position) {
      if (!mounted) {
        return;
      }

      setState(() {
        _position = position;
      });
    });
    _durationSubscription = _player.onDurationChanged.listen((duration) {
      if (!mounted) {
        return;
      }

      setState(() {
        _duration = duration;
      });
    });
  }

  @override
  void dispose() {
    unawaited(_player.dispose());
    unawaited(_playerStateSubscription?.cancel());
    unawaited(_positionSubscription?.cancel());
    unawaited(_durationSubscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final isPlaying = _playerState == PlayerState.playing;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52.w,
                height: 52.w,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: colorScheme.primary,
                  size: 28.w,
                ),
              ),
              14.horizSpacing,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isPlaying
                          ? context.l10n.feedbackDetailAudioPause
                          : context.l10n.feedbackDetailAudioPlay,
                      style: context.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    4.vertSpacing,
                    Text(
                      _hasError
                          ? context.l10n.feedbackDetailAudioError
                          : _isLoading
                          ? context.l10n.feedbackDetailAudioLoading
                          : context.l10n.feedbackDetailAudioReady,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                onPressed: _isLoading ? null : _handlePrimaryAction,
                child: Text(
                  isPlaying
                      ? context.l10n.feedbackDetailAudioPause
                      : context.l10n.feedbackDetailAudioPlay,
                ),
              ),
            ],
          ),
          16.vertSpacing,
          SliderTheme(
            data: SliderTheme.of(context).copyWith(trackHeight: 3.h),
            child: Slider(
              value: _duration.inMilliseconds == 0
                  ? 0
                  : _position.inMilliseconds
                        .clamp(0, _duration.inMilliseconds)
                        .toDouble(),
              max: _duration.inMilliseconds == 0
                  ? 1
                  : _duration.inMilliseconds.toDouble(),
              onChanged: _duration.inMilliseconds == 0
                  ? null
                  : (value) {
                      unawaited(
                        _player.seek(Duration(milliseconds: value.round())),
                      );
                    },
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(_position),
                style: context.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                _formatDuration(_duration),
                style: context.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handlePrimaryAction() async {
    if (_playerState == PlayerState.playing) {
      await _player.pause();
      return;
    }

    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      if (_playerState == PlayerState.paused) {
        await _player.resume();
      } else {
        await _player.play(UrlSource(widget.audioUrl));
      }
    } on Object {
      if (!mounted) {
        return;
      }

      setState(() {
        _hasError = true;
      });
    } finally {
      if (!mounted) {
        return;
      }

      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
