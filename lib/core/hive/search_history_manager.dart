import 'package:hive_flutter/hive_flutter.dart';

abstract class SearchHistoryManager {
  Future<void> saveSearchQuery(String query);
  Future<List<String>> getSearchHistory();
  Future<void> removeSearchQuery(String query);
  Future<void> clearSearchHistory();
}

class SearchHistoryManagerImpl implements SearchHistoryManager {
  static const String _boxName = 'search_history';
  static const String _key = 'queries';
  static const int _maxHistoryItems = 10;

  Box? _box;

  Future<Box> get _searchHistoryBox async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox(_boxName);
    }
    return _box!;
  }

  @override
  Future<void> saveSearchQuery(String query) async {
    try {
      if (query.trim().isEmpty) return;

      final box = await _searchHistoryBox;
      List<String> history = List<String>.from(box.get(_key, defaultValue: []));

      history.remove(query);
      history.insert(0, query);

      if (history.length > _maxHistoryItems) {
        history = history.sublist(0, _maxHistoryItems);
      }

      await box.put(_key, history);
    } catch (e) {
      throw Exception('Error saving search query: $e');
    }
  }

  @override
  Future<List<String>> getSearchHistory() async {
    try {
      final box = await _searchHistoryBox;
      return List<String>.from(box.get(_key, defaultValue: []));
    } catch (e) {
      throw Exception('Error getting search history: $e');
    }
  }

  @override
  Future<void> removeSearchQuery(String query) async {
    try {
      final box = await _searchHistoryBox;
      List<String> history = List<String>.from(box.get(_key, defaultValue: []));
      history.remove(query);
      await box.put(_key, history);
    } catch (e) {
      throw Exception('Error removing search query: $e');
    }
  }

  @override
  Future<void> clearSearchHistory() async {
    try {
      final box = await _searchHistoryBox;
      await box.delete(_key);
    } catch (e) {
      throw Exception('Error clearing search history: $e');
    }
  }
}
