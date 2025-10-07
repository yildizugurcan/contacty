import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../data/datasource/contact_local_data_source.dart';
import '../../data/datasource/contact_remote_data_source.dart';
import '../../data/repository/contact_repository_impl.dart';
import '../../domain/repository/contact_repository.dart';
import '../../domain/usecase/add_contact_usecase.dart';
import '../../domain/usecase/delete_contact_usecase.dart';
import '../../domain/usecase/get_all_contacts_usecase.dart';
import '../../domain/usecase/search_contacts_usecase.dart';
import '../../domain/usecase/sync_contacts_usecase.dart';
import '../../domain/usecase/update_contact_usecase.dart';
import '../../domain/usecase/upload_image_usecase.dart';
import '../../../core/hive/hive_providers.dart';
import '../../domain/entity/contact_entity.dart';
import '../notifier/contact_notifier.dart';
import '../state/contact_state.dart';
import '../state/contact_detail_state.dart';
import '../state/contact_form_state.dart';

// API Client Provider
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

// Local Data Source Provider
final contactLocalDataSourceProvider = Provider<ContactLocalDataSource>((ref) {
  return ContactLocalDataSourceImpl();
});

// Remote Data Source Provider
final contactRemoteDataSourceProvider = Provider<ContactRemoteDataSource>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ContactRemoteDataSourceImpl(apiClient);
});

// Repository Provider
final contactRepositoryProvider = Provider<ContactRepository>((ref) {
  final localDataSource = ref.watch(contactLocalDataSourceProvider);
  final remoteDataSource = ref.watch(contactRemoteDataSourceProvider);
  return ContactRepositoryImpl(localDataSource, remoteDataSource);
});

// Use Case Providers
final uploadImageUseCaseProvider = Provider<UploadImageUseCase>((ref) {
  final remoteDataSource = ref.watch(contactRemoteDataSourceProvider);
  return UploadImageUseCase(remoteDataSource);
});

final getAllContactsUseCaseProvider = Provider<GetAllContactsUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return GetAllContactsUseCase(repository);
});

final addContactUseCaseProvider = Provider<AddContactUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  final uploadImageUseCase = ref.watch(uploadImageUseCaseProvider);
  return AddContactUseCase(repository, uploadImageUseCase);
});

final updateContactUseCaseProvider = Provider<UpdateContactUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  final uploadImageUseCase = ref.watch(uploadImageUseCaseProvider);
  return UpdateContactUseCase(repository, uploadImageUseCase);
});

final deleteContactUseCaseProvider = Provider<DeleteContactUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return DeleteContactUseCase(repository);
});

final searchContactsUseCaseProvider = Provider<SearchContactsUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return SearchContactsUseCase(repository);
});

final syncContactsUseCaseProvider = Provider<SyncContactsUseCase>((ref) {
  final repository = ref.watch(contactRepositoryProvider);
  return SyncContactsUseCase(repository);
});

final contactNotifierProvider = StateNotifierProvider<ContactNotifier, ContactState>((ref) {
  return ContactNotifier(
    ref.watch(getAllContactsUseCaseProvider),
    ref.watch(addContactUseCaseProvider),
    ref.watch(updateContactUseCaseProvider),
    ref.watch(deleteContactUseCaseProvider),
    ref.watch(searchContactsUseCaseProvider),
    ref.watch(syncContactsUseCaseProvider),
  );
});

/// Contact Detail Notifier Provider
final contactDetailProvider = StateNotifierProvider.family
    .autoDispose<ContactDetailNotifier, ContactDetailState, (ContactEntity, bool)>((ref, params) {
      final (contact, openInEditMode) = params;
      return ContactDetailNotifier(contact, openInEditMode: openInEditMode);
    });

/// Contact Form Notifier Provider
final contactFormProvider = StateNotifierProvider.autoDispose<ContactFormNotifier, ContactFormState>((ref) {
  return ContactFormNotifier();
});

/// Search History Notifier Provider
final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>((ref) {
  final manager = ref.watch(searchHistoryManagerProvider);
  final notifier = SearchHistoryNotifier(manager);
  notifier.loadHistory();
  return notifier;
});

/// Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Search Focus Provider
final searchFocusProvider = StateProvider<bool>((ref) => false);
