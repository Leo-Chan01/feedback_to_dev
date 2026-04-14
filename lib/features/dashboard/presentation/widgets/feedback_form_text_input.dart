import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';

class FeedbackFormTextInput extends StatelessWidget {
  const FeedbackFormTextInput({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hintText,
    required this.maxLines,
    super.key,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16.w, color: AppColors.yfdPrimary),
            8.horizSpacing,
            Text(
              label,
              style: 14.w500.copyWith(color: AppColors.yfdDarkGrey03),
            ),
          ],
        ),
        8.vertSpacing,
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: 14.w400.copyWith(color: AppColors.yfdWhite),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: 14.w400.copyWith(color: AppColors.yfdLightGrey10),
            filled: true,
            fillColor: AppColors.yfdGrey06,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
              borderSide: BorderSide(color: AppColors.yfdGrey04),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
              borderSide: BorderSide(color: AppColors.yfdGrey04),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14.r),
              borderSide: BorderSide(color: AppColors.yfdPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
