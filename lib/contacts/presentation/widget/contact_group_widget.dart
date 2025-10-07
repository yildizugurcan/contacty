import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../domain/entity/contact_entity.dart';
import 'contact_list_item.dart';

class ContactGroupWidget extends StatelessWidget {
  final String letter;
  final List<ContactEntity> contacts;
  final bool isSearching;
  final Function(ContactEntity) onTap;
  final Function(ContactEntity) onEdit;
  final Function(ContactEntity) onDelete;

  const ContactGroupWidget({
    super.key,
    required this.letter,
    required this.contacts,
    required this.isSearching,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12.r)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isSearching) ...[
              Padding(
                padding: EdgeInsets.only(left: 10.w, top: 7.h, bottom: 7.h),
                child: Text(
                  letter,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: const Color(0xFFB0B0B0),
                    fontWeight: CustomFontWeight.semiBold.weight,
                  ),
                ),
              ),
              Container(
                height: 1.h,
                color: const Color(0xFFF6F6F6),
                margin: EdgeInsets.symmetric(horizontal: 12.w),
              ),
            ],
            ...contacts.asMap().entries.map((entry) {
              final index = entry.key;
              final contact = entry.value;
              final isLast = index == contacts.length - 1;
              return ContactListItem(
                contact: contact,
                letter: letter,
                isLast: isLast,
                onTap: () => onTap(contact),
                onEdit: () => onEdit(contact),
                onDelete: () => onDelete(contact),
              );
            }),
          ],
        ),
      ),
    );
  }
}
