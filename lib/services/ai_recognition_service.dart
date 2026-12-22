import 'dart:math';
import '../models/models.dart';
import 'package:uuid/uuid.dart';

abstract class AIRecognitionProvider {
  Future<List<DetectedItem>> recognizeItems(String imageData);
}

class SimulatedAIProvider implements AIRecognitionProvider {
  static const _sampleItems = [
    ['USB-C Cable', 'Phone Charger', 'Lightning Cable', 'HDMI Cable'],
    ['AA Batteries', 'AAA Batteries', '9V Battery', 'Coin Cell Battery'],
    ['Screwdriver', 'Allen Wrench', 'Pliers', 'Wire Cutters'],
    ['Tape Measure', 'Level', 'Stud Finder', 'Flashlight'],
    ['Zip Ties', 'Velcro Straps', 'Rubber Bands', 'Twist Ties'],
    ['SD Card', 'USB Drive', 'Memory Card Reader', 'External SSD'],
    ['Earbuds', 'Headphone Adapter', 'Aux Cable', 'Bluetooth Dongle'],
    ['Superglue', 'Electrical Tape', 'Duct Tape', 'Masking Tape'],
    ['Scissors', 'Box Cutter', 'Hobby Knife', 'Wire Stripper'],
    ['Marker', 'Pen', 'Pencil', 'Highlighter'],
  ];

  @override
  Future<List<DetectedItem>> recognizeItems(String imageData) async {
    await Future.delayed(const Duration(milliseconds: 1500));

    final random = Random();
    const uuid = Uuid();
    final numItems = 3 + random.nextInt(5);
    final items = <DetectedItem>[];

    final usedPositions = <List<double>>[];

    for (int i = 0; i < numItems; i++) {
      final categoryIndex = random.nextInt(_sampleItems.length);
      final itemIndex = random.nextInt(_sampleItems[categoryIndex].length);
      final itemName = _sampleItems[categoryIndex][itemIndex];

      double x, y;
      bool overlaps;
      int attempts = 0;

      do {
        x = 0.1 + random.nextDouble() * 0.6;
        y = 0.1 + random.nextDouble() * 0.6;
        overlaps = usedPositions.any((pos) =>
            (pos[0] - x).abs() < 0.15 && (pos[1] - y).abs() < 0.15);
        attempts++;
      } while (overlaps && attempts < 20);

      usedPositions.add([x, y]);

      final width = 0.1 + random.nextDouble() * 0.15;
      final height = 0.08 + random.nextDouble() * 0.12;

      items.add(DetectedItem(
        id: uuid.v4(),
        name: itemName,
        x: x,
        y: y,
        width: width,
        height: height,
        confidence: 0.75 + random.nextDouble() * 0.24,
      ));
    }

    return items;
  }
}

class AIRecognitionService {
  AIRecognitionProvider _provider = SimulatedAIProvider();

  void setProvider(AIRecognitionProvider provider) {
    _provider = provider;
  }

  Future<List<DetectedItem>> recognizeItems(String imageData) {
    return _provider.recognizeItems(imageData);
  }
}
