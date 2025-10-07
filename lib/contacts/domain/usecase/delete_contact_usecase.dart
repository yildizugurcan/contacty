import '../repository/contact_repository.dart';

class DeleteContactUseCase {
  final ContactRepository _repository;

  DeleteContactUseCase(this._repository);

  Future<void> execute(String id) async {
    if (id.trim().isEmpty) {
      throw Exception('Contact ID is required');
    }

    await _repository.deleteContact(id);
  }
}
