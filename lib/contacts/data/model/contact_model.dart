import 'package:hive/hive.dart';
import '../../domain/entity/contact_entity.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 0)
class ContactModel extends ContactEntity {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String firstName;

  @HiveField(2)
  final String lastName;

  @HiveField(3)
  final String phoneNumber;

  @HiveField(4)
  final String? photoPath;

  @HiveField(5)
  final DateTime? createdAt;

  ContactModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.photoPath,
    this.createdAt,
  }) : super(
         id: id,
         firstName: firstName,
         lastName: lastName,
         phoneNumber: phoneNumber,
         photoPath: photoPath,
         createdAt: createdAt,
       );

  factory ContactModel.fromEntity(ContactEntity entity) {
    return ContactModel(
      id: entity.id,
      firstName: entity.firstName,
      lastName: entity.lastName,
      phoneNumber: entity.phoneNumber,
      photoPath: entity.photoPath,
      createdAt: entity.createdAt,
    );
  }

  ContactEntity toEntity() {
    return ContactEntity(
      id: id,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      photoPath: photoPath,
      createdAt: createdAt,
    );
  }

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      photoPath: json['profileImageUrl'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final json = {'firstName': firstName, 'lastName': lastName, 'phoneNumber': phoneNumber};

    if (photoPath != null && photoPath!.isNotEmpty) {
      json['profileImageUrl'] = photoPath!;
    }

    return json;
  }
}
