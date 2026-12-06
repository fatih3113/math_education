import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';
import '../../core/errors/app_exceptions.dart';
import 'storage/storage_service.dart';

class ApiService {
  final StorageService _storageService;
  final String _baseUrl;

  ApiService({
    required StorageService storageService,
    String? baseUrl,
  })  : _storageService = storageService,
        _baseUrl = (baseUrl ?? AppConstants.baseUrl) + AppConstants.apiPrefix;

  Future<Map<String, String>> _getHeaders() async {
    final token = await _storageService.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> get(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .get(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<dynamic> post(String endpoint, Map<String, dynamic> body) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .post(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<dynamic> put(String endpoint, Map<String, dynamic> body) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .put(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<dynamic> delete(String endpoint) async {
    try {
      final headers = await _getHeaders();
      final response = await http
          .delete(
            Uri.parse('$_baseUrl$endpoint'),
            headers: headers,
          )
          .timeout(const Duration(seconds: 30));
      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  dynamic _handleResponse(http.Response response) {
    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {};
      }
    }
    final decoded = jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    } else if (response.statusCode == 401) {
      throw UnauthorizedException(
        _extractMessage(decoded) ?? 'Unauthorized',
      );
    } else if (response.statusCode == 404) {
      throw NotFoundException(
        _extractMessage(decoded) ?? 'Not found',
      );
    } else if (response.statusCode == 409) {
      throw ServerException(
        _extractMessage(decoded) ?? 'Data sudah ada',
      );
    } else {
      throw ServerException(
        _extractMessage(decoded) ?? 'Server error ${response.statusCode}',
      );
    }
  }

  String? _extractMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final msg = decoded['message'];
      if (msg is String) return msg;
      if (msg is List) return msg.join(', ');
    }
    return null;
  }

  AppException _handleError(dynamic error) {
    if (error is AppException) return error;
    final errStr = error.toString();
    if (errStr.contains('TimeoutException')) {
      return NetworkException('Koneksi timeout. Periksa internet kamu.');
    }
    if (errStr.contains('SocketException') ||
        errStr.contains('Connection refused') ||
        errStr.contains('ClientException') ||
        errStr.contains('Failed host lookup') ||
        errStr.contains('XMLHttpRequest')) {
      return NetworkException(
        'Tidak dapat terhubung ke server.\nPastikan backend berjalan di localhost:3000',
      );
    }
    return ServerException('Terjadi kesalahan: ${error.toString()}');
  }
}
