import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:palette_generator/palette_generator.dart';
import '../../domain/entity/contact_entity.dart';
import '../../domain/usecase/add_contact_usecase.dart';
import '../../domain/usecase/delete_contact_usecase.dart';
import '../../domain/usecase/get_all_contacts_usecase.dart';
import '../../domain/usecase/search_contacts_usecase.dart';
import '../../domain/usecase/sync_contacts_usecase.dart';
import '../../domain/usecase/update_contact_usecase.dart';
import '../state/contact_state.dart';
import '../state/contact_detail_state.dart';
import '../state/contact_form_state.dart';

// ============================================
// CONTACT NOTIFIER (Main)
// ============================================

/// Main Contact Notifier
/// Manages contact list, CRUD operations
class ContactNotifier extends StateNotifier<ContactState> {
  final GetAllContactsUseCase _getAllContactsUseCase;
  final AddContactUseCase _addContactUseCase;
  final UpdateContactUseCase _updateContactUseCase;
  final DeleteContactUseCase _deleteContactUseCase;
  final SyncContactsUseCase _syncContactsUseCase;

  ContactNotifier(
    this._getAllContactsUseCase,
    this._addContactUseCase,
    this._updateContactUseCase,
    this._deleteContactUseCase,
    SearchContactsUseCase searchContactsUseCase,
    this._syncContactsUseCase,
  ) : super(ContactInitial());

  Future<void> loadContacts({bool syncFromRemote = false}) async {
    state = ContactLoading();
    try {
      if (syncFromRemote) {
        await _syncContactsUseCase.execute();
      }
      final contacts = await _getAllContactsUseCase.execute();
      state = ContactLoaded(contacts: contacts);
    } catch (e) {
      state = ContactError(e.toString());
    }
  }

  Future<void> syncWithRemote() async {
    try {
      await _syncContactsUseCase.execute();
      await loadContacts();
    } catch (e) {
      state = ContactError(e.toString());
    }
  }

  Future<void> addContact(ContactEntity contact) async {
    try {
      await _addContactUseCase.execute(contact);
      await loadContacts();
    } catch (e) {
      state = ContactError(e.toString());
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await _deleteContactUseCase.execute(id);
      await loadContacts();
    } catch (e) {
      state = ContactError(e.toString());
    }
  }

  Future<void> updateContact(ContactEntity contact) async {
    try {
      await _updateContactUseCase.execute(contact);
      await loadContacts();
    } catch (e) {
      state = ContactError(e.toString());
    }
  }

  void searchContacts(String query) {
    if (state is ContactLoaded) {
      final currentState = state as ContactLoaded;
      state = ContactLoaded(contacts: currentState.contacts, searchQuery: query);
    }
  }

  Future<void> refreshContacts() async {
    await syncWithRemote();
  }
}

// ============================================
// CONTACT DETAIL NOTIFIER
// ============================================

/// Contact Detail Notifier
/// Manages contact detail page UI state
class ContactDetailNotifier extends StateNotifier<ContactDetailState> {
  ContactDetailNotifier(ContactEntity contact, {bool openInEditMode = false})
    : super(ContactDetailState(contact: contact, isEditMode: openInEditMode)) {
    _extractDominantColor();
  }

  void toggleEditMode() {
    state = state.copyWith(isEditMode: !state.isEditMode);
  }

  void setEditMode(bool value) {
    state = state.copyWith(isEditMode: value);
  }

  void updateTempPhotoPath(String? path) {
    if (path == null) {
      state = state.copyWith(clearTempPhoto: true);
    } else {
      state = state.copyWith(tempPhotoPath: path);
    }
    _extractDominantColor();
  }

  void updateContact(ContactEntity contact) {
    state = state.copyWith(contact: contact, isEditMode: false);
  }

  void setSavedStatus(bool isSaved) {
    state = state.copyWith(isSaved: isSaved);
  }

  void cancelEdit() {
    state = state.copyWith(isEditMode: false, clearTempPhoto: true);
  }

  Future<void> _extractDominantColor() async {
    final photoPath = state.currentPhotoPath;

    if (photoPath == null || photoPath.isEmpty) {
      state = state.copyWith(dominantColor: Colors.grey);
      return;
    }

    try {
      ImageProvider imageProvider;
      if (photoPath.startsWith('http')) {
        imageProvider = NetworkImage(photoPath);
      } else {
        imageProvider = FileImage(File(photoPath));
      }

      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        size: const Size(200, 200),
        maximumColorCount: 20,
      );

      Color? color = paletteGenerator.dominantColor?.color ?? paletteGenerator.vibrantColor?.color;

      if (color != null) {
        state = state.copyWith(dominantColor: color);
      }
    } catch (e) {
      state = state.copyWith(dominantColor: Colors.grey);
    }
  }
}

// ============================================
// CONTACT FORM NOTIFIER
// ============================================

/// Contact Form Notifier
/// Manages new/edit contact form state
class ContactFormNotifier extends StateNotifier<ContactFormState> {
  ContactFormNotifier() : super(ContactFormState());

  void updateFirstName(String value) {
    state = state.copyWith(firstName: value);
  }

  void updateLastName(String value) {
    state = state.copyWith(lastName: value);
  }

  void updatePhoneNumber(String value) {
    state = state.copyWith(phoneNumber: value);
  }

  void updatePhotoPath(String? path) {
    if (path == null) {
      state = state.copyWith(clearPhoto: true);
    } else {
      state = state.copyWith(photoPath: path);
    }
  }

  void reset() {
    state = ContactFormState();
  }
}

// ============================================
// SEARCH HISTORY NOTIFIER
// ============================================

/// Search History Notifier
/// Manages search history state and operations
class SearchHistoryNotifier extends StateNotifier<List<String>> {
  final searchHistoryManagerProvider;

  SearchHistoryNotifier(this.searchHistoryManagerProvider) : super([]);

  Future<void> loadHistory() async {
    try {
      final history = await searchHistoryManagerProvider.getSearchHistory();
      state = history;
    } catch (e) {
      state = [];
    }
  }

  Future<void> addQuery(String query) async {
    if (query.trim().isEmpty) return;

    try {
      await searchHistoryManagerProvider.saveSearchQuery(query);
      await loadHistory();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> saveSearchQuery(String query) async {
    await addQuery(query);
  }

  Future<void> removeQuery(String query) async {
    try {
      await searchHistoryManagerProvider.removeSearchQuery(query);
      await loadHistory();
    } catch (e) {
      // Handle error silently
    }
  }

  Future<void> clearAll() async {
    try {
      await searchHistoryManagerProvider.clearSearchHistory();
      state = [];
    } catch (e) {
      // Handle error silently
    }
  }
}
