import 'dart:typed_data';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';

/// Loads Storage objects through the authenticated Firebase SDK instead of
/// embedding long-lived, shareable download-token URLs in Firestore documents.
class SecureStorageImage extends StatefulWidget {
  const SecureStorageImage({super.key, required this.path, this.width, this.height, this.fit = BoxFit.cover, this.placeholder});

  final String? path;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Widget? placeholder;

  @override
  State<SecureStorageImage> createState() => _SecureStorageImageState();
}

class _SecureStorageImageState extends State<SecureStorageImage> {
  late Future<Uint8List?> _imageFuture;

  Future<Uint8List?> _load(String? path) async {
    if (path == null || path.isEmpty) return null;
    try {
      return await FirebaseStorage.instance.ref(path).getData(5 * 1024 * 1024);
    } on FirebaseException {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _imageFuture = _load(widget.path);
  }

  @override
  void didUpdateWidget(covariant SecureStorageImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) _imageFuture = _load(widget.path);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List?>(
        future: _imageFuture,
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null || bytes.isEmpty) return widget.placeholder ?? const SizedBox.shrink();
          return Image.memory(bytes, width: widget.width, height: widget.height, fit: widget.fit, errorBuilder: (_, __, ___) => widget.placeholder ?? const SizedBox.shrink());
        },
      );
}
