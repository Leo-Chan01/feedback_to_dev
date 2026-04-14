import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';

class FeedbackModel extends FeedbackEntity {
  const FeedbackModel({
    required super.id,
    required super.projectId,
    required super.projectName,
    required super.createdBy,
    required super.createdByName,
    required super.title,
    required super.description,
    required super.type,
    required super.priority,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.assignedTo,
    super.resolvedAt,
  });

  factory FeedbackModel.fromJson(Map<String, dynamic> json) {
    final project = json['project'] as Map<String, dynamic>?;
    final creator = json['creator'] as Map<String, dynamic>?;

    return FeedbackModel(
      id: json['id'] as String,
      projectId: json['project_id'] as String,
      projectName: (project?['name'] ?? 'Unknown Project') as String,
      createdBy: json['created_by'] as String,
      createdByName: (creator?['name'] ?? 'Unknown User') as String,
      assignedTo: json['assigned_to'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      type: json['type'] as String? ?? 'text',
      priority: json['priority'] as String? ?? 'medium',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
    );
  }
}
