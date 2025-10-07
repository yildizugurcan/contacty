import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../../core/widgets/common_text_field.dart';
import '../../../core/widgets/contact_avatar.dart';
import '../../../core/widgets/image_picker_bottom_sheet.dart';
import '../../domain/entity/contact_entity.dart';
import '../provider/contact_provider.dart';
import '../state/contact_form_state.dart';
import '../widget/success_dialog.dart';

class NewContactPage extends ConsumerStatefulWidget {
  const NewContactPage({super.key});

  @override
  ConsumerState<NewContactPage> createState() => _NewContactPageState();
}

class _NewContactPageState extends ConsumerState<NewContactPage> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _firstNameFocus = FocusNode();
  final _lastNameFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _phoneFocus.addListener(() {
      if (_phoneFocus.hasFocus && _phoneController.text.isEmpty) {
        _phoneController.text = '+';
        _phoneController.selection = TextSelection.fromPosition(TextPosition(offset: _phoneController.text.length));
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _showPhotoOptions() {
    final formState = ref.read(contactFormProvider);
    ImagePickerBottomSheet.show(
      context: context,
      hasExistingPhoto: formState.photoPath != null,
      onImageSelected: (path) {
        ref.read(contactFormProvider.notifier).updatePhotoPath(path);
      },
    );
  }

  Future<void> _saveContact() async {
    if (_formKey.currentState!.validate()) {
      final formState = ref.read(contactFormProvider);

      final contact = ContactEntity(
        id: const Uuid().v4(),
        firstName: formState.firstName.trim(),
        lastName: formState.lastName.trim(),
        phoneNumber: formState.phoneNumber.trim(),
        photoPath: formState.photoPath,
      );

      await ref.read(contactNotifierProvider.notifier).addContact(contact);

      if (mounted) {
        ref.read(contactFormProvider.notifier).reset();

        Navigator.pop(context);

        await Navigator.push(context, MaterialPageRoute(builder: (context) => const SuccessDialog()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(contactFormProvider);

    return Padding(
      padding: EdgeInsets.only(top: 50.h),
      child: ClipRRect(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16.r), topRight: Radius.circular(16.r)),
        child: Scaffold(
          appBar: AppBar(
            elevation: 0,
            automaticallyImplyLeading: false,
            leading: TextButton(
              onPressed: () {
                ref.read(contactFormProvider.notifier).reset();
                Navigator.pop(context);
              },
              child: Text('Cancel', style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF0075FF))),
            ),
            leadingWidth: 80.w,
            title: Text(
              'New Contact',
              style: AppTextStyles.heading3.copyWith(fontWeight: CustomFontWeight.extraBold.weight),
            ),
            centerTitle: true,
            actions: [
              TextButton(
                onPressed: formState.isValid ? _saveContact : null,
                child: Text(
                  'Done',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: formState.isValid ? const Color(0xFF0075FF) : Colors.grey,
                  ),
                ),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(children: [_buildPhotoSection(formState), _buildFormFields()]),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection(ContactFormState formState) {
    return Container(
      padding: EdgeInsets.only(top: 32.h, bottom: 20.h),
      child: Center(
        child: Column(
          children: [
            GestureDetector(
              onTap: _showPhotoOptions,
              child: Container(
                width: 120.r,
                height: 120.r,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFBABABA)),
                child: ClipOval(
                  child: formState.photoPath != null
                      ? ContactAvatar(photoPath: formState.photoPath, initials: '', radius: 60)
                      : Center(
                          child: SvgPicture.asset('assets/icon/person.svg', width: 80.r, height: 80.r),
                        ),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextButton(
              onPressed: _showPhotoOptions,
              child: Text(
                formState.photoPath != null ? 'Change Photo' : 'Add Photo',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: const Color(0xFF0075FF),
                  fontWeight: CustomFontWeight.bold.weight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormFields() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(height: 24.h),
          CommonTextField(
            controller: _firstNameController,
            hintText: 'First Name',
            focusNode: _firstNameFocus,
            textCapitalization: TextCapitalization.words,
            onChanged: (value) {
              ref.read(contactFormProvider.notifier).updateFirstName(value);
            },
          ),
          SizedBox(height: 16.h),
          CommonTextField(
            controller: _lastNameController,
            hintText: 'Last Name',
            focusNode: _lastNameFocus,
            textCapitalization: TextCapitalization.words,
            onChanged: (value) {
              ref.read(contactFormProvider.notifier).updateLastName(value);
            },
          ),
          SizedBox(height: 16.h),
          CommonTextField(
            controller: _phoneController,
            hintText: 'Phone Number',
            keyboardType: TextInputType.phone,
            focusNode: _phoneFocus,
            onChanged: (value) {
              ref.read(contactFormProvider.notifier).updatePhoneNumber(value);
            },
          ),
        ],
      ),
    );
  }
}
