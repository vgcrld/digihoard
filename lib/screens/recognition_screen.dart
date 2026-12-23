import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/app_state.dart';
import '../widgets/container_picker.dart';
import '../widgets/photo_with_boxes.dart';

class RecognitionScreen extends StatefulWidget {
  final String imageData;
  final Uint8List? imageBytes;

  const RecognitionScreen({
    super.key,
    required this.imageData,
    this.imageBytes,
  });

  @override
  State<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends State<RecognitionScreen> {
  List<DetectedItem> _detectedItems = [];
  bool _isProcessing = true;
  String? _error;
  String? _selectedItemId;
  StorageContainer? _selectedContainer;
  final _editControllers = <String, TextEditingController>{};

  bool get _isSampleBag => widget.imageData.startsWith('SAMPLE_BAG');

  @override
  void initState() {
    super.initState();
    _runRecognition();
  }

  @override
  void dispose() {
    for (final controller in _editControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _runRecognition() async {
    final appState = context.read<AppState>();

    try {
      final items = await appState.recognizeItems(widget.imageData);
      if (!mounted) return;
      setState(() {
        _detectedItems = items;
        _isProcessing = false;
        _error = null;
        for (final item in items) {
          _editControllers[item.id] = TextEditingController(text: item.name);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _error = e.toString()
            .replaceFirst('Exception: ', '')
            .replaceFirst(
              'TimeoutException after 0:05:00.000000: Future not completed',
              'Grok took too long to analyze this photo. Try again.',
            );
      });
    }
  }

  void _updateItemName(String itemId, String newName) {
    final index = _detectedItems.indexWhere((i) => i.id == itemId);
    if (index >= 0) {
      setState(() {
        _detectedItems[index] = DetectedItem(
          id: _detectedItems[index].id,
          name: newName,
          x: _detectedItems[index].x,
          y: _detectedItems[index].y,
          width: _detectedItems[index].width,
          height: _detectedItems[index].height,
          confidence: _detectedItems[index].confidence,
        );
      });
    }
  }

  void _removeItem(String itemId) {
    setState(() {
      _detectedItems.removeWhere((i) => i.id == itemId);
      _editControllers.remove(itemId)?.dispose();
      if (_selectedItemId == itemId) {
        _selectedItemId = null;
      }
    });
  }

  Future<void> _saveBag() async {
    if (_selectedContainer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a container location')),
      );
      return;
    }

    if (_detectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No items to save')),
      );
      return;
    }

    final appState = context.read<AppState>();

    for (final item in _detectedItems) {
      final controller = _editControllers[item.id];
      if (controller != null && controller.text != item.name) {
        _updateItemName(item.id, controller.text);
      }
    }

    final bag = StoredBag(
      id: const Uuid().v4(),
      containerId: _selectedContainer!.id,
      imageData: widget.imageData,
      items: _detectedItems,
    );

    await appState.saveBag(bag);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved ${_detectedItems.length} items to ${_selectedContainer!.name}',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Items'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (!_isProcessing && _detectedItems.isNotEmpty)
            TextButton(
              onPressed: _saveBag,
              child: const Text('Save'),
            ),
        ],
      ),
      body: _isProcessing
          ? _buildProcessingView()
          : _error != null
              ? _buildErrorView()
              : _buildResultsView(),
    );
  }

  Widget _buildProcessingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 24),
          Text(
            _isSampleBag
                ? 'Loading demo detections...'
                : 'Grok is analyzing your photo...',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            _isSampleBag
                ? 'Sample bags use placeholder names'
                : 'This can take a minute on a cluttered photo',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[400]),
            const SizedBox(height: 16),
            Text(
              'Could not analyze this photo',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? 'Recognition failed.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _isProcessing = true;
                  _error = null;
                });
                _runRecognition();
              },
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsView() {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: _buildImagePreview(),
        ),
        Expanded(
          flex: 5,
          child: _buildItemsList(),
        ),
      ],
    );
  }

  Widget _buildImagePreview() {
    final isSample = widget.imageData.startsWith('SAMPLE_BAG');
    
    return Padding(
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
          child: PhotoWithBoxes(
            imageBytes: isSample ? null : widget.imageBytes,
            placeholder: _buildSampleBagPlaceholder(),
            items: _detectedItems,
            selectedItemId: _selectedItemId,
            onItemTap: (itemId) {
              setState(() {
                _selectedItemId = _selectedItemId == itemId ? null : itemId;
              });
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSampleBagPlaceholder() {
    final colorIndex = widget.imageData == 'SAMPLE_BAG_1'
        ? 0
        : widget.imageData == 'SAMPLE_BAG_2'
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icons[colorIndex],
              size: 64,
              color: colors[colorIndex].withRed(
                (colors[colorIndex].red * 0.6).round(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sample Bag Preview',
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Text(
                  '${_detectedItems.length} items detected',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _showAddItemDialog(),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Add'),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: ContainerPicker(
              selectedContainer: _selectedContainer,
              onSelected: (container) {
                setState(() => _selectedContainer = container);
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _detectedItems.length,
              itemBuilder: (context, index) {
                final item = _detectedItems[index];
                final isSelected = item.id == _selectedItemId;
                return _ItemCard(
                  item: item,
                  controller: _editControllers[item.id]!,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      _selectedItemId = isSelected ? null : item.id;
                    });
                  },
                  onRemove: () => _removeItem(item.id),
                  onNameChanged: (name) => _updateItemName(item.id, name),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedContainer != null && _detectedItems.isNotEmpty
                      ? _saveBag
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    disabledBackgroundColor: Colors.grey[300],
                  ),
                  child: Text(
                    _selectedContainer == null
                        ? 'Select a container'
                        : 'Save to ${_selectedContainer!.name}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog() {
    final nameController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Item name',
            hintText: 'e.g., USB Cable',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty) {
                final newItem = DetectedItem(
                  id: const Uuid().v4(),
                  name: nameController.text.trim(),
                  x: 0.4,
                  y: 0.4,
                  width: 0.2,
                  height: 0.15,
                  confidence: 1.0,
                );
                setState(() {
                  _detectedItems.add(newItem);
                  _editControllers[newItem.id] = TextEditingController(
                    text: newItem.name,
                  );
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  final DetectedItem item;
  final TextEditingController controller;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final ValueChanged<String> onNameChanged;

  const _ItemCard({
    required this.item,
    required this.controller,
    required this.isSelected,
    required this.onTap,
    required this.onRemove,
    required this.onNameChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Colors.grey[200]!,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).colorScheme.primary
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const SizedBox(width: 8, height: 40),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onNameChanged,
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Text(
                '${(item.confidence * 100).round()}%',
                style: TextStyle(
                  color: Colors.grey[500],
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRemove,
                icon: Icon(Icons.close, color: Colors.grey[400], size: 20),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
