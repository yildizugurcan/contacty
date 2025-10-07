import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/hive/hive_providers.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../../core/widgets/common_snackbar.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/contact_avatar.dart';
import '../../../core/widgets/image_picker_bottom_sheet.dart';
import '../../domain/entity/contact_entity.dart';
import '../provider/contact_provider.dart';
import '../state/contact_detail_state.dart';
import '../widget/contact_detail_form.dart';
import 'dart:io';

class ContactDetailPage extends ConsumerStatefulWidget {
  final ContactEntity contact;
  final bool openInEditMode;

  const ContactDetailPage({super.key, required this.contact, this.openInEditMode = false});

  @override
  ConsumerState<ContactDetailPage> createState() => _ContactDetailPageState();
}

class _ContactDetailPageState extends ConsumerState<ContactDetailPage> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  final FocusNode _firstNameFocus = FocusNode();
  final FocusNode _lastNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.contact.firstName);
    _lastNameController = TextEditingController(text: widget.contact.lastName);
    _phoneController = TextEditingController(text: widget.contact.phoneNumber);

    _phoneFocus.addListener(() {
      if (_phoneFocus.hasFocus && _phoneController.text.isEmpty) {
        _phoneController.text = '+';
        _phoneController.selection = TextSelection.fromPosition(TextPosition(offset: _phoneController.text.length));
      }
    });

    _checkIfContactIsSaved();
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(contactDetailProvider((widget.contact, widget.openInEditMode)));

    return GestureDetector(
      onTap: state.isEditMode ? null : () => Navigator.pop(context),
      behavior: HitTestBehavior.opaque,
      child: GestureDetector(
        onTap: () {},
        child: Padding(
          padding: EdgeInsets.only(top: 50.h),
          child: ClipRRect(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(16.r), topRight: Radius.circular(16.r)),
            child: Scaffold(
              backgroundColor: Colors.white,
              appBar: _buildAppBar(state),
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 60.h),
                    _buildProfilePhoto(state),
                    SizedBox(height: 32.h),
                    ContactDetailForm(
                      firstNameController: _firstNameController,
                      lastNameController: _lastNameController,
                      phoneController: _phoneController,
                      firstNameFocus: _firstNameFocus,
                      lastNameFocus: _lastNameFocus,
                      phoneFocus: _phoneFocus,
                      isEditMode: state.isEditMode,
                    ),
                    SizedBox(height: 32.h),
                    if (!state.isEditMode) _buildSaveButton(state),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(ContactDetailState state) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: state.isEditMode
          ? TextButton(
              onPressed: () {
                ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).cancelEdit();
                _firstNameController.text = state.contact.firstName;
                _lastNameController.text = state.contact.lastName;
                _phoneController.text = state.contact.phoneNumber;
              },
              child: Text('Cancel', style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF0075FF))),
            )
          : null,
      leadingWidth: state.isEditMode ? 100.w : null,
      title: state.isEditMode
          ? Text('Edit Contact', style: AppTextStyles.heading3.copyWith(fontWeight: CustomFontWeight.bold.weight))
          : null,
      centerTitle: true,
      actions: [
        if (state.isEditMode)
          TextButton(
            onPressed: _saveChanges,
            child: Text('Done', style: AppTextStyles.bodyLarge.copyWith(color: const Color(0xFF0075FF))),
          )
        else
          _buildMenu(state),
      ],
    );
  }

  Widget _buildMenu(ContactDetailState state) {
    return Padding(
      padding: EdgeInsets.only(right: 4.w, top: 8.h),
      child: PopupMenuButton<String>(
        icon: Icon(Icons.more_vert, color: Colors.black, size: 24.sp),
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
        offset: Offset(0, 50.h),
        itemBuilder: (context) => [
          _buildMenuItem('edit', 'Edit', 'assets/icon/edit.svg', false),
          PopupMenuDivider(height: 1.h),
          _buildMenuItem('delete', 'Delete', 'assets/icon/delete.svg', true),
        ],
        onSelected: (value) {
          if (value == 'edit') {
            ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).setEditMode(true);
          } else if (value == 'delete') {
            _showDeleteDialog();
          }
        },
      ),
    );
  }

  PopupMenuItem<String> _buildMenuItem(String value, String label, String iconPath, bool isDestructive) {
    return PopupMenuItem<String>(
      value: value,
      height: 40.h,
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: 165.w,
        height: 40.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTextStyles.bodyLarge.copyWith(
                  fontSize: 17.sp,
                  fontWeight: CustomFontWeight.regular.weight,
                  color: isDestructive ? Colors.red : Colors.black,
                ),
              ),
              SvgPicture.asset(iconPath, width: 24.w, height: 24.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfilePhoto(ContactDetailState state) {
    return Column(
      children: [
        Container(
          width: 160.r,
          height: 160.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFEDFAFF),
            boxShadow: [
              BoxShadow(color: state.dominantColor.withValues(alpha: 0.25), blurRadius: 35.r, spreadRadius: 8.r),
              BoxShadow(color: state.dominantColor.withValues(alpha: 0.3), blurRadius: 18.r, spreadRadius: 3.r),
            ],
          ),
          child: ClipOval(
            child: ContactAvatar(
              photoPath: state.currentPhotoPath,
              initials: _firstNameController.text.isNotEmpty ? _firstNameController.text[0].toUpperCase() : '',
              radius: 80,
            ),
          ),
        ),
        SizedBox(height: 16.h),
        if (state.isEditMode)
          TextButton(
            onPressed: _showPhotoOptions,
            child: Text(
              state.currentPhotoPath != null ? 'Change Photo' : 'Add Photo',
              style: AppTextStyles.bodyLarge.copyWith(
                color: const Color(0xFF0075FF),
                fontWeight: CustomFontWeight.bold.weight,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSaveButton(ContactDetailState state) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 56.h,
            child: OutlinedButton(
              onPressed: state.isSaved ? null : _saveToPhone,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: state.isSaved ? const Color(0xFFD1D1D1) : Colors.black, width: 1.5.w),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50.r)),
                backgroundColor: Colors.white,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_outline,
                    color: state.isSaved ? const Color(0xFFD1D1D1) : Colors.black,
                    size: 24.sp,
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    'Save to My Phone Contact',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: state.isSaved ? const Color(0xFFD1D1D1) : Colors.black,
                      fontWeight: CustomFontWeight.semiBold.weight,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (state.isSaved) ...[
            SizedBox(height: 16.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: const Color(0xFF6D6D6D), size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  'This contact is already saved to your phone.',
                  style: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFF6D6D6D)),
                ),
              ],
            ),
          ],
          SizedBox(height: 32.h),
        ],
      ),
    );
  }

  Future<void> _checkIfContactIsSaved() async {
    final savedManager = ref.read(savedContactsManagerProvider);
    final isSaved = await savedManager.isContactSaved(widget.contact.id);
    ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).setSavedStatus(isSaved);
  }

  void _showPhotoOptions() {
    final state = ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)));
    ImagePickerBottomSheet.show(
      context: context,
      hasExistingPhoto: state.currentPhotoPath != null,
      onImageSelected: (path) {
        ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).updateTempPhotoPath(path);
      },
    );
  }

  void _showDeleteDialog() {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete Contact',
      message: 'Are you sure you want to delete this contact?',
      onConfirm: () async {
        await ref.read(contactNotifierProvider.notifier).deleteContact(widget.contact.id);

        final savedManager = ref.read(savedContactsManagerProvider);
        await savedManager.removeContactFromSaved(widget.contact.id);

        if (mounted) {
          Navigator.pop(context);
          CommonSnackbar.showSuccess(context, 'User is deleted!');
        }
      },
      isDestructive: true,
    );
  }

  Future<void> _saveChanges() async {
    if (_firstNameController.text.isEmpty || _lastNameController.text.isEmpty) {
      CommonSnackbar.showError(context, 'Please fill all fields');
      return;
    }

    final state = ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)));

    final updatedContact = ContactEntity(
      id: widget.contact.id,
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      phoneNumber: _phoneController.text,
      photoPath: state.currentPhotoPath,
    );

    await ref.read(contactNotifierProvider.notifier).updateContact(updatedContact);

    if (mounted) {
      ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).updateContact(updatedContact);
      CommonSnackbar.showSuccess(context, 'User is updated!');
    }
  }

  Future<void> _saveToPhone() async {
    final state = ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)));

    if (state.contact.phoneNumber.isEmpty) {
      CommonSnackbar.showError(context, 'Please enter phone number');
      return;
    }

    if (state.isSaved) return;

    try {
      if (await FlutterContacts.requestPermission()) {
        final newContact = Contact()
          ..name.first = state.contact.firstName
          ..name.last = state.contact.lastName
          ..phones = [Phone(state.contact.phoneNumber)];

        if (state.contact.photoPath != null &&
            state.contact.photoPath!.isNotEmpty &&
            !state.contact.photoPath!.startsWith('http')) {
          final photoFile = File(state.contact.photoPath!);
          if (await photoFile.exists()) {
            newContact.photo = await photoFile.readAsBytes();
          }
        }
        await newContact.insert();
        final savedManager = ref.read(savedContactsManagerProvider);
        await savedManager.markContactAsSaved(state.contact.id);

        ref.read(contactDetailProvider((widget.contact, widget.openInEditMode)).notifier).setSavedStatus(true);

        if (mounted) {
          CommonSnackbar.showSuccess(context, 'User is added to your phone!');
        }
      } else {
        if (mounted) {
          CommonSnackbar.showError(context, 'Permission denied to access contacts');
        }
      }
    } catch (e) {
      if (mounted) {
        CommonSnackbar.showError(context, 'Error saving contact: $e');
      }
    }
  }
}
