import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../screens/photo_fullscreen_screen.dart';
import 'bounding_box_overlay.dart';

class PhotoWithBoxes extends StatefulWidget {
  final Uint8List? imageBytes;
  final Widget? placeholder;
  final List<DetectedItem> items;
  final String? selectedItemId;
  final ValueChanged<String> onItemTap;
  final bool highlightMode;
  final bool allowFullscreen;
  final bool enableZoom;

  const PhotoWithBoxes({
    super.key,
    required this.imageBytes,
    required this.items,
    required this.selectedItemId,
    required this.onItemTap,
    this.placeholder,
    this.highlightMode = false,
    this.allowFullscreen = true,
    this.enableZoom = false,
  });

  @override
  State<PhotoWithBoxes> createState() => _PhotoWithBoxesState();
}

class _PhotoWithBoxesState extends State<PhotoWithBoxes> {
  Size? _imageSize;
  final TransformationController _transform = TransformationController();

  bool get _zoomed => _transform.value.getMaxScaleOnAxis() > 1.01;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransform);
    _decodeSize();
  }

  @override
  void dispose() {
    _transform.removeListener(_onTransform);
    _transform.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PhotoWithBoxes oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageBytes != widget.imageBytes) {
      _resetZoom();
      _decodeSize();
    }
  }

  void _onTransform() {
    if (mounted) setState(() {});
  }

  void _resetZoom() {
    _transform.value = Matrix4.identity();
  }

  void _openFullscreen() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => PhotoFullscreenScreen(
          imageBytes: widget.imageBytes,
          placeholder: widget.placeholder,
          items: widget.items,
          selectedItemId: widget.selectedItemId,
          highlightMode: widget.highlightMode,
          onItemTap: widget.onItemTap,
        ),
      ),
    );
  }

  Future<void> _decodeSize() async {
    final bytes = widget.imageBytes;
    if (bytes == null) {
      setState(() => _imageSize = null);
      return;
    }

    try {
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final size = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      codec.dispose();
      if (!mounted) return;
      setState(() => _imageSize = size);
    } catch (_) {
      if (!mounted) return;
      setState(() => _imageSize = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final imageSize = _imageSize;
        final fitted = imageSize == null
            ? Rect.fromLTWH(0, 0, viewport.width, viewport.height)
            : containedImageRect(viewport, imageSize);

        final photo = SizedBox(
          width: viewport.width,
          height: viewport.height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.imageBytes != null && imageSize != null)
                Positioned.fromRect(
                  rect: fitted,
                  child: Image.memory(
                    widget.imageBytes!,
                    fit: BoxFit.fill,
                    gaplessPlayback: true,
                  ),
                )
              else if (widget.placeholder != null)
                Positioned.fill(child: widget.placeholder!)
              else
                const Positioned.fill(
                  child: ColoredBox(color: Color(0xFFF3F4F6)),
                ),
              Positioned.fromRect(
                rect: fitted,
                child: BoundingBoxOverlay(
                  items: widget.items,
                  selectedItemId: widget.selectedItemId,
                  onItemTap: widget.onItemTap,
                  highlightMode: widget.highlightMode,
                ),
              ),
            ],
          ),
        );

        Widget viewer = photo;
        if (widget.enableZoom) {
          viewer = InteractiveViewer(
            transformationController: _transform,
            minScale: 1,
            maxScale: 5,
            panEnabled: _zoomed,
            trackpadScrollCausesScale: true,
            child: GestureDetector(
              onDoubleTap: _resetZoom,
              behavior: HitTestBehavior.translucent,
              child: photo,
            ),
          );
        } else if (widget.allowFullscreen) {
          viewer = GestureDetector(
            onTap: _openFullscreen,
            child: photo,
          );
        }

        if (!widget.allowFullscreen) {
          return viewer;
        }

        return Stack(
          children: [
            viewer,
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: 'Open full screen',
                onPressed: _openFullscreen,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.fullscreen),
              ),
            ),
          ],
        );
      },
    );
  }
}

Rect containedImageRect(Size viewport, Size imageSize) {
  if (viewport.width <= 0 ||
      viewport.height <= 0 ||
      imageSize.width <= 0 ||
      imageSize.height <= 0) {
    return Rect.fromLTWH(0, 0, viewport.width, viewport.height);
  }

  final fitted = applyBoxFit(BoxFit.contain, imageSize, viewport);
  final dest = fitted.destination;
  return Alignment.center.inscribe(dest, Offset.zero & viewport);
}
