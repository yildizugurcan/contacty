import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_constants.dart';
import '../model/contact_model.dart';

abstract class ContactRemoteDataSource {
  Future<List<ContactModel>> getAllContacts();
  Future<ContactModel> getContactById(String id);
  Future<ContactModel> createContact(ContactModel contact);
  Future<ContactModel> updateContact(ContactModel contact);
  Future<void> deleteContact(String id);
  Future<String?> uploadImage(String imagePath);
}

class ContactRemoteDataSourceImpl implements ContactRemoteDataSource {
  final ApiClient _apiClient;

  ContactRemoteDataSourceImpl(this._apiClient);

  @override
  Future<List<ContactModel>> getAllContacts() async {
    try {
      final response = await _apiClient.get(ApiConstants.userGetAll);

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final usersData = responseData['data'] as Map<String, dynamic>;
        final List<dynamic> users = usersData['users'] as List<dynamic>;
        return users.map((json) => ContactModel.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to fetch contacts',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ContactModel> getContactById(String id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.user}/$id');

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final data = responseData['data'] as Map<String, dynamic>;
        return ContactModel.fromJson(data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to fetch contact',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ContactModel> createContact(ContactModel contact) async {
    try {
      final response = await _apiClient.post(ApiConstants.user, data: contact.toJson());

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        final data = responseData['data'] as Map<String, dynamic>;
        return ContactModel.fromJson(data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to create contact',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<ContactModel> updateContact(ContactModel contact) async {
    try {
      final response = await _apiClient.put('${ApiConstants.user}/${contact.id}', data: contact.toJson());

      if (response.statusCode == 200) {
        final responseData = response.data as Map<String, dynamic>;
        final data = responseData['data'] as Map<String, dynamic>;
        return ContactModel.fromJson(data);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to update contact',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    try {
      final response = await _apiClient.delete('${ApiConstants.user}/$id');

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: 'Failed to delete contact',
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String?> uploadImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return null;
      }

      final fileName = imagePath.split('/').last;
      final formData = FormData.fromMap({'image': await MultipartFile.fromFile(imagePath, filename: fileName)});
      final response = await _apiClient.post(ApiConstants.userUploadImage, data: formData);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = response.data as Map<String, dynamic>;
        if (responseData['success'] == true && responseData['data'] != null) {
          final data = responseData['data'] as Map<String, dynamic>;
          if (data.containsKey('imageUrl')) {
            final imageUrl = data['imageUrl'] as String;
            return imageUrl;
          }
        }
        return null;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}
