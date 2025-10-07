import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/hive/hive_providers.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../../core/widgets/contact_avatar.dart';
import '../../domain/entity/contact_entity.dart';

class ContactListItem extends ConsumerWidget {
  final ContactEntity contact;
  final String letter;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ContactListItem({
    super.key,
    required this.contact,
    required this.letter,
    required this.isLast,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedContactsManager = ref.watch(savedContactsManagerProvider);
    final hasPhoneNumber = contact.phoneNumber.isNotEmpty;

    return Slidable(
      key: ValueKey(contact.id),
      direction: Axis.horizontal,
      closeOnScroll: true,
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.35,
        children: [
          CustomSlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: const Color(0xFF1EA7FF),
            borderRadius: BorderRadius.zero,
            padding: EdgeInsets.zero,
            autoClose: true,
            child: SvgPicture.asset(
              'assets/icon/edit.svg',
              width: 24.w,
              height: 24.h,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
          CustomSlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: Colors.red,
            borderRadius: BorderRadius.zero,
            padding: EdgeInsets.zero,
            autoClose: true,
            child: SvgPicture.asset(
              'assets/icon/delete.svg',
              width: 24.w,
              height: 24.h,
              colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
            ),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: isLast
              ? BorderRadius.only(bottomLeft: Radius.circular(12.r), bottomRight: Radius.circular(12.r))
              : BorderRadius.zero,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: isLast
                  ? BorderRadius.only(bottomLeft: Radius.circular(12.r), bottomRight: Radius.circular(12.r))
                  : BorderRadius.zero,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                child: Row(
                  children: [
                    FutureBuilder<bool>(
                      future: savedContactsManager.isContactSaved(contact.id),
                      builder: (context, snapshot) {
                        final isSaved = snapshot.data ?? false;
                        return ContactAvatar(
                          photoPath: contact.photoPath,
                          initials: contact.firstName.isNotEmpty ? contact.firstName[0].toUpperCase() : '',
                          badge: isSaved ? SvgPicture.asset('assets/icon/phone.svg', width: 16.w, height: 16.h) : null,
                        );
                      },
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: hasPhoneNumber
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  contact.firstName,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: CustomFontWeight.bold.weight,
                                    color: const Color(0xFF3D3D3D),
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  contact.phoneNumber,
                                  style: AppTextStyles.caption.copyWith(
                                    color: const Color(0xFF6D6D6D),
                                    fontWeight: CustomFontWeight.medium.weight,
                                  ),
                                ),
                              ],
                            )
                          : Text(
                              contact.firstName,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: CustomFontWeight.bold.weight,
                                color: Colors.black,
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
            if (!isLast)
              Container(
                height: 1.h,
                color: const Color(0xFFF6F6F6),
                margin: EdgeInsets.symmetric(horizontal: 12.w),
              ),
          ],
        ),
      ),
    );
  }
}
