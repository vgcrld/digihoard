import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/bounding_box_overlay.dart';

class ItemDetailScreen extends StatelessWidget {
  final SearchResult result;

  const ItemDetailScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final isSample = result.bag.imageData.startsWith('SAMPLE_BAG');
    Uint8List? imageBytes;
    
    if (!isSample) {
      try {
        imageBytes = base64Decode(result.bag.imageData);
      } catch (_) {}
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(result.item.name),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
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
                        items: [result.item],
                        selectedItemId: result.item.id,
                        onItemTap: (_) {},
                        highlightMode: true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        result.item.name,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 20),
                      _buildInfoRow(
                        context,
                        icon: Icons.location_on,
                        label: 'Location',
                        value: result.container.name,
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        context,
                        icon: Icons.calendar_today,
                        label: 'Captured',
                        value: _formatDate(result.bag.capturedAt),
                      ),
                      const SizedBox(height: 16),
                      _buildInfoRow(
                        context,
                        icon: Icons.psychology,
                        label: 'AI Confidence',
                        value: '${(result.item.confidence * 100).round()}%',
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _markAsRemoved(context),
                          icon: const Icon(Icons.close),
                          label: const Text('Mark as Removed'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSamplePlaceholder() {
    final colorIndex = result.bag.imageData == 'SAMPLE_BAG_1'
        ? 0
        : result.bag.imageData == 'SAMPLE_BAG_2'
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
          size: 64,
          color: colors[colorIndex].withRed(
            (colors[colorIndex].red * 0.6).round(),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _markAsRemoved(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Mark as Removed?'),
        content: Text(
          'Mark "${result.item.name}" as removed from this bag? '
          'It will no longer appear in search results.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AppState>().markItemRemoved(
            result.bag.id,
            result.item.id,
          );
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${result.item.name}" marked as removed'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }
}
