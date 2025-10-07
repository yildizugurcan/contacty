import 'package:flutter/material.dart';
import '../../domain/entity/contact_entity.dart';

class ContactDetailState {
  final ContactEntity contact;
  final bool isEditMode;
  final String? tempPhotoPath;
  final Color dominantColor;
  final bool isSaved;

  ContactDetailState({
    required this.contact,
    this.isEditMode = false,
    this.tempPhotoPath,
    this.dominantColor = Colors.grey,
    this.isSaved = false,
  });

  ContactDetailState copyWith({
    ContactEntity? contact,
    bool? isEditMode,
    String? tempPhotoPath,
    bool clearTempPhoto = false,
    Color? dominantColor,
    bool? isSaved,
  }) {
    return ContactDetailState(
      contact: contact ?? this.contact,
      isEditMode: isEditMode ?? this.isEditMode,
      tempPhotoPath: clearTempPhoto ? null : (tempPhotoPath ?? this.tempPhotoPath),
      dominantColor: dominantColor ?? this.dominantColor,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  String? get currentPhotoPath => tempPhotoPath ?? contact.photoPath;
}
