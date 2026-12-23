import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../widgets/photo_with_boxes.dart';

class PhotoFullscreenScreen extends StatefulWidget {
  final Uint8List? imageBytes;
  final Widget? placeholder;
  final List<DetectedItem> items;
  final String? selectedItemId;
  final ValueChanged<String>? onItemTap;
  final bool highlightMode;

  const PhotoFullscreenScreen({
    super.key,
    required this.imageBytes,
    required this.items,
    required this.selectedItemId,
    this.placeholder,
    this.onItemTap,
    this.highlightMode = false,
  });

  @override
  State<PhotoFullscreenScreen> createState() => _PhotoFullscreenScreenState();
}

class _PhotoFullscreenScreenState extends State<PhotoFullscreenScreen> {
  late String? _selectedItemId;

  @override
  void initState() {
    super.initState();
    _selectedItemId = widget.selectedItemId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: PhotoWithBoxes(
                imageBytes: widget.imageBytes,
                placeholder: widget.placeholder,
                items: widget.items,
                selectedItemId: _selectedItemId,
                highlightMode: widget.highlightMode,
                allowFullscreen: false,
                enableZoom: true,
                onItemTap: (itemId) {
                  setState(() {
                    _selectedItemId =
                        _selectedItemId == itemId ? null : itemId;
                  });
                  widget.onItemTap?.call(itemId);
                },
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
