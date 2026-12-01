import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';

/// Cross-platform image preview widget for feedback attachments.
/// Supports base64 data URIs (`data:image/...;base64,...`) and network/blob URLs
/// on both Web and Mobile without requiring `dart:io` `File`.
class FeedbackImagePreview extends StatelessWidget {
  final String imageSource;
  final double height;
  final BoxFit fit;

  const FeedbackImagePreview({
    super.key,
    required this.imageSource,
    this.height = 100,
    this.fit = BoxFit.cover,
  });

  Uint8List? _tryDecodeDataUri(String source) {
    if (!source.startsWith('data:')) return null;
    final commaIndex = source.indexOf(',');
    if (commaIndex == -1) return null;
    try {
      return base64Decode(source.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _tryDecodeDataUri(imageSource);
    if (bytes != null) {
      return Image.memory(
        bytes,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (imageSource.startsWith('http://') ||
        imageSource.startsWith('https://') ||
        imageSource.startsWith('blob:')) {
      return Image.network(
        imageSource,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      height: height,
      width: height,
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: const Icon(Icons.broken_image, color: Colors.grey),
    );
  }
}
