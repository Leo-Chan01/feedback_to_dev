import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_detail_chip.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class FeedbackDetailHeaderCard extends StatelessWidget {
  const FeedbackDetailHeaderCard({required this.feedback, super.key});

  final FeedbackEntity feedback;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final statusColor = switch (feedback.status) {
      'resolved' => colorScheme.primary,
      'in_progress' => colorScheme.tertiary,
      _ => colorScheme.error,
    };
    final priorityColor = switch (feedback.priority) {
      'critical' => colorScheme.error,
      'high' => colorScheme.tertiary,
      'medium' => colorScheme.primary,
      _ => colorScheme.secondary,
    };
    final statusLabel = switch (feedback.status) {
      'resolved' => context.l10n.feedbackStatusResolved,
      'in_progress' => context.l10n.feedbackStatusInProgress,
      _ => context.l10n.feedbackStatusPending,
    };
    final priorityLabel = switch (feedback.priority) {
      'critical' => context.l10n.feedbackPriorityCritical,
      'high' => context.l10n.feedbackPriorityHigh,
      'medium' => context.l10n.feedbackPriorityMedium,
      _ => context.l10n.feedbackPriorityLow,
    };
    final typeLabel = switch (feedback.type) {
      'voice' => context.l10n.feedbackFormTypeVoice,
      'video' => context.l10n.feedbackFormTypeVideo,
      'gallery' => context.l10n.feedbackFormTypeGallery,
      _ => context.l10n.feedbackFormTypeText,
    };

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
          Wrap(
            spacing: 10.w,
            runSpacing: 10.h,
            children: [
              FeedbackDetailChip(
                label: statusLabel,
                textColor: statusColor,
                backgroundColor: statusColor.withValues(alpha: 0.14),
              ),
              FeedbackDetailChip(
                label: priorityLabel,
                textColor: priorityColor,
                backgroundColor: priorityColor.withValues(alpha: 0.14),
              ),
              FeedbackDetailChip(
                label: typeLabel,
                textColor: colorScheme.onSurface,
                backgroundColor: colorScheme.surface,
              ),
            ],
          ),
          16.vertSpacing,
          Text(
            feedback.title,
            style: context.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          10.vertSpacing,
          Text(
            feedback.projectName,
            style: context.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
