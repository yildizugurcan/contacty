import '../entity/contact_entity.dart';
import '../repository/contact_repository.dart';
import 'upload_image_usecase.dart';

class UpdateContactUseCase {
  final ContactRepository _repository;
  final UploadImageUseCase _uploadImageUseCase;

  UpdateContactUseCase(this._repository, this._uploadImageUseCase);

  Future<void> execute(ContactEntity contact) async {
    if (contact.firstName.trim().isEmpty || contact.lastName.trim().isEmpty) {
      throw Exception('First name and last name are required');
    }
    final uploadedPhotoPath = await _uploadImageUseCase.execute(contact.photoPath);

    final updatedContact = ContactEntity(
      id: contact.id,
      firstName: contact.firstName,
      lastName: contact.lastName,
      phoneNumber: contact.phoneNumber,
      photoPath: uploadedPhotoPath,
      createdAt: contact.createdAt,
    );

    await _repository.updateContact(updatedContact);
  }
}
