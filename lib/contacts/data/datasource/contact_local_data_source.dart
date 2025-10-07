import 'package:hive/hive.dart';
import '../model/contact_model.dart';

abstract class ContactLocalDataSource {
  Future<List<ContactModel>> getAllContacts();
  Future<void> addContact(ContactModel contact);
  Future<void> deleteContact(String id);
  Future<void> updateContact(ContactModel contact);
}

class ContactLocalDataSourceImpl implements ContactLocalDataSource {
  static const String _boxName = 'contacts';

  Future<Box<ContactModel>> get _box async => await Hive.openBox<ContactModel>(_boxName);

  @override
  Future<List<ContactModel>> getAllContacts() async {
    final box = await _box;
    return box.values.toList();
  }

  @override
  Future<void> addContact(ContactModel contact) async {
    final box = await _box;
    await box.put(contact.id, contact);
  }

  @override
  Future<void> deleteContact(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  @override
  Future<void> updateContact(ContactModel contact) async {
    final box = await _box;
    await box.put(contact.id, contact);
  }
}
