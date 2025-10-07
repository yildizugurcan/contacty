class ContactEntity {
  final String id;
  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? photoPath;
  final DateTime? createdAt;

  ContactEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.photoPath,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName';
}
