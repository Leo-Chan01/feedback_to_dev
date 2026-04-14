import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/shared/configs/theme/colors.dart';

class FeedbackFormSelectField<T> extends StatelessWidget {
  const FeedbackFormSelectField({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
  });

  final String label;
  final IconData icon;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.yfdGrey06,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.yfdGrey04),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16.w, color: AppColors.yfdPrimary),
              8.horizSpacing,
              Text(
                label,
                style: 12.w500.copyWith(color: AppColors.yfdDarkGrey03),
              ),
            ],
          ),
          DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              dropdownColor: AppColors.yfdGrey06,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppColors.yfdDarkGrey03,
              ),
              borderRadius: BorderRadius.circular(14.r),
              isExpanded: true,
              style: 14.w500.copyWith(color: AppColors.yfdWhite),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
