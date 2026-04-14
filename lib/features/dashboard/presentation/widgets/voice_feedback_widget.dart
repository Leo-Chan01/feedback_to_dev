import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';

class VoiceFeedbackWidget extends StatelessWidget {
  const VoiceFeedbackWidget({
    required this.selectedAttachment,
    required this.isProcessing,
    required this.isRecording,
    required this.onToggleRecording,
    required this.onClear,
    super.key,
  });

  final FeedbackMediaAttachment? selectedAttachment;
  final bool isProcessing;
  final bool isRecording;
  final Future<Object?> Function() onToggleRecording;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.yfdGrey06,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.yfdGrey04,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.l10n.feedbackFormVoiceTitle,
                style: 14.w600.copyWith(color: AppColors.yfdWhite),
              ),
              IconButton(
                onPressed: onClear,
                icon: Icon(
                  Icons.close,
                  color: AppColors.yfdDarkGrey03,
                  size: 20.w,
                ),
              ),
            ],
          ),
          20.vertSpacing,

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: AppColors.yfdRedPure.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(40.r),
                  border: Border.all(
                    color: AppColors.yfdRedPure.withValues(alpha: 0.22),
                  ),
                ),
                child: Icon(
                  isRecording ? Icons.stop_rounded : Icons.mic,
                  color: AppColors.yfdRedPure,
                  size: 32.w,
                ),
              ),
            ],
          ),
          12.vertSpacing,
          Text(
            isRecording
                ? context.l10n.feedbackFormVoiceRecording
                : selectedAttachment?.fileName ??
                      context.l10n.feedbackFormVoiceHint,
            style: 12.w400.copyWith(color: AppColors.yfdDarkGrey03),
            textAlign: TextAlign.center,
          ),
          8.vertSpacing,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () {
                      onToggleRecording();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: isRecording
                    ? AppColors.yfdRedPure
                    : AppColors.yfdPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                elevation: 0,
              ),
              child: isProcessing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isRecording
                          ? context.l10n.feedbackFormVoiceStopAction
                          : context.l10n.feedbackFormVoiceRecordAction,
                      style: 14.bold.copyWith(color: AppColors.yfdWhite),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
