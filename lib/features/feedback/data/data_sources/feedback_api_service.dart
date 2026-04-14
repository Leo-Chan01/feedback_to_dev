import 'dart:io';

import 'package:feedback_to_vfd/features/feedback/data/models/feedback_model.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:path/path.dart' as p;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

abstract class FeedbackApiService {
  Future<List<FeedbackModel>> fetchFeedback({String? projectId});
  Future<FeedbackModel> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
    FeedbackMediaAttachment? attachment,
  });
  Future<FeedbackModel> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  });
}

class FeedbackApiServiceImpl implements FeedbackApiService {
  FeedbackApiServiceImpl(this.supabase);

  final SupabaseClient supabase;
  static const _storageBucket = 'feedback-media';
  static const _uuid = Uuid();

  static const _feedbackSelect = '''
*,
project:client_projects!feedback_items_project_id_fkey(id, name),
creator:users!feedback_items_created_by_fkey(id, name)
''';

  @override
  Future<List<FeedbackModel>> fetchFeedback({String? projectId}) async {
    var query = supabase.from('feedback_items').select(_feedbackSelect);

    if (projectId != null && projectId.isNotEmpty) {
      query = query.eq('project_id', projectId);
    }

    final response = await query.order('created_at', ascending: false);

    final rows = (response as List).cast<Map<String, dynamic>>();
    return Future.wait(rows.map(_hydrateFeedbackModel));
  }

  @override
  Future<FeedbackModel> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
    FeedbackMediaAttachment? attachment,
  }) async {
    final currentUserId = supabase.auth.currentUser?.id;
    if (currentUserId == null) {
      throw Exception('You must be logged in to submit feedback');
    }

    final feedbackId = _uuid.v4();
    String? uploadedPath;

    if (attachment != null) {
      uploadedPath = await _uploadAttachment(
        feedbackId: feedbackId,
        attachment: attachment,
      );
    }

    try {
      final response = await supabase
          .from('feedback_items')
          .insert({
            'id': feedbackId,
            'project_id': projectId,
            'created_by': currentUserId,
            'title': title,
            'description': description,
            'type': type,
            'priority': priority,
            if (attachment != null) ...{
              'media_bucket': _storageBucket,
              'media_file_name': attachment.fileName,
              'media_mime_type': attachment.mimeType,
              'media_size': attachment.sizeBytes,
            },
            if (uploadedPath != null) 'media_path': uploadedPath,
          })
          .select(_feedbackSelect)
          .single();

      await _sendNotification(
        eventType: 'created',
        feedbackId: response['id'] as String,
        actorId: currentUserId,
      );

      return _hydrateFeedbackModel(response);
    } on Object {
      if (uploadedPath != null) {
        await _deleteAttachment(uploadedPath);
      }
      rethrow;
    }
  }

  @override
  Future<FeedbackModel> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  }) async {
    final currentUserId = supabase.auth.currentUser?.id;
    final response = await supabase
        .from('feedback_items')
        .update({'status': status})
        .eq('id', feedbackId)
        .select(_feedbackSelect)
        .single();

    await _sendNotification(
      eventType: 'status_updated',
      feedbackId: feedbackId,
      actorId: currentUserId,
    );

    return _hydrateFeedbackModel(response);
  }

  Future<FeedbackModel> _hydrateFeedbackModel(Map<String, dynamic> json) async {
    final mediaPath = json['media_path'] as String?;
    final mediaBucket = json['media_bucket'] as String?;

    if (mediaPath == null || mediaBucket == null) {
      return FeedbackModel.fromJson(json);
    }

    final signedUrl = await supabase.storage
        .from(mediaBucket)
        .createSignedUrl(mediaPath, 60 * 60);

    return FeedbackModel.fromJson({
      ...json,
      'media_url': signedUrl,
    });
  }

  Future<String> _uploadAttachment({
    required String feedbackId,
    required FeedbackMediaAttachment attachment,
  }) async {
    final file = File(attachment.localPath);
    final extension = p.extension(attachment.fileName);
    final objectPath = 'feedback/$feedbackId/${_uuid.v4()}$extension';

    await supabase.storage
        .from(_storageBucket)
        .upload(
          objectPath,
          file,
          fileOptions: FileOptions(
            contentType: attachment.mimeType,
          ),
        );

    return objectPath;
  }

  Future<void> _deleteAttachment(String objectPath) async {
    await supabase.storage.from(_storageBucket).remove([objectPath]);
  }

  Future<void> _sendNotification({
    required String eventType,
    required String feedbackId,
    required String? actorId,
  }) async {
    try {
      await supabase.functions.invoke(
        'feedback-notify',
        body: {
          'event_type': eventType,
          'feedback_id': feedbackId,
          'actor_id': actorId,
        },
      );
    } on Object catch (_) {
      // Notifications should not block the core feedback workflow.
    }
  }
}
