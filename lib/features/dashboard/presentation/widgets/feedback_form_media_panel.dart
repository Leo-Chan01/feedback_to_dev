import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/media_upload_widget.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/voice_feedback_widget.dart';

class FeedbackFormMediaPanel extends StatelessWidget {
  const FeedbackFormMediaPanel({
    required this.selectedType,
    required this.onClear,
    super.key,
  });

  final String selectedType;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    switch (selectedType) {
      case 'voice':
        return VoiceFeedbackWidget(onClear: onClear);
      case 'video':
      case 'gallery':
        return MediaUploadWidget(type: selectedType, onClear: onClear);
      default:
        return const SizedBox.shrink();
    }
  }
}
