import 'package:flutter/material.dart';
import '../models/models.dart';

class BoundingBoxOverlay extends StatelessWidget {
  final List<DetectedItem> items;
  final String? selectedItemId;
  final Function(String) onItemTap;
  final bool highlightMode;

  const BoundingBoxOverlay({
    super.key,
    required this.items,
    required this.selectedItemId,
    required this.onItemTap,
    this.highlightMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (highlightMode) {
          DetectedItem? selected;
          for (final item in items) {
            if (item.id == selectedItemId) {
              selected = item;
              break;
            }
          }
          selected ??= items.isEmpty ? null : items.first;
          if (selected == null) {
            return const SizedBox.expand();
          }
          if (selected.isRemoved) {
            return _RemovedSpotlight(item: selected);
          }
          return _SpotlightOverlay(item: selected);
        }

        return Stack(
          children: items.map((item) {
            final isSelected = item.id == selectedItemId;
            final left = item.x * constraints.maxWidth;
            final top = item.y * constraints.maxHeight;
            final width = item.width * constraints.maxWidth;
            final height = item.height * constraints.maxHeight;

            return Positioned(
              left: left,
              top: top,
              width: width,
              height: height,
              child: GestureDetector(
                onTap: () => onItemTap(item.id),
                child: item.isRemoved
                    ? _RemovedBox(item: item)
                    : _BoundingBox(
                        item: item,
                        isSelected: isSelected,
                      ),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _BoundingBox extends StatelessWidget {
  final DetectedItem item;
  final bool isSelected;

  const _BoundingBox({
    required this.item,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? Theme.of(context).colorScheme.primary
        : Colors.amber;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(
          color: color,
          width: isSelected ? 3 : 2,
        ),
        borderRadius: BorderRadius.circular(4),
        color: color.withOpacity(isSelected ? 0.2 : 0.1),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: -20,
            left: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemovedBox extends StatelessWidget {
  final DetectedItem item;

  const _RemovedBox({required this.item});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.red.shade700, width: 2),
        borderRadius: BorderRadius.circular(4),
        color: Colors.black.withOpacity(0.45),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _RemovedXPainter()),
          ),
          Positioned(
            top: -20,
            left: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.red.shade700,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Text(
                  '${item.name} · Removed',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RemovedSpotlight extends StatelessWidget {
  final DetectedItem item;

  const _RemovedSpotlight({required this.item});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RemovedSpotlightPainter(item: item),
      child: const SizedBox.expand(),
    );
  }
}

class _RemovedXPainter extends CustomPainter {
  const _RemovedXPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red.shade700
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const inset = 6.0;
    canvas.drawLine(
      const Offset(inset, inset),
      Offset(size.width - inset, size.height - inset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - inset, inset),
      Offset(inset, size.height - inset),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _RemovedXPainter oldDelegate) => false;
}

class _RemovedSpotlightPainter extends CustomPainter {
  final DetectedItem item;

  const _RemovedSpotlightPainter({required this.item});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xB3000000),
    );

    final hole = Rect.fromLTWH(
      item.x * size.width,
      item.y * size.height,
      item.width * size.width,
      item.height * size.height,
    ).inflate(6).intersect(Offset.zero & size);

    canvas.drawRRect(
      RRect.fromRectAndRadius(hole, const Radius.circular(10)),
      Paint()..color = const Color(0x66000000),
    );

    final xPaint = Paint()
      ..color = Colors.red.shade700
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(hole.topLeft + const Offset(8, 8), hole.bottomRight - const Offset(8, 8), xPaint);
    canvas.drawLine(hole.topRight + const Offset(-8, 8), hole.bottomLeft + const Offset(8, -8), xPaint);

    canvas.drawRRect(
      RRect.fromRectAndRadius(hole, const Radius.circular(10)),
      Paint()
        ..color = Colors.red.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    final label = TextPainter(
      text: TextSpan(
        text: '${item.name} · Removed',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.lineThrough,
          decorationColor: Colors.white,
        ),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 16);

    final labelWidth = label.width + 12;
    final labelHeight = label.height + 6;
    var labelLeft = hole.left;
    if (labelLeft + labelWidth > size.width - 8) {
      labelLeft = size.width - labelWidth - 8;
    }
    if (labelLeft < 8) labelLeft = 8;
    var labelTop = hole.top - labelHeight - 6;
    if (labelTop < 8) {
      labelTop = hole.bottom + 6;
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(labelLeft, labelTop, labelWidth, labelHeight),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.red.shade700,
    );
    label.paint(canvas, Offset(labelLeft + 6, labelTop + 3));
  }

  @override
  bool shouldRepaint(covariant _RemovedSpotlightPainter oldDelegate) {
    return oldDelegate.item.id != item.id ||
        oldDelegate.item.isRemoved != item.isRemoved;
  }
}

class _SpotlightOverlay extends StatelessWidget {
  final DetectedItem item;

  const _SpotlightOverlay({required this.item});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SpotlightPainter(
        item: item,
        accent: Theme.of(context).colorScheme.primary,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  final DetectedItem item;
  final Color accent;

  const _SpotlightPainter({
    required this.item,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Rect.fromLTWH(
      item.x * size.width,
      item.y * size.height,
      item.width * size.width,
      item.height * size.height,
    ).inflate(6).intersect(Offset.zero & size);
    final rrect = RRect.fromRectAndRadius(hole, const Radius.circular(10));

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xB3000000),
    );
    canvas.drawRRect(
      rrect,
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.drawRRect(
      rrect.inflate(2),
      Paint()
        ..color = accent.withOpacity(0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final label = TextPainter(
      text: TextSpan(
        text: item.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width - 16);

    final labelWidth = label.width + 12;
    final labelHeight = label.height + 6;
    var labelLeft = hole.left;
    if (labelLeft + labelWidth > size.width - 8) {
      labelLeft = size.width - labelWidth - 8;
    }
    if (labelLeft < 8) labelLeft = 8;
    var labelTop = hole.top - labelHeight - 6;
    if (labelTop < 8) {
      labelTop = hole.bottom + 6;
    }

    final labelRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(labelLeft, labelTop, labelWidth, labelHeight),
      const Radius.circular(6),
    );
    canvas.drawRRect(labelRect, Paint()..color = accent);
    label.paint(canvas, Offset(labelLeft + 6, labelTop + 3));
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) {
    return oldDelegate.item.id != item.id ||
        oldDelegate.item.x != item.x ||
        oldDelegate.item.y != item.y ||
        oldDelegate.item.width != item.width ||
        oldDelegate.item.height != item.height ||
        oldDelegate.accent != accent;
  }
}
