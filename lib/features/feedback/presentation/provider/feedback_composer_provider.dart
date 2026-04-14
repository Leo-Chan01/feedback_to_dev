import 'dart:async';

import 'package:feedback_to_vfd/core/utils/custom_log_file.dart';
import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_media_service.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:flutter/foundation.dart';

class FeedbackComposerProvider extends ChangeNotifier {
  FeedbackComposerProvider({required this.mediaService});

  final FeedbackMediaService mediaService;

  String _selectedType = 'text';
  String get selectedType => _selectedType;

  FeedbackMediaAttachment? _selectedAttachment;
  FeedbackMediaAttachment? get selectedAttachment => _selectedAttachment;

  bool _isProcessing = false;
  bool get isProcessing => _isProcessing;

  bool _isRecording = false;
  bool get isRecording => _isRecording;

  Future<void> selectType(String type) async {
    if (_selectedType == type) {
      return;
    }

    _selectedType = type;
    if (type == 'text') {
      await clearAttachment();
    } else if (_selectedAttachment?.mediaType != type) {
      await clearAttachment();
    }
    notifyListeners();
  }

  Future<void> attachForSelectedType() async {
    if (_selectedType == 'gallery') {
      await _pickGalleryImage();
      return;
    }

    if (_selectedType == 'video') {
      await _pickGalleryVideo();
    }
  }

  Future<bool> toggleVoiceRecording() async {
    if (_isRecording) {
      return _stopVoiceRecording();
    }

    return _startVoiceRecording();
  }

  Future<void> clearAttachment() async {
    if (_isRecording) {
      final discardedPath = await mediaService.stopVoiceRecording();
      if (discardedPath != null) {
        await mediaService.discardAttachment(discardedPath);
      }
      _isRecording = false;
    }

    final currentAttachment = _selectedAttachment;
    _selectedAttachment = null;
    if (currentAttachment != null) {
      await mediaService.discardAttachment(currentAttachment);
    }
    notifyListeners();
  }

  Future<void> reset() async {
    _selectedType = 'text';
    await clearAttachment();
  }

  Future<void> _pickGalleryImage() async {
    await _runBusyOperation(() async {
      final attachment = await mediaService.pickGalleryImage();
      if (attachment != null) {
        await _replaceAttachment(attachment);
      }
    }, context: 'pickGalleryImage');
  }

  Future<void> _pickGalleryVideo() async {
    await _runBusyOperation(() async {
      final attachment = await mediaService.recordVideo();
      if (attachment != null) {
        await _replaceAttachment(attachment);
      }
    }, context: 'pickGalleryVideo');
  }

  Future<bool> _startVoiceRecording() async {
    try {
      _isProcessing = true;
      notifyListeners();
      final didStart = await mediaService.startVoiceRecording();
      _isRecording = didStart;
      return didStart;
    } on Object catch (error, stackTrace) {
      kLogs(
        'Failed to start voice recording',
        name: 'FeedbackComposerProvider.startVoiceRecording',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<bool> _stopVoiceRecording() async {
    try {
      _isProcessing = true;
      notifyListeners();
      final attachment = await mediaService.stopVoiceRecording();
      _isRecording = false;
      if (attachment != null) {
        await _replaceAttachment(attachment);
        return true;
      }
      return false;
    } on Object catch (error, stackTrace) {
      kLogs(
        'Failed to stop voice recording',
        name: 'FeedbackComposerProvider.stopVoiceRecording',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
      _isRecording = false;
      return false;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  Future<void> _replaceAttachment(FeedbackMediaAttachment attachment) async {
    final currentAttachment = _selectedAttachment;
    _selectedAttachment = attachment;
    if (currentAttachment != null) {
      await mediaService.discardAttachment(currentAttachment);
    }
    notifyListeners();
  }

  Future<void> _runBusyOperation(
    Future<void> Function() operation, {
    required String context,
  }) async {
    try {
      _isProcessing = true;
      notifyListeners();
      await operation();
    } on Object catch (error, stackTrace) {
      kLogs(
        'Feedback composer operation failed: $context',
        name: 'FeedbackComposerProvider.$context',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    unawaited(mediaService.dispose());
    super.dispose();
  }
}
