import 'package:dartz/dartz.dart';
import 'package:feedback_to_vfd/core/utils/custom_log_file.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_api_service.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
    } on Object catch (error) {
      return Left(ServerFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, FeedbackEntity>> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
    FeedbackMediaAttachment? attachment,
  }) async {
    try {
      final feedback = await apiService.createFeedback(
        projectId: projectId,
        title: title,
        description: description,
        type: type,
        priority: priority,
        attachment: attachment,
      );
      return Right(feedback);
    } on PostgrestException catch (error, stackTrace) {
      _logCreateFeedbackFailure(
        error,
        stackTrace,
        projectId: projectId,
        title: title,
        priority: priority,
      );

      return Left(
        ServerFailure(
          message: _mapCreateFeedbackException(error),
          code: int.tryParse(error.code ?? ''),
        ),
      );
    } on AuthException catch (error, stackTrace) {
      _logCreateFeedbackFailure(
        error,
        stackTrace,
        projectId: projectId,
        title: title,
        priority: priority,
      );

      return const Left(
        AuthFailure(
          message: 'Please log in again before submitting feedback.',
        ),
      );
    } on Object catch (error, stackTrace) {
      _logCreateFeedbackFailure(
        error,
        stackTrace,
        projectId: projectId,
        title: title,
        priority: priority,
      );

      return const Left(
        ServerFailure(
          message:
              'We could not submit your feedback right now. '
              'Please try again shortly.',
        ),
      );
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
    } on Object catch (error) {
      return Left(ServerFailure(message: error.toString()));
    }
  }

  String _mapCreateFeedbackException(PostgrestException error) {
    if (error.code == '42501') {
      return 'You do not have permission to submit feedback for this project.';
    }

    if (error.code == '23503') {
      return 'This project is not available for feedback right now. '
          'Please refresh and try again.';
    }

    return 'We could not submit your feedback right now. '
        'Please try again shortly.';
  }

  void _logCreateFeedbackFailure(
    Object error,
    StackTrace stackTrace, {
    required String projectId,
    required String title,
    required String priority,
  }) {
    final Map<String, Object?> details;
    if (error case final PostgrestException exception) {
      details = {
        'code': exception.code,
        'message': exception.message,
        'details': exception.details,
        'hint': exception.hint,
      };
    } else if (error case final AuthException exception) {
      details = {
        'message': exception.message,
        'statusCode': exception.statusCode,
      };
    } else {
      details = {
        'message': error.toString(),
      };
    }

    kLogs(
      'Feedback submission failed. '
      'projectId=$projectId title=$title priority=$priority details=$details',
      name: 'FeedbackRepositoryImpl.createFeedback',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
