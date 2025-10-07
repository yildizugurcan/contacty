import 'package:contacty/contacts/presentation/view/new_contact_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/font_enum.dart';
import '../../../core/utils/contact_helper.dart';
import '../../../core/widgets/common_snackbar.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../provider/contact_provider.dart';
import '../state/contact_state.dart';
import '../widget/contact_group_widget.dart';
import '../widget/empty_state_widget.dart';
import '../widget/search_history_list.dart';
import 'contact_detail_page.dart';

class ContactsPage extends ConsumerStatefulWidget {
  const ContactsPage({super.key});

  @override
  ConsumerState<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends ConsumerState<ContactsPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(contactNotifierProvider.notifier).loadContacts(syncFromRemote: true));

    _searchFocusNode.addListener(() {
      ref.read(searchFocusProvider.notifier).state = _searchFocusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contactState = ref.watch(contactNotifierProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    final isSearchFocused = ref.watch(searchFocusProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F6F6),
        elevation: 0,
        title: Text('Contacts', style: AppTextStyles.heading2),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: IconButton(
              icon: Container(
                width: 24.w,
                height: 24.h,
                decoration: const BoxDecoration(color: Color(0xFF0075FF), shape: BoxShape.circle),
                child: Icon(Icons.add, color: Colors.white, size: 18.sp),
              ),
              onPressed: () async {
                await showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const NewContactPage(),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(child: _buildBody(contactState, searchQuery, isSearchFocused)),
        ],
      ),
    );
  }

  Future<void> _refreshContacts() async {
    await ref.read(contactNotifierProvider.notifier).refreshContacts();
  }

  void _onSearchChanged(String value) {
    ref.read(searchQueryProvider.notifier).state = value;
    ref.read(contactNotifierProvider.notifier).searchContacts(value);
  }

  void _onSearchSubmitted(String value) {
    ref.read(searchHistoryProvider.notifier).saveSearchQuery(value);
  }

  void _onSearchHistorySelected(String query) {
    _searchController.text = query;
    _searchFocusNode.unfocus();

    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(contactNotifierProvider.notifier).searchContacts(query);
  }

  void _onDeleteContact(contact) {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete Contact',
      message: 'Are you sure you want to delete this contact?',
      onConfirm: () async {
        await ref.read(contactNotifierProvider.notifier).deleteContact(contact.id);

        if (mounted) {
          CommonSnackbar.showSuccess(context, 'User is deleted!');
        }
      },
      isDestructive: true,
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: EdgeInsets.all(16.w),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        style: AppTextStyles.bodyMedium.copyWith(color: Colors.black, fontWeight: CustomFontWeight.bold.weight),
        onChanged: _onSearchChanged,
        onSubmitted: _onSearchSubmitted,
        decoration: InputDecoration(
          hintText: 'Search by name',
          hintStyle: AppTextStyles.bodyMedium.copyWith(color: const Color(0xFFB0B0B0)),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: _searchController.text.isNotEmpty ? Colors.black : const Color(0xFFB0B0B0),
            size: 24.sp,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.r), borderSide: BorderSide.none),
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        ),
      ),
    );
  }

  Widget _buildBody(ContactState state, String searchQuery, bool isSearchFocused) {
    if (isSearchFocused && searchQuery.isEmpty) {
      return SearchHistoryList(onQuerySelected: _onSearchHistorySelected);
    }

    if (state is ContactLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is ContactError) {
      return Center(
        child: Text('Error: ${state.message}', style: AppTextStyles.bodyMedium.copyWith(color: Colors.red)),
      );
    }

    if (state is ContactLoaded) {
      final contacts = state.filteredContacts;

      if (contacts.isEmpty) {
        return EmptyStateWidget(
          isSearchResult: searchQuery.isNotEmpty,
          onCreateContact: () async {
            await showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => const NewContactPage(),
            );
          },
        );
      }

      return _buildContactsList(contacts, searchQuery);
    }

    return const SizedBox.shrink();
  }

  Widget _buildContactsList(contacts, String searchQuery) {
    final groupedContacts = ContactHelper.groupContactsByLetter(contacts);
    final isSearching = searchQuery.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSearching)
          Padding(
            padding: EdgeInsets.only(left: 16.w, right: 16.w, top: 8.h, bottom: 8.h),
            child: Text(
              'TOP NAME MATCHES',
              style: AppTextStyles.bodySmall.copyWith(
                color: const Color(0xFFB0B0B0),
                fontWeight: CustomFontWeight.semiBold.weight,
                letterSpacing: 0.5,
              ),
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _refreshContacts,
            color: const Color(0xFF0075FF),
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: groupedContacts.length,
              itemBuilder: (context, index) {
                final letter = groupedContacts.keys.elementAt(index);
                final groupContacts = groupedContacts[letter]!;

                return ContactGroupWidget(
                  letter: letter,
                  contacts: groupContacts,
                  isSearching: isSearching,
                  onTap: (contact) {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => ContactDetailPage(contact: contact),
                    );
                  },
                  onEdit: (contact) {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => ContactDetailPage(contact: contact, openInEditMode: true),
                    );
                  },
                  onDelete: _onDeleteContact,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
