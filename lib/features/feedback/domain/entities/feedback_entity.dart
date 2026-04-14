import 'package:equatable/equatable.dart';

class FeedbackEntity extends Equatable {
  const FeedbackEntity({
    required this.id,
    required this.projectId,
    required this.projectName,
    required this.createdBy,
    required this.createdByName,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.assignedTo,
    this.resolvedAt,
  });

  final String id;
  final String projectId;
  final String projectName;
  final String createdBy;
  final String createdByName;
  final String? assignedTo;
  final String title;
  final String description;
  final String type;
  final String priority;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  FeedbackEntity copyWith({
    String? id,
    String? projectId,
    String? projectName,
    String? createdBy,
    String? createdByName,
    String? assignedTo,
    String? title,
    String? description,
    String? type,
    String? priority,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? resolvedAt,
  }) {
    return FeedbackEntity(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      projectName: projectName ?? this.projectName,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      assignedTo: assignedTo ?? this.assignedTo,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    projectId,
    projectName,
    createdBy,
    createdByName,
    assignedTo,
    title,
    description,
    type,
    priority,
    status,
    createdAt,
    updatedAt,
    resolvedAt,
  ];
}
