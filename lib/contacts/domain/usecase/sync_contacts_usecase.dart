import '../repository/contact_repository.dart';

class SyncContactsUseCase {
  final ContactRepository _repository;

  SyncContactsUseCase(this._repository);

  Future<void> execute() async {
    await _repository.syncWithRemote();
  }
}
