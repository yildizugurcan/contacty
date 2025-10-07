import '../../contacts/domain/entity/contact_entity.dart';

class ContactHelper {
  static Map<String, List<ContactEntity>> groupContactsByLetter(List<ContactEntity> contacts) {
    final Map<String, List<ContactEntity>> grouped = {};

    for (var contact in contacts) {
      final firstLetter = contact.firstName.isNotEmpty ? contact.firstName[0].toUpperCase() : '#';

      if (!grouped.containsKey(firstLetter)) {
        grouped[firstLetter] = [];
      }
      grouped[firstLetter]!.add(contact);
    }

    final sortedKeys = grouped.keys.toList()..sort();
    final sortedGrouped = <String, List<ContactEntity>>{};
    for (var key in sortedKeys) {
      sortedGrouped[key] = grouped[key]!;
    }
    return sortedGrouped;
  }

  static String getInitials(ContactEntity contact) {
    if (contact.firstName.isEmpty) return '';
    return contact.firstName[0].toUpperCase();
  }

  static List<ContactEntity> filterContacts(List<ContactEntity> contacts, String query) {
    if (query.isEmpty) return contacts;

    final lowercaseQuery = query.toLowerCase();
    return contacts.where((contact) {
      final fullName = contact.fullName.toLowerCase();
      final phoneNumber = contact.phoneNumber.toLowerCase();
      return fullName.contains(lowercaseQuery) || phoneNumber.contains(lowercaseQuery);
    }).toList();
  }
}
