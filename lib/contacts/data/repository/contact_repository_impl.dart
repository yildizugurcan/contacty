import '../../domain/entity/contact_entity.dart';
import '../../domain/repository/contact_repository.dart';
import '../datasource/contact_local_data_source.dart';
import '../datasource/contact_remote_data_source.dart';
import '../model/contact_model.dart';

class ContactRepositoryImpl implements ContactRepository {
  final ContactLocalDataSource localDataSource;
  final ContactRemoteDataSource remoteDataSource;

  ContactRepositoryImpl(this.localDataSource, this.remoteDataSource);

  @override
  Future<List<ContactEntity>> getAllContacts() async {
    final models = await localDataSource.getAllContacts();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> addContact(ContactEntity contact) async {
    final model = ContactModel.fromEntity(contact);

    try {
      await remoteDataSource.createContact(model);
      await localDataSource.addContact(model);
    } catch (e) {
      await localDataSource.addContact(model);
      rethrow;
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    try {
      await remoteDataSource.deleteContact(id);
      await localDataSource.deleteContact(id);
    } catch (e) {
      await localDataSource.deleteContact(id);
      rethrow;
    }
  }

  @override
  Future<void> updateContact(ContactEntity contact) async {
    final model = ContactModel.fromEntity(contact);

    try {
      await remoteDataSource.updateContact(model);
      await localDataSource.updateContact(model);
    } catch (e) {
      await localDataSource.updateContact(model);
      rethrow;
    }
  }

  @override
  Future<List<ContactEntity>> searchContacts(String query) async {
    final allContacts = await getAllContacts();
    if (query.isEmpty) return allContacts;

    return allContacts.where((contact) {
      final fullName = contact.fullName.toLowerCase();
      final phoneNumber = contact.phoneNumber.toLowerCase();
      final searchQuery = query.toLowerCase();

      return fullName.contains(searchQuery) || phoneNumber.contains(searchQuery);
    }).toList();
  }

  @override
  Future<void> syncWithRemote() async {
    try {
      final remoteContacts = await remoteDataSource.getAllContacts();
      final localContacts = await localDataSource.getAllContacts();
      for (var contact in localContacts) {
        await localDataSource.deleteContact(contact.id);
      }

      for (var contact in remoteContacts) {
        await localDataSource.addContact(contact);
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<ContactEntity>> getRemoteContacts() async {
    try {
      final models = await remoteDataSource.getAllContacts();
      return models.map((model) => model.toEntity()).toList();
    } catch (e) {
      rethrow;
    }
  }
}
