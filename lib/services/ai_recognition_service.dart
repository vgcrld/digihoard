import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../models/models.dart';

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

class GrokAIProvider implements AIRecognitionProvider {
  GrokAIProvider({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<DetectedItem>> recognizeItems(String imageData) async {
    if (imageData.startsWith('SAMPLE_BAG')) {
      return SimulatedAIProvider().recognizeItems(imageData);
    }

    final response = await _client
        .post(
          Uri.base.resolve('api/recognize'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({'imageData': imageData}),
        )
        .timeout(const Duration(minutes: 5));

    Map<String, dynamic> payload;
    try {
      payload = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw Exception(
        'Recognition server returned an unreadable response (${response.statusCode}).',
      );
    }

    if (response.statusCode != 200) {
      final message = payload['error']?.toString() ??
          'Recognition failed (${response.statusCode}).';
      throw Exception(message);
    }

    final rawItems = payload['items'];
    if (rawItems is! List) {
      throw Exception('Recognition server returned no items.');
    }

    const uuid = Uuid();
    return rawItems.map((raw) {
      final item = raw as Map<String, dynamic>;
      return DetectedItem(
        id: uuid.v4(),
        name: (item['name'] as String?)?.trim().isNotEmpty == true
            ? (item['name'] as String).trim()
            : 'Unknown item',
        x: _clamp01(item['x']),
        y: _clamp01(item['y']),
        width: _clampSize(item['width']),
        height: _clampSize(item['height']),
        confidence: _clamp01(item['confidence'] ?? 0.8),
      );
    }).toList();
  }

  double _clamp01(Object? value) {
    final number = value is num ? value.toDouble() : 0.0;
    if (number < 0) return 0;
    if (number > 1) return 1;
    return number;
  }

  double _clampSize(Object? value) {
    final number = _clamp01(value);
    return number < 0.02 ? 0.02 : number;
  }
}

class AIRecognitionService {
  AIRecognitionProvider _provider = GrokAIProvider();

  void setProvider(AIRecognitionProvider provider) {
    _provider = provider;
  }

  Future<List<DetectedItem>> recognizeItems(String imageData) {
    return _provider.recognizeItems(imageData);
  }
}
