import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../models/models.dart';

class ContainerPicker extends StatelessWidget {
  final StorageContainer? selectedContainer;
  final Function(StorageContainer) onSelected;

  const ContainerPicker({
    super.key,
    required this.selectedContainer,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Save to container',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Consumer<AppState>(
          builder: (context, appState, _) {
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...appState.containers.map((container) {
                  final isSelected = selectedContainer?.id == container.id;
                  return _ContainerChip(
                    container: container,
                    isSelected: isSelected,
                    onTap: () => onSelected(container),
                  );
                }),
                _AddContainerChip(
                  onCreated: (container) => onSelected(container),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ContainerChip extends StatelessWidget {
  final StorageContainer container;
  final bool isSelected;
  final VoidCallback onTap;

  const _ContainerChip({
    required this.container,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? Theme.of(context).colorScheme.primary
          : Colors.grey[100],
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getIcon(),
                size: 16,
                color: isSelected ? Colors.white : Colors.grey[600],
              ),
              const SizedBox(width: 6),
              Text(
                container.name,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIcon() {
    final name = container.name.toLowerCase();
    if (name.contains('garage')) return Icons.garage;
    if (name.contains('closet')) return Icons.door_sliding;
    if (name.contains('kitchen')) return Icons.kitchen;
    if (name.contains('bedroom')) return Icons.bed;
    if (name.contains('office')) return Icons.computer;
    if (name.contains('bathroom')) return Icons.bathroom;
    if (name.contains('basement')) return Icons.stairs;
    if (name.contains('attic')) return Icons.roofing;
    return Icons.folder;
  }
}

class _AddContainerChip extends StatelessWidget {
  final Function(StorageContainer) onCreated;

  const _AddContainerChip({required this.onCreated});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showCreateDialog(context),
        borderRadius: BorderRadius.circular(20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 6),
                Text(
                  'New location',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New Container'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Location path',
                hintText: 'e.g., Garage > Shelf 2',
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Use > to show hierarchy',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                final appState = context.read<AppState>();
                final container = await appState.createContainer(
                  controller.text.trim(),
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
                onCreated(container);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
