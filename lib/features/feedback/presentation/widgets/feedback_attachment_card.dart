import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_audio_player_card.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_video_player_card.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:url_launcher/url_launcher.dart';

class FeedbackAttachmentCard extends StatelessWidget {
  const FeedbackAttachmentCard({required this.feedback, super.key});

  final FeedbackEntity feedback;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final mediaUrl = feedback.mediaUrl;
    if (mediaUrl == null || mediaUrl.isEmpty) {
      return const SizedBox.shrink();
    }

    final mediaMimeType = feedback.mediaMimeType ?? '';
    final isImage =
        feedback.type == 'gallery' || mediaMimeType.startsWith('image/');
    final isVideo =
        feedback.type == 'video' || mediaMimeType.startsWith('video/');
    final isAudio =
        feedback.type == 'voice' || mediaMimeType.startsWith('audio/');

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.feedbackDetailAttachmentTitle,
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (feedback.mediaFileName != null) ...[
                      6.vertSpacing,
                      Text(
                        feedback.mediaFileName!,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: () {
                  unawaited(
                    launchUrl(
                      Uri.parse(mediaUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  );
                },
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(context.l10n.feedbackDetailOpenExternal),
              ),
            ],
          ),
          16.vertSpacing,
          if (isImage)
            AspectRatio(
              aspectRatio: 4 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: InteractiveViewer(
                  child: Image.network(
                    mediaUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) {
                        return child;
                      }

                      return Center(
                        child: CircularProgressIndicator.adaptive(
                          value: loadingProgress.expectedTotalBytes == null
                              ? null
                              : loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!,
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Center(
                        child: Text(
                          context.l10n.feedbackFormSubmissionError,
                          style: context.textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      );
                    },
                  ),
                ),
              ),
            )
          else if (isVideo)
            FeedbackVideoPlayerCard(videoUrl: mediaUrl)
          else if (isAudio)
            FeedbackAudioPlayerCard(audioUrl: mediaUrl)
          else
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  unawaited(
                    launchUrl(
                      Uri.parse(mediaUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  );
                },
                icon: const Icon(Icons.attach_file_rounded),
                label: Text(context.l10n.feedbackSummaryOpenAttachment),
              ),
            ),
        ],
      ),
    );
  }
}
