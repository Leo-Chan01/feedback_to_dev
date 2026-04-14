import 'package:dartz/dartz.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_api_service.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';

class FeedbackRepositoryImpl implements FeedbackRepository {
  FeedbackRepositoryImpl(this.apiService);

  final FeedbackApiService apiService;

  @override
  Future<Either<Failure, List<FeedbackEntity>>> getFeedback({
    String? projectId,
  }) async {
    try {
      final feedback = await apiService.fetchFeedback(projectId: projectId);
      return Right(feedback);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, FeedbackEntity>> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
  }) async {
    try {
      final feedback = await apiService.createFeedback(
        projectId: projectId,
        title: title,
        description: description,
        type: type,
        priority: priority,
      );
      return Right(feedback);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, FeedbackEntity>> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  }) async {
    try {
      final feedback = await apiService.updateFeedbackStatus(
        feedbackId: feedbackId,
        status: status,
      );
      return Right(feedback);
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
