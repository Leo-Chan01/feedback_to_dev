import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:feedback_to_vfd/core/utils/failures.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/features/feedback/domain/repository/feedback_repository.dart';

class CreateFeedbackUsecase {
  CreateFeedbackUsecase(this.repository);

  final FeedbackRepository repository;

  Future<Either<Failure, FeedbackEntity>> call(CreateFeedbackParams params) {
    return repository.createFeedback(
      projectId: params.projectId,
      title: params.title,
      description: params.description,
      type: params.type,
      priority: params.priority,
      attachment: params.attachment,
    );
  }
}

class CreateFeedbackParams extends Equatable {
  const CreateFeedbackParams({
    required this.projectId,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    this.attachment,
  });

  final String projectId;
  final String title;
  final String description;
  final String type;
  final String priority;
  final FeedbackMediaAttachment? attachment;

  @override
  List<Object?> get props => [
    projectId,
    title,
    description,
    type,
    priority,
    attachment,
  ];
}
