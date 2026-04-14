import 'package:dartz/dartz.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';

abstract class FeedbackRepository {
  Future<Either<Failure, List<FeedbackEntity>>> getFeedback({
    String? projectId,
  });
  Future<Either<Failure, FeedbackEntity>> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
    FeedbackMediaAttachment? attachment,
  });
  Future<Either<Failure, FeedbackEntity>> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  });
}
