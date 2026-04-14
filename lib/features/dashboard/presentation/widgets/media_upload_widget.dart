import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';

class MediaUploadWidget extends StatelessWidget {
  const MediaUploadWidget({
    required this.type,
    required this.selectedAttachment,
    required this.isProcessing,
    required this.onPickMedia,
    required this.onClear,
    super.key,
  });

  final String type;
  final FeedbackMediaAttachment? selectedAttachment;
  final bool isProcessing;
  final Future<void> Function() onPickMedia;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final isVideo = type == 'video';

    return Container(
      padding: EdgeInsets.all(20.w),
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
                isVideo
                    ? context.l10n.feedbackFormMediaVideoTitle
                    : context.l10n.feedbackFormMediaGalleryTitle,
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
          Container(
            height: 120.h,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.yfdBackgrundColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: AppColors.yfdGrey04,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isVideo
                      ? Icons.movie_outlined
                      : Icons.add_photo_alternate_outlined,
                  color: AppColors.yfdPrimary,
                  size: 40.w,
                ),
                12.vertSpacing,
                if (isProcessing)
                  const CircularProgressIndicator.adaptive()
                else
                  Text(
                    selectedAttachment?.fileName ??
                        context.l10n.feedbackFormMediaTapHint,
                    style: 12.w500.copyWith(color: AppColors.yfdLightGrey08),
                    textAlign: TextAlign.center,
                  ),
                4.vertSpacing,
                Text(
                  isVideo
                      ? context.l10n.feedbackFormMediaVideoMeta
                      : context.l10n.feedbackFormMediaGalleryMeta,
                  style: 10.w400.copyWith(color: AppColors.yfdDarkGrey03),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          16.vertSpacing,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isProcessing
                  ? null
                  : () {
                      onPickMedia();
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.yfdPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 16.h),
                elevation: 0,
              ),
              child: Text(
                isVideo
                    ? context.l10n.feedbackFormMediaVideoAction
                    : context.l10n.feedbackFormMediaGalleryAction,
                style: 14.bold.copyWith(color: AppColors.yfdWhite),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
