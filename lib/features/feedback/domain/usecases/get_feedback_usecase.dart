import 'package:dartz/dartz.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';

class GetFeedbackUsecase {
  GetFeedbackUsecase(this.repository);

  final FeedbackRepository repository;

  Future<Either<Failure, List<FeedbackEntity>>> call({String? projectId}) {
    return repository.getFeedback(projectId: projectId);
  }
}
