import 'package:equatable/equatable.dart';

class FeedbackMediaAttachment extends Equatable {
  const FeedbackMediaAttachment({
    required this.localPath,
    required this.fileName,
    required this.mediaType,
    required this.mimeType,
    required this.sizeBytes,
    this.isTemporary = false,
  });

  final String localPath;
  final String fileName;
  final String mediaType;
  final String mimeType;
  final int sizeBytes;
  final bool isTemporary;

  @override
  List<Object?> get props => [
    localPath,
    fileName,
    mediaType,
    mimeType,
    sizeBytes,
    isTemporary,
  ];
}
