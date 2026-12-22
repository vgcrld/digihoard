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
                child: highlightMode
                    ? _HighlightBox(item: item)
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

class _HighlightBox extends StatefulWidget {
  final DetectedItem item;

  const _HighlightBox({required this.item});

  @override
  State<_HighlightBox> createState() => _HighlightBoxState();
}

class _HighlightBoxState extends State<_HighlightBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 0.6).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 4,
            ),
            borderRadius: BorderRadius.circular(8),
            color: Theme.of(context)
                .colorScheme
                .primary
                .withOpacity(_animation.value),
            boxShadow: [
              BoxShadow(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withOpacity(_animation.value),
                blurRadius: 20,
                spreadRadius: 4,
              ),
            ],
          ),
        );
      },
    );
  }
}
