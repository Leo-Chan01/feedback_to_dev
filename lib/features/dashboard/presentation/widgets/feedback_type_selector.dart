import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';

class FeedbackTypeSelector extends StatelessWidget {
  const FeedbackTypeSelector({
    required this.selectedType,
    required this.onTypeSelected,
    super.key,
  });

  final String selectedType;
  final void Function(String) onTypeSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.feedbackFormTypeTitle,
          style: 16.w600.copyWith(color: AppColors.yfdWhite),
        ),
        6.vertSpacing,
        Text(
          context.l10n.feedbackFormTypeHelper,
          style: 12.w400.copyWith(color: AppColors.yfdDarkGrey03),
        ),
        16.vertSpacing,
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            _TypeCard(
              isSelected: selectedType == 'voice',
              icon: Icons.mic_none_outlined,
              label: context.l10n.feedbackFormTypeVoice,
              color: AppColors.yfdPrimary,
              onTap: () => onTypeSelected('voice'),
            ),
            _TypeCard(
              isSelected: selectedType == 'video',
              icon: Icons.videocam_outlined,
              label: context.l10n.feedbackFormTypeVideo,
              color: AppColors.yfdButtonBlue,
              onTap: () => onTypeSelected('video'),
            ),
            _TypeCard(
              isSelected: selectedType == 'gallery',
              icon: Icons.photo_outlined,
              label: context.l10n.feedbackFormTypeGallery,
              color: AppColors.yfdGreenPure,
              onTap: () => onTypeSelected('gallery'),
            ),
            _TypeCard(
              isSelected: selectedType == 'text',
              icon: Icons.edit_outlined,
              label: context.l10n.feedbackFormTypeText,
              color: AppColors.yfdPrimary,
              onTap: () => onTypeSelected('text'),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.isSelected,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final bool isSelected;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 156.w,
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 14.w),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: 0.14)
              : AppColors.yfdGrey06,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: isSelected ? color : AppColors.yfdGrey04,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22.w),
            12.vertSpacing,
            Text(
              label,
              style: 13.w600.copyWith(color: AppColors.yfdWhite),
            ),
            4.vertSpacing,
            Text(
              isSelected
                  ? context.l10n.feedbackFormTypeSelected
                  : context.l10n.feedbackFormTypeTapToUse,
              style: 11.w400.copyWith(color: AppColors.yfdDarkGrey03),
            ),
          ],
        ),
      ),
    );
  }
}
