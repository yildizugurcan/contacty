import '../entity/contact_entity.dart';

abstract class ContactRepository {
  Future<List<ContactEntity>> getAllContacts();
  Future<void> addContact(ContactEntity contact);
  Future<void> deleteContact(String id);
  Future<void> updateContact(ContactEntity contact);
  Future<List<ContactEntity>> searchContacts(String query);
  Future<void> syncWithRemote();
  Future<List<ContactEntity>> getRemoteContacts();
}
