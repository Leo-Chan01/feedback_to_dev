import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_detail_info_row.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:intl/intl.dart';

class FeedbackDetailBodyCard extends StatelessWidget {
  const FeedbackDetailBodyCard({required this.feedback, super.key});

  final FeedbackEntity feedback;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final typeLabel = switch (feedback.type) {
      'voice' => context.l10n.feedbackFormTypeVoice,
      'video' => context.l10n.feedbackFormTypeVideo,
      'gallery' => context.l10n.feedbackFormTypeGallery,
      _ => context.l10n.feedbackFormTypeText,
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
          Text(
            context.l10n.feedbackDetailDescriptionTitle,
            style: context.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          12.vertSpacing,
          SelectableText(
            feedback.description,
            style: context.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          20.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailSubmittedBy,
            value: feedback.createdByName,
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailProject,
            value: feedback.projectName,
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailSubmittedAt,
            value: DateFormat('MMM d, yyyy • HH:mm').format(feedback.createdAt),
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailUpdatedAt,
            value: DateFormat('MMM d, yyyy • HH:mm').format(feedback.updatedAt),
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailStatus,
            value: statusLabel,
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailPriority,
            value: priorityLabel,
          ),
          12.vertSpacing,
          FeedbackDetailInfoRow(
            label: context.l10n.feedbackDetailType,
            value: typeLabel,
          ),
        ],
      ),
    );
  }
}
