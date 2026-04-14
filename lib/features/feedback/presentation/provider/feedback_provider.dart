import 'package:feedback_to_vfd/core/error/provider_error_handling_mixin.dart';
import 'package:feedback_to_vfd/core/services/notification_service.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_entity.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/create_feedback_usecase.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/get_feedback_usecase.dart';
import 'package:feedback_to_vfd/features/feedback/domain/usecases/update_feedback_status_usecase.dart';
import 'package:feedback_to_vfd/shared/widgets/global_snackbar.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FeedbackProvider extends ChangeNotifier with ProviderErrorHandling {
  FeedbackProvider({
    required this.getFeedbackUsecase,
    required this.createFeedbackUsecase,
    required this.updateFeedbackStatusUsecase,
    required this.supabase,
  }) {
    _initializeRealtime();
  }

  final GetFeedbackUsecase getFeedbackUsecase;
  final CreateFeedbackUsecase createFeedbackUsecase;
  final UpdateFeedbackStatusUsecase updateFeedbackStatusUsecase;
  final SupabaseClient supabase;

  final List<FeedbackEntity> _feedbackItems = [];
  RealtimeChannel? _channel;
  String? _selectedProjectId;

  List<FeedbackEntity> get feedbackItems => List.unmodifiable(_feedbackItems);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSubmitting = false;
  bool get isSubmitting => _isSubmitting;

  int get totalFeedback => _feedbackItems.length;
  int get pendingCount =>
      _feedbackItems.where((item) => item.status == 'pending').length;
  int get inProgressCount =>
      _feedbackItems.where((item) => item.status == 'in_progress').length;
  int get resolvedCount =>
      _feedbackItems.where((item) => item.status == 'resolved').length;

  String? get selectedProjectId => _selectedProjectId;

  Future<void> loadFeedback({String? projectId, bool silent = false}) async {
    _selectedProjectId = projectId;
    if (!silent) {
      _isLoading = true;
      notifyListeners();
    }

    final response = await getFeedbackUsecase.call(projectId: projectId);

    response.fold(
      (error) {
        if (!silent) {
          GlobalSnackBar.showError(error.message);
        }
      },
      (data) {
        _feedbackItems
          ..clear()
          ..addAll(data);
      },
    );

    if (!silent) {
      _isLoading = false;
      notifyListeners();
    } else {
      notifyListeners();
    }
  }

  Future<void> createFeedback({
    required String projectId,
    required String title,
    required String description,
    String type = 'text',
    String priority = 'medium',
  }) async {
    _isSubmitting = true;
    notifyListeners();

    final response = await createFeedbackUsecase.call(
      CreateFeedbackParams(
        projectId: projectId,
        title: title,
        description: description,
        type: type,
        priority: priority,
      ),
    );

    response.fold(
      (error) => GlobalSnackBar.showError(error.message),
      (feedback) {
        if (_selectedProjectId == null ||
            _selectedProjectId == feedback.projectId) {
          _feedbackItems.insert(0, feedback);
        }
        GlobalSnackBar.showSuccess('Feedback submitted successfully');
      },
    );

    _isSubmitting = false;
    notifyListeners();
  }

  Future<void> updateStatus(String feedbackId, String status) async {
    final response = await updateFeedbackStatusUsecase.call(
      UpdateFeedbackStatusParams(feedbackId: feedbackId, status: status),
    );

    response.fold(
      (error) => GlobalSnackBar.showError(error.message),
      (feedback) {
        final index = _feedbackItems.indexWhere(
          (item) => item.id == feedbackId,
        );
        if (index != -1) {
          _feedbackItems[index] = feedback;
        }
        GlobalSnackBar.showSuccess('Feedback status updated');
        notifyListeners();
      },
    );
  }

  void setSelectedProject(String? projectId) {
    loadFeedback(projectId: projectId == 'all' ? null : projectId);
  }

  void _initializeRealtime() {
    _channel ??= supabase.channel('feedback_items_changes')
      ..onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'feedback_items',
        callback: (payload) {
          _handleRealtimeNotification(payload);
          loadFeedback(projectId: _selectedProjectId, silent: true);
        },
      )
      ..subscribe();
  }

  void _handleRealtimeNotification(
    PostgresChangePayload payload,
  ) {
    final newRecord = payload.newRecord;
    if (newRecord.isEmpty) {
      return;
    }

    final currentUserId = supabase.auth.currentUser?.id;
    final createdBy = newRecord['created_by'] as String?;

    if (payload.eventType == PostgresChangeEvent.insert &&
        createdBy != currentUserId) {
      NotificationService.instance.showFeedbackNotification(
        title: 'New feedback submitted',
        body: newRecord['title'] as String? ?? 'A new issue was reported.',
      );
      return;
    }

    if (payload.eventType == PostgresChangeEvent.update &&
        newRecord['status'] != payload.oldRecord['status'] &&
        createdBy == currentUserId) {
      NotificationService.instance.showFeedbackNotification(
        title: 'Feedback status updated',
        body:
            '${newRecord['title'] as String? ?? 'Your feedback'} is now ${_formatStatus(newRecord['status'] as String?)}.',
      );
    }
  }

  String _formatStatus(String? status) {
    switch (status) {
      case 'in_progress':
        return 'in progress';
      case 'resolved':
        return 'resolved';
      default:
        return 'pending';
    }
  }

  @override
  void dispose() {
    if (_channel != null) {
      supabase.removeChannel(_channel!);
    }
    super.dispose();
  }
}
