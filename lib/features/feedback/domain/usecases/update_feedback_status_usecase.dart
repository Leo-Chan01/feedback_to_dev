import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';

class UpdateFeedbackStatusUsecase {
  UpdateFeedbackStatusUsecase(this.repository);

  final FeedbackRepository repository;

  Future<Either<Failure, FeedbackEntity>> call(
    UpdateFeedbackStatusParams params,
  ) {
    return repository.updateFeedbackStatus(
      feedbackId: params.feedbackId,
      status: params.status,
    );
  }
}

class UpdateFeedbackStatusParams extends Equatable {
  const UpdateFeedbackStatusParams({
    required this.feedbackId,
    required this.status,
  });

  final String feedbackId;
  final String status;

  @override
  List<Object?> get props => [feedbackId, status];
}
