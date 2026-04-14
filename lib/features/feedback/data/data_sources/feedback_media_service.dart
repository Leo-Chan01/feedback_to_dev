import 'dart:io';

import 'package:feedback_to_vfd/core/utils/custom_log_file.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

abstract class FeedbackMediaService {
  Future<FeedbackMediaAttachment?> pickGalleryImage();
  Future<FeedbackMediaAttachment?> recordVideo();
  Future<bool> startVoiceRecording();
  Future<FeedbackMediaAttachment?> stopVoiceRecording();
  Future<void> discardAttachment(FeedbackMediaAttachment attachment);
  Future<void> dispose();
}

class FeedbackMediaServiceImpl implements FeedbackMediaService {
  FeedbackMediaServiceImpl({ImagePicker? imagePicker, AudioRecorder? recorder})
    : _imagePicker = imagePicker ?? ImagePicker(),
      _recorder = recorder ?? AudioRecorder();

  final ImagePicker _imagePicker;
  final AudioRecorder _recorder;

  @override
  Future<FeedbackMediaAttachment?> pickGalleryImage() async {
    final pickedFile = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (pickedFile == null) {
      return null;
    }

    return _attachmentFromXFile(pickedFile, mediaType: 'gallery');
  }

  @override
  Future<FeedbackMediaAttachment?> recordVideo() async {
    final pickedFile = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 2),
    );

    if (pickedFile == null) {
      return null;
    }

    return _attachmentFromXFile(pickedFile, mediaType: 'video');
  }

  @override
  Future<bool> startVoiceRecording() async {
    final hasPermission = await _recorder.hasPermission();
    if (!hasPermission) {
      return false;
    }

    final directory = await getTemporaryDirectory();
    final outputPath = p.join(
      directory.path,
      'feedback_${DateTime.now().microsecondsSinceEpoch}.m4a',
    );

    await _recorder.start(
      const RecordConfig(),
      path: outputPath,
    );

    return true;
  }

  @override
  Future<FeedbackMediaAttachment?> stopVoiceRecording() async {
    final outputPath = await _recorder.stop();
    if (outputPath == null) {
      return null;
    }

    final file = File(outputPath);
    final sizeBytes = file.lengthSync();

    return FeedbackMediaAttachment(
      localPath: outputPath,
      fileName: p.basename(outputPath),
      mediaType: 'voice',
      mimeType: lookupMimeType(outputPath) ?? 'audio/mp4',
      sizeBytes: sizeBytes,
      isTemporary: true,
    );
  }

  @override
  Future<void> discardAttachment(FeedbackMediaAttachment attachment) async {
    if (!attachment.isTemporary) {
      return;
    }

    final file = File(attachment.localPath);
    if (file.existsSync()) {
      await file.delete();
    }
  }

  @override
  Future<void> dispose() async {
    try {
      if (await _recorder.isRecording()) {
        await _recorder.stop();
      }
    } on Object catch (error, stackTrace) {
      kLogs(
        'Failed to dispose FeedbackMediaService recorder',
        name: 'FeedbackMediaService.dispose',
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }

    await _recorder.dispose();
  }

  Future<FeedbackMediaAttachment> _attachmentFromXFile(
    XFile file, {
    required String mediaType,
  }) async {
    final sizeBytes = File(file.path).lengthSync();

    return FeedbackMediaAttachment(
      localPath: file.path,
      fileName: p.basename(file.path),
      mediaType: mediaType,
      mimeType: lookupMimeType(file.path) ?? _defaultMimeType(mediaType),
      sizeBytes: sizeBytes,
    );
  }

  String _defaultMimeType(String mediaType) {
    switch (mediaType) {
      case 'video':
        return 'video/mp4';
      case 'voice':
        return 'audio/mp4';
      default:
        return 'image/jpeg';
    }
  }
}
