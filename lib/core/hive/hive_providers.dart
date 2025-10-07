import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'search_history_manager.dart';
import 'saved_contacts_manager.dart';

// Search History Manager Provider
final searchHistoryManagerProvider = Provider<SearchHistoryManager>((ref) {
  return SearchHistoryManagerImpl();
});

// Saved Contacts Manager Provider
final savedContactsManagerProvider = Provider<SavedContactsManager>((ref) {
  return SavedContactsManagerImpl();
});
