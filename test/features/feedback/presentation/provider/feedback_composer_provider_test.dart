import 'package:feedback_to_vfd/features/feedback/data/data_sources/feedback_media_service.dart';
import 'package:feedback_to_vfd/features/feedback/domain/entities/feedback_media_attachment.dart';
import 'package:feedback_to_vfd/features/feedback/presentation/provider/feedback_composer_provider.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedbackComposerProvider', () {
    test('selects gallery attachment when gallery media is chosen', () async {
      const attachment = FeedbackMediaAttachment(
        localPath: '/tmp/screenshot.jpg',
        fileName: 'screenshot.jpg',
        mediaType: 'gallery',
        mimeType: 'image/jpeg',
        sizeBytes: 1024,
      );

      final provider = FeedbackComposerProvider(
        mediaService: _FakeFeedbackMediaService(galleryAttachment: attachment),
      );

      await provider.selectType('gallery');
      await provider.attachForSelectedType();

      expect(provider.selectedType, 'gallery');
      expect(provider.selectedAttachment, attachment);
    });

    test('stores a voice attachment after recording stops', () async {
      const attachment = FeedbackMediaAttachment(
        localPath: '/tmp/voice.m4a',
        fileName: 'voice.m4a',
        mediaType: 'voice',
        mimeType: 'audio/mp4',
        sizeBytes: 2048,
        isTemporary: true,
      );

      final provider = FeedbackComposerProvider(
        mediaService: _FakeFeedbackMediaService(voiceAttachment: attachment),
      );

      await provider.selectType('voice');
      final didStart = await provider.toggleVoiceRecording();
      final didStop = await provider.toggleVoiceRecording();

      expect(didStart, isTrue);
      expect(didStop, isTrue);
      expect(provider.selectedAttachment, attachment);
      expect(provider.isRecording, isFalse);
    });

    test(
      'selects gallery video attachment when video media is chosen',
      () async {
        const attachment = FeedbackMediaAttachment(
          localPath: '/tmp/clip.mp4',
          fileName: 'clip.mp4',
          mediaType: 'video',
          mimeType: 'video/mp4',
          sizeBytes: 4096,
        );

        final provider = FeedbackComposerProvider(
          mediaService: _FakeFeedbackMediaService(videoAttachment: attachment),
        );

        await provider.selectType('video');
        await provider.attachForSelectedType();

        expect(provider.selectedType, 'video');
        expect(provider.selectedAttachment, attachment);
      },
    );
  });
}

class _FakeFeedbackMediaService implements FeedbackMediaService {
  _FakeFeedbackMediaService({
    this.galleryAttachment,
    this.videoAttachment,
    this.voiceAttachment,
  });

  final FeedbackMediaAttachment? galleryAttachment;
  final FeedbackMediaAttachment? videoAttachment;
  final FeedbackMediaAttachment? voiceAttachment;

  @override
  Future<void> discardAttachment(FeedbackMediaAttachment attachment) async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<FeedbackMediaAttachment?> pickGalleryImage() async {
    return galleryAttachment;
  }

  @override
  Future<FeedbackMediaAttachment?> recordVideo() async {
    return videoAttachment;
  }

  @override
  Future<bool> startVoiceRecording() async {
    return true;
  }

  @override
  Future<FeedbackMediaAttachment?> stopVoiceRecording() async {
    return voiceAttachment;
  }
}
