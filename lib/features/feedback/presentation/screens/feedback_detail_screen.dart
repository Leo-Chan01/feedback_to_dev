import 'package:feedback_to_vfd/core/utils/ui_component_exports.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_attachment_card.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_detail_body_card.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/widgets/feedback_detail_header_card.dart';
import 'package:feedback_to_vfd/l10n/l10n.dart';

class FeedbackDetailScreen extends StatelessWidget {
  const FeedbackDetailScreen({required this.feedback, super.key});

  static const String path = 'feedback-detail';
  static const String name = 'FeedbackDetailScreen';

  final FeedbackEntity feedback;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.feedbackDetailTitle),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FeedbackDetailHeaderCard(feedback: feedback),
            20.vertSpacing,
            FeedbackDetailBodyCard(feedback: feedback),
            if (feedback.mediaUrl != null && feedback.mediaUrl!.isNotEmpty) ...[
              20.vertSpacing,
              FeedbackAttachmentCard(feedback: feedback),
            ],
          ],
        ),
      ),
    );
  }
}
