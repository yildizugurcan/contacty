import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl => dotenv.env['BASE_URL'] ?? '';
  static String get apiKey => dotenv.env['API_KEY'] ?? '';
  static const String user = 'api/User';
  static const String userGetAll = 'api/User/GetAll';
  static const String userUploadImage = 'api/User/UploadImage';
  static const String apiKeyHeader = 'ApiKey';
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
