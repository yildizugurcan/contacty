class ContactFormState {
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? photoPath;

  ContactFormState({this.firstName = '', this.lastName = '', this.phoneNumber = '', this.photoPath});

  ContactFormState copyWith({
    String? firstName,
    String? lastName,
    String? phoneNumber,
    String? photoPath,
    bool clearPhoto = false,
  }) {
    return ContactFormState(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
    );
  }

  bool get isValid {
    return firstName.trim().isNotEmpty || lastName.trim().isNotEmpty || phoneNumber.trim().isNotEmpty;
  }
}
