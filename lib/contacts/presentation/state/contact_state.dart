import '../../domain/entity/contact_entity.dart';

abstract class ContactState {}

class ContactInitial extends ContactState {}

class ContactLoading extends ContactState {}

class ContactLoaded extends ContactState {
  final List<ContactEntity> contacts;
  final String searchQuery;

  ContactLoaded({required this.contacts, this.searchQuery = ''});

  List<ContactEntity> get filteredContacts {
    if (searchQuery.isEmpty) return contacts;

    return contacts.where((contact) {
      final fullName = contact.fullName.toLowerCase();
      final phoneNumber = contact.phoneNumber.toLowerCase();
      final query = searchQuery.toLowerCase();

      return fullName.contains(query) || phoneNumber.contains(query);
    }).toList();
  }
}

class ContactError extends ContactState {
  final String message;

  ContactError(this.message);
}
