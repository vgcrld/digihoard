import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/models.dart';
import '../widgets/bounding_box_overlay.dart';

class ContainerDetailScreen extends StatelessWidget {
  final String containerId;

  const ContainerDetailScreen({super.key, required this.containerId});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, _) {
        final container = appState.getContainer(containerId);
        final bags = appState.getBagsForContainer(containerId);

        if (container == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Container not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(container.name),
            centerTitle: true,
            elevation: 0,
          ),
          body: bags.isEmpty
              ? _buildEmptyState(context)
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bags.length,
                  itemBuilder: (context, index) {
                    return _BagCard(bag: bags[index]);
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'No bags yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Snap a bag to add items here',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _BagCard extends StatefulWidget {
  final StoredBag bag;

  const _BagCard({required this.bag});

  @override
  State<_BagCard> createState() => _BagCardState();
}

class _BagCardState extends State<_BagCard> {
  bool _isExpanded = false;
  String? _selectedItemId;

  @override
  Widget build(BuildContext context) {
    final activeItems = widget.bag.items.where((i) => !i.isRemoved).toList();
    final isSample = widget.bag.imageData.startsWith('SAMPLE_BAG');
    Uint8List? imageBytes;

    if (!isSample) {
      try {
        imageBytes = base64Decode(widget.bag.imageData);
      } catch (_) {}
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Center(
                        child: Text(
                          '${activeItems.length}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${activeItems.length} item${activeItems.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(widget.bag.capturedAt),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey[400],
                  ),
                ],
              ),
            ),
          ),
          if (_isExpanded) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                height: 200,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey[100],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (isSample)
                          _buildSamplePlaceholder()
                        else if (imageBytes != null)
                          Image.memory(imageBytes, fit: BoxFit.cover)
                        else
                          _buildSamplePlaceholder(),
                        BoundingBoxOverlay(
                          items: activeItems,
                          selectedItemId: _selectedItemId,
                          onItemTap: (itemId) {
                            setState(() {
                              _selectedItemId =
                                  _selectedItemId == itemId ? null : itemId;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: activeItems.map((item) {
                  final isSelected = item.id == _selectedItemId;
                  return ActionChip(
                    label: Text(item.name),
                    backgroundColor: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey[100],
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontSize: 13,
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedItemId =
                            _selectedItemId == item.id ? null : item.id;
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildSamplePlaceholder() {
    final colorIndex = widget.bag.imageData == 'SAMPLE_BAG_1'
        ? 0
        : widget.bag.imageData == 'SAMPLE_BAG_2'
            ? 1
            : 2;
    final colors = [
      Colors.orange[100]!,
      Colors.blue[100]!,
      Colors.green[100]!,
    ];
    final icons = [
      Icons.build,
      Icons.cable,
      Icons.kitchen,
    ];

    return ColoredBox(
      color: colors[colorIndex],
      child: Center(
        child: Icon(
          icons[colorIndex],
          size: 48,
          color: colors[colorIndex].withRed(
            (colors[colorIndex].red * 0.6).round(),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}
