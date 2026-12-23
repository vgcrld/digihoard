import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';

class StorageService {
  static const _containersKey = 'digihoard_containers';
  static const _bagsKey = 'digihoard_bags';
  static const _uuid = Uuid();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _ensureSampleData();
  }

  Future<void> _ensureSampleData() async {
    final containers = await getContainers();
    if (containers.isEmpty) {
      await _seedSampleData();
    }
  }

  Future<void> _seedSampleData() async {
    final garageShelf = StorageContainer(
      id: _uuid.v4(),
      name: 'Garage > Top Shelf',
    );

    final closetBox = StorageContainer(
      id: _uuid.v4(),
      name: 'Hall Closet > Electronics Box',
    );

    final toolDrawer = StorageContainer(
      id: _uuid.v4(),
      name: 'Kitchen > Junk Drawer',
    );

    await saveContainer(garageShelf);
    await saveContainer(closetBox);
    await saveContainer(toolDrawer);

    final bag1 = StoredBag(
      id: _uuid.v4(),
      containerId: garageShelf.id,
      imageData: _sampleBagImage1,
      items: [
        DetectedItem(
          id: _uuid.v4(),
          name: 'Screwdriver Set',
          x: 0.15,
          y: 0.2,
          width: 0.25,
          height: 0.15,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Zip Ties (100ct)',
          x: 0.5,
          y: 0.25,
          width: 0.18,
          height: 0.12,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Electrical Tape',
          x: 0.2,
          y: 0.55,
          width: 0.12,
          height: 0.12,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Wire Nuts (Assorted)',
          x: 0.55,
          y: 0.6,
          width: 0.2,
          height: 0.15,
        ),
      ],
      notes: 'General tools bag',
    );

    final bag2 = StoredBag(
      id: _uuid.v4(),
      containerId: closetBox.id,
      imageData: _sampleBagImage2,
      items: [
        DetectedItem(
          id: _uuid.v4(),
          name: 'USB-C Cables (3-pack)',
          x: 0.1,
          y: 0.15,
          width: 0.3,
          height: 0.2,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Lightning Cable',
          x: 0.5,
          y: 0.2,
          width: 0.22,
          height: 0.1,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'SD Card Reader',
          x: 0.15,
          y: 0.5,
          width: 0.15,
          height: 0.1,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'USB Hub',
          x: 0.45,
          y: 0.55,
          width: 0.25,
          height: 0.18,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'HDMI Adapter',
          x: 0.2,
          y: 0.75,
          width: 0.15,
          height: 0.1,
        ),
      ],
      notes: 'Cables and adapters',
    );

    final bag3 = StoredBag(
      id: _uuid.v4(),
      containerId: toolDrawer.id,
      imageData: _sampleBagImage3,
      items: [
        DetectedItem(
          id: _uuid.v4(),
          name: 'AA Batteries (8-pack)',
          x: 0.12,
          y: 0.18,
          width: 0.28,
          height: 0.18,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Superglue',
          x: 0.55,
          y: 0.2,
          width: 0.12,
          height: 0.15,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Scissors',
          x: 0.2,
          y: 0.5,
          width: 0.2,
          height: 0.25,
        ),
        DetectedItem(
          id: _uuid.v4(),
          name: 'Tape Measure',
          x: 0.5,
          y: 0.55,
          width: 0.22,
          height: 0.18,
        ),
      ],
      notes: 'Everyday items',
    );

    await saveBag(bag1);
    await saveBag(bag2);
    await saveBag(bag3);
  }

  Future<List<StorageContainer>> getContainers() async {
    final data = _prefs?.getString(_containersKey);
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((json) => StorageContainer.fromJson(json)).toList();
  }

  Future<StorageContainer?> getContainer(String id) async {
    final containers = await getContainers();
    try {
      return containers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveContainer(StorageContainer container) async {
    final containers = await getContainers();
    final index = containers.indexWhere((c) => c.id == container.id);
    if (index >= 0) {
      containers[index] = container;
    } else {
      containers.add(container);
    }
    await _prefs?.setString(
      _containersKey,
      jsonEncode(containers.map((c) => c.toJson()).toList()),
    );
  }

  Future<List<StoredBag>> getBags() async {
    final data = _prefs?.getString(_bagsKey);
    if (data == null) return [];
    final list = jsonDecode(data) as List;
    return list.map((json) => StoredBag.fromJson(json)).toList();
  }

  Future<List<StoredBag>> getBagsForContainer(String containerId) async {
    final bags = await getBags();
    return bags.where((b) => b.containerId == containerId).toList();
  }

  Future<void> saveBag(StoredBag bag) async {
    final bags = await getBags();
    final index = bags.indexWhere((b) => b.id == bag.id);
    if (index >= 0) {
      bags[index] = bag;
    } else {
      bags.add(bag);
    }
    await _prefs?.setString(
      _bagsKey,
      jsonEncode(bags.map((b) => b.toJson()).toList()),
    );
  }

  Future<void> deleteBag(String bagId) async {
    final bags = await getBags();
    bags.removeWhere((b) => b.id == bagId);
    await _prefs?.setString(
      _bagsKey,
      jsonEncode(bags.map((b) => b.toJson()).toList()),
    );
  }

  Future<List<SearchResult>> search(String query) async {
    final queryLower = query.toLowerCase();
    final bags = await getBags();
    final containers = await getContainers();
    final results = <SearchResult>[];

    for (final bag in bags) {
      final container = containers.firstWhere(
        (c) => c.id == bag.containerId,
        orElse: () => StorageContainer(id: '', name: 'Unknown'),
      );

      for (final item in bag.items) {
        if (!item.isRemoved && item.name.toLowerCase().contains(queryLower)) {
          results.add(SearchResult(
            item: item,
            bag: bag,
            container: container,
          ));
        }
      }
    }

    results.sort((a, b) {
      final aExact = a.item.name.toLowerCase() == queryLower;
      final bExact = b.item.name.toLowerCase() == queryLower;
      if (aExact && !bExact) return -1;
      if (!aExact && bExact) return 1;
      return a.item.name.compareTo(b.item.name);
    });

    return results;
  }

  Future<void> markItemRemoved(String bagId, String itemId) async {
    final bags = await getBags();
    final bagIndex = bags.indexWhere((b) => b.id == bagId);
    if (bagIndex < 0) return;

    final bag = bags[bagIndex];
    final itemIndex = bag.items.indexWhere((i) => i.id == itemId);
    if (itemIndex < 0) return;

    bag.items[itemIndex].isRemoved = true;
    await saveBag(bag);
  }

  Future<void> clearAll() async {
    await _prefs?.remove(_containersKey);
    await _prefs?.remove(_bagsKey);
  }

  static const _sampleBagImage1 = 'SAMPLE_BAG_1';
  static const _sampleBagImage2 = 'SAMPLE_BAG_2';
  static const _sampleBagImage3 = 'SAMPLE_BAG_3';
}
