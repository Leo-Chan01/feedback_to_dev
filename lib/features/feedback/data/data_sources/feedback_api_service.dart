import 'package:feedback_to_vfd/features/feedback/data/models/feedback_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class FeedbackApiService {
  Future<List<FeedbackModel>> fetchFeedback({String? projectId});
  Future<FeedbackModel> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
  });
  Future<FeedbackModel> updateFeedbackStatus({
    required String feedbackId,
    required String status,
  });
}

class FeedbackApiServiceImpl implements FeedbackApiService {
  FeedbackApiServiceImpl(this.supabase);

  final SupabaseClient supabase;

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

    return (response as List)
        .map((json) => FeedbackModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FeedbackModel> createFeedback({
    required String projectId,
    required String title,
    required String description,
    required String type,
    required String priority,
  }) async {
    final currentUserId = supabase.auth.currentUser?.id;
    if (currentUserId == null) {
      throw Exception('You must be logged in to submit feedback');
    }

    final response = await supabase
        .from('feedback_items')
        .insert({
          'project_id': projectId,
          'created_by': currentUserId,
          'title': title,
          'description': description,
          'type': type,
          'priority': priority,
        })
        .select(_feedbackSelect)
        .single();

    await _sendNotification(
      eventType: 'created',
      feedbackId: response['id'] as String,
      actorId: currentUserId,
    );

    return FeedbackModel.fromJson(response);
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

    return FeedbackModel.fromJson(response);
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
    } catch (_) {
      // Notifications should not block the core feedback workflow.
    }
  }
}
