import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/media_upload_widget.dart';
import 'package:feedback_to_vfd/features/dashboard/presentation/widgets/voice_feedback_widget.dart';

class FeedbackFormMediaPanel extends StatelessWidget {
  const FeedbackFormMediaPanel({
    required this.selectedType,
    required this.selectedAttachment,
    required this.isProcessing,
    required this.isRecording,
    required this.onPickMedia,
    required this.onToggleVoiceRecording,
    required this.onClear,
    super.key,
  });

  final String selectedType;
  final FeedbackMediaAttachment? selectedAttachment;
  final bool isProcessing;
  final bool isRecording;
  final Future<void> Function() onPickMedia;
  final Future<Object?> Function() onToggleVoiceRecording;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    switch (selectedType) {
      case 'voice':
        return VoiceFeedbackWidget(
          selectedAttachment: selectedAttachment,
          isProcessing: isProcessing,
          isRecording: isRecording,
          onToggleRecording: onToggleVoiceRecording,
          onClear: onClear,
        );
      case 'video':
      case 'gallery':
        return MediaUploadWidget(
          type: selectedType,
          selectedAttachment: selectedAttachment,
          isProcessing: isProcessing,
          onPickMedia: onPickMedia,
          onClear: onClear,
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
