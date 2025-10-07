import '../entity/contact_entity.dart';
import '../repository/contact_repository.dart';

class GetAllContactsUseCase {
  final ContactRepository _repository;

  GetAllContactsUseCase(this._repository);

  Future<List<ContactEntity>> execute() async {
    return await _repository.getAllContacts();
  }
}
