import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../../core/widgets/common_text_field.dart';

class ContactDetailForm extends StatelessWidget {
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController phoneController;
  final FocusNode firstNameFocus;
  final FocusNode lastNameFocus;
  final FocusNode phoneFocus;
  final bool isEditMode;

  const ContactDetailForm({
    super.key,
    required this.firstNameController,
    required this.lastNameController,
    required this.phoneController,
    required this.firstNameFocus,
    required this.lastNameFocus,
    required this.phoneFocus,
    required this.isEditMode,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          if (isEditMode) ...[
            CommonTextField(
              controller: firstNameController,
              hintText: 'First Name',
              focusNode: firstNameFocus,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 16.h),
            CommonTextField(
              controller: lastNameController,
              hintText: 'Last Name',
              focusNode: lastNameFocus,
              textCapitalization: TextCapitalization.words,
            ),
            SizedBox(height: 16.h),
            CommonTextField(
              controller: phoneController,
              hintText: 'Phone Number',
              keyboardType: TextInputType.phone,
              focusNode: phoneFocus,
            ),
          ] else ...[
            _buildReadOnlyField(firstNameController.text, 'First Name'),
            SizedBox(height: 16.h),
            _buildReadOnlyField(lastNameController.text, 'Last Name'),
            SizedBox(height: 16.h),
            _buildReadOnlyField(phoneController.text, 'Phone Number'),
          ],
        ],
      ),
    );
  }

  Widget _buildReadOnlyField(String value, String hint) {
    return Container(
      width: double.infinity,
      height: 56.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: const Color(0xFFD1D1D1), width: 1),
      ),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      alignment: Alignment.centerLeft,
      child: Text(
        value.isNotEmpty ? value : hint,
        style: AppTextStyles.bodyLarge.copyWith(
          fontSize: 14.sp,
          fontWeight: CustomFontWeight.semiBold.weight,
          color: value.isNotEmpty ? Colors.black : Colors.grey,
        ),
      ),
    );
  }
}
