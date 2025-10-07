import 'package:hive_flutter/hive_flutter.dart';

abstract class SavedContactsManager {
  Future<void> markContactAsSaved(String contactId);
  Future<bool> isContactSaved(String contactId);
  Future<void> removeContactFromSaved(String contactId);
  Future<List<String>> getAllSavedContactIds();
}

class SavedContactsManagerImpl implements SavedContactsManager {
  static const String _boxName = 'saved_contacts';
  static const String _key = 'saved_ids';

  Box? _box;

  Future<Box> get _savedContactsBox async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox(_boxName);
    }
    return _box!;
  }

  @override
  Future<void> markContactAsSaved(String contactId) async {
    try {
      final box = await _savedContactsBox;
      List<String> savedIds = List<String>.from(box.get(_key, defaultValue: []));

      if (!savedIds.contains(contactId)) {
        savedIds.add(contactId);
        await box.put(_key, savedIds);
      }
    } catch (e) {
      throw Exception('Error marking contact as saved: $e');
    }
  }

  @override
  Future<bool> isContactSaved(String contactId) async {
    try {
      final box = await _savedContactsBox;
      List<String> savedIds = List<String>.from(box.get(_key, defaultValue: []));
      return savedIds.contains(contactId);
    } catch (e) {
      throw Exception('Error checking if contact is saved: $e');
    }
  }

  @override
  Future<void> removeContactFromSaved(String contactId) async {
    try {
      final box = await _savedContactsBox;
      List<String> savedIds = List<String>.from(box.get(_key, defaultValue: []));
      savedIds.remove(contactId);
      await box.put(_key, savedIds);
    } catch (e) {
      throw Exception('Error removing contact from saved: $e');
    }
  }

  @override
  Future<List<String>> getAllSavedContactIds() async {
    try {
      final box = await _savedContactsBox;
      return List<String>.from(box.get(_key, defaultValue: []));
    } catch (e) {
      throw Exception('Error getting saved contact IDs: $e');
    }
  }
}
