import 'dart:async';

import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class FeedbackSummaryList extends StatelessWidget {
  const FeedbackSummaryList({
    required this.feedbacks,
    this.canUpdateStatus = false,
    this.onFeedbackTap,
    this.onStatusChanged,
    super.key,
  });

  final List<FeedbackItem> feedbacks;
  final bool canUpdateStatus;
  final ValueChanged<FeedbackEntity>? onFeedbackTap;
  final void Function(FeedbackItem feedback, String status)? onStatusChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent Feedback',
                style: 16.w600.copyWith(color: AppColors.yfdWhite),
              ),
              Text(
                'See All',
                style: 12.w500.copyWith(color: AppColors.yfdPrimary),
              ),
            ],
          ),
        ),
        16.vertSpacing,
        ListView.separated(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: feedbacks.length,
          separatorBuilder: (context, index) => 12.vertSpacing,
          itemBuilder: (context, index) {
            final feedback = feedbacks[index];
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: onFeedbackTap == null
                    ? null
                    : () => onFeedbackTap!(feedback.feedback),
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: AppColors.yfdGrey06,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: AppColors.yfdGrey04,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40.w,
                        height: 40.w,
                        decoration: BoxDecoration(
                          color: feedback.statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          feedback.icon,
                          color: feedback.statusColor,
                          size: 20.w,
                        ),
                      ),
                      16.horizSpacing,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feedback.title,
                              style: 14.w600.copyWith(
                                color: AppColors.yfdWhite,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            4.vertSpacing,
                            Text(
                              feedback.projectName,
                              style: 12.w400.copyWith(
                                color: AppColors.yfdDarkGrey03,
                              ),
                            ),
                            if (feedback.mediaUrl != null) ...[
                              8.vertSpacing,
                              GestureDetector(
                                onTap: () {
                                  unawaited(
                                    launchUrl(
                                      Uri.parse(feedback.mediaUrl!),
                                      mode: LaunchMode.externalApplication,
                                    ),
                                  );
                                },
                                child: Text(
                                  feedback.mediaFileName ??
                                      context
                                          .l10n
                                          .feedbackSummaryOpenAttachment,
                                  style: 12.w600.copyWith(
                                    color: AppColors.yfdPrimary,
                                  ),
                                ),
                              ),
                            ],
                            if (onFeedbackTap != null) ...[
                              8.vertSpacing,
                              Text(
                                context.l10n.feedbackSummaryViewDetails,
                                style: 11.w500.copyWith(
                                  color: AppColors.yfdDarkGrey03,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            DateFormat(
                              'MMM d, HH:mm',
                            ).format(feedback.createdAt),
                            style: 10.w400.copyWith(
                              color: AppColors.yfdDarkGrey03,
                            ),
                          ),
                          4.vertSpacing,
                          if (canUpdateStatus && onStatusChanged != null)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w),
                              decoration: BoxDecoration(
                                color: feedback.statusColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: feedback.rawStatus,
                                  dropdownColor: AppColors.yfdGrey06,
                                  iconEnabledColor: feedback.statusColor,
                                  style: 10.w600.copyWith(
                                    color: feedback.statusColor,
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'pending',
                                      child: Text('Pending'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'in_progress',
                                      child: Text('In Progress'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'resolved',
                                      child: Text('Resolved'),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null &&
                                        value != feedback.rawStatus) {
                                      onStatusChanged!(feedback, value);
                                    }
                                  },
                                ),
                              ),
                            )
                          else
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: feedback.statusColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                feedback.statusLabel,
                                style: 10.w600.copyWith(
                                  color: feedback.statusColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class FeedbackItem {
  FeedbackItem({
    required this.feedback,
    required this.id,
    required this.title,
    required this.projectName,
    required this.createdAt,
    required this.rawStatus,
    required this.statusLabel,
    required this.statusColor,
    required this.icon,
    this.mediaUrl,
    this.mediaMimeType,
    this.mediaFileName,
  });
  final FeedbackEntity feedback;
  final String id;
  final String title;
  final String projectName;
  final DateTime createdAt;
  final String rawStatus;
  final String statusLabel;
  final Color statusColor;
  final IconData icon;
  final String? mediaUrl;
  final String? mediaMimeType;
  final String? mediaFileName;
}
