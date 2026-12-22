import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'storage_service.dart';
import 'ai_recognition_service.dart';

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final AIRecognitionService _aiService = AIRecognitionService();

  List<StorageContainer> _containers = [];
  List<StoredBag> _bags = [];
  List<SearchResult> _searchResults = [];
  bool _isLoading = false;
  String? _error;

  List<StorageContainer> get containers => _containers;
  List<StoredBag> get bags => _bags;
  List<SearchResult> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _storage.init();
      await refresh();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    _containers = await _storage.getContainers();
    _bags = await _storage.getBags();
    notifyListeners();
  }

  Future<List<DetectedItem>> recognizeItems(String imageData) async {
    return await _aiService.recognizeItems(imageData);
  }

  Future<StorageContainer> createContainer(String name) async {
    final container = StorageContainer(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
    );
    await _storage.saveContainer(container);
    await refresh();
    return container;
  }

  Future<void> saveBag(StoredBag bag) async {
    await _storage.saveBag(bag);
    await refresh();
  }

  Future<void> search(String query) async {
    if (query.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _searchResults = await _storage.search(query);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markItemRemoved(String bagId, String itemId) async {
    await _storage.markItemRemoved(bagId, itemId);
    await refresh();
    if (_searchResults.isNotEmpty) {
      _searchResults.removeWhere(
        (r) => r.bag.id == bagId && r.item.id == itemId,
      );
      notifyListeners();
    }
  }

  StorageContainer? getContainer(String id) {
    try {
      return _containers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  List<StoredBag> getBagsForContainer(String containerId) {
    return _bags.where((b) => b.containerId == containerId).toList();
  }
}
