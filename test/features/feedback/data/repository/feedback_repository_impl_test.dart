import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_api_service.dart';
import 'package:feedback_to_vfd/features/feedback/data/models/feedback_model.dart';
import 'package:feedback_to_vfd/features/feedback/data/repository/feedback_repository_impl.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('FeedbackRepositoryImpl.createFeedback', () {
    test(
      'returns a friendly permission message for PostgrestException',
      () async {
        final repository = FeedbackRepositoryImpl(
          _FakeFeedbackApiService(
            createFeedbackError: const PostgrestException(
              message: 'new row violates row-level security policy',
              code: '42501',
              details: 'RLS prevented insert',
              hint: 'Check policy',
            ),
          ),
        );

        final result = await repository.createFeedback(
          projectId: 'project-1',
          title: 'Login issue',
          description: 'The button does not respond.',
          type: 'text',
          priority: 'medium',
        );

        expect(result.isLeft(), isTrue);
        result.fold(
          (failure) {
            expect(
              failure.message,
              'You do not have permission to submit feedback for this project.',
            );
          },
          (_) => fail('Expected a failure result'),
        );
      },
    );

    test('returns feedback when the service succeeds', () async {
      final feedback = FeedbackModel(
        id: 'feedback-1',
        projectId: 'project-1',
        projectName: 'Portal',
        createdBy: 'user-1',
        createdByName: 'Client User',
        title: 'Login issue',
        description: 'The button does not respond.',
        type: 'text',
        priority: 'medium',
        status: 'pending',
        createdAt: DateTime(2026, 4, 14),
        updatedAt: DateTime(2026, 4, 14),
      );

      final repository = FeedbackRepositoryImpl(
        _FakeFeedbackApiService(createFeedbackResult: feedback),
      );

      final result = await repository.createFeedback(
        projectId: 'project-1',
        title: 'Login issue',
        description: 'The button does not respond.',
        type: 'text',
        priority: 'medium',
        attachment: const FeedbackMediaAttachment(
          localPath: '/tmp/file.jpg',
          fileName: 'file.jpg',
          mediaType: 'gallery',
          mimeType: 'image/jpeg',
          sizeBytes: 1200,
        ),
      );

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected a success result'),
        (value) => expect(value, isA<FeedbackEntity>()),
      );
    });
  });
}

class _FakeFeedbackApiService implements FeedbackApiService {
  _FakeFeedbackApiService({
    this.createFeedbackResult,
    this.createFeedbackError,
  });

  final FeedbackModel? createFeedbackResult;
  final Exception? createFeedbackError;

  @override
  Future<FeedbackModel> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
    FeedbackMediaAttachment? attachment,
  }) async {
    if (createFeedbackError != null) {
      throw createFeedbackError!;
    }

    return createFeedbackResult!;
  }

  @override
  Future<List<FeedbackModel>> fetchFeedback({String? projectId}) async {
    return const [];
  }

  @override
  Future<FeedbackModel> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  }) async {
    throw UnimplementedError();
  }
}
