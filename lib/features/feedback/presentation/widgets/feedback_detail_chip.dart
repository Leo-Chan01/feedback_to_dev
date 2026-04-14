import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';

class FeedbackDetailChip extends StatelessWidget {
  const FeedbackDetailChip({
    required this.label,
    required this.textColor,
    required this.backgroundColor,
    super.key,
  });

  final String label;
  final Color textColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Text(
        label,
        style: context.textTheme.labelLarge?.copyWith(
          color: textColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
