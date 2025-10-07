import '../entity/contact_entity.dart';
import '../repository/contact_repository.dart';

class SearchContactsUseCase {
  final ContactRepository _repository;

  SearchContactsUseCase(this._repository);

  Future<List<ContactEntity>> execute(String query) async {
    return await _repository.searchContacts(query);
  }
}
