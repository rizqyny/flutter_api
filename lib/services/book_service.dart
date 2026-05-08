import 'dart:convert';
import 'package:http/http.dart' as http;
import '../services/auth_service.dart';
import '../models/book.dart';

class BookService {
  static const String _baseUrl = 'https://library-api-lime.vercel.app/api';

  static Future<Map<String, dynamic>> _request(
    String method,
    String endpoint, {
    Map<String, dynamic>? queryParams,
    dynamic body,
  }) async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception('Not authenticated');

    Uri uri = Uri.parse('$_baseUrl$endpoint');
    if (queryParams != null) {
      uri = uri.replace(
        queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())),
      );
    }

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };

    final encodedBody = body != null ? jsonEncode(body) : null;
    http.Response response;

    switch (method.toUpperCase()) {
      case 'GET':
        response = await http.get(uri, headers: headers);
        break;
      case 'POST':
        response = await http.post(uri, headers: headers, body: encodedBody);
        break;
      case 'PUT':
        response = await http.put(uri, headers: headers, body: encodedBody);
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: headers);
        break;
      default:
        throw Exception('Unsupported HTTP method: $method');
    }

    // Debug: cetak response body ke console
    print(
      'Response (${response.statusCode}) for $method $endpoint: ${response.body}',
    );

    final Map<String, dynamic> responseData = jsonDecode(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseData;
    } else {
      throw Exception(
        responseData['message'] ?? 'Request failed (${response.statusCode})',
      );
    }
  }

  // GET /api/books
  static Future<Map<String, dynamic>> getBooks({
    int page = 1,
    int limit = 10,
    String? category,
    String? author,
    bool? available,
    String? search,
    String? sort,
  }) async {
    final query = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (category != null) 'category': category,
      if (author != null && author.isNotEmpty) 'author': author,
      if (available != null) 'available': available,
      if (search != null && search.isNotEmpty) 'search': search,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
    };

    final responseData = await _request('GET', '/books', queryParams: query);

    // 🛡️ Defense: pastikan responseData memiliki key 'data'
    final innerData = responseData['data'] as Map<String, dynamic>? ?? {};

    // 🛡️ Defense: pastikan di dalam innerData ada 'books'
    final booksList = innerData['books'] as List? ?? [];
    final pagination = innerData['pagination'] as Map<String, dynamic>? ?? {};

    return {
      'books': booksList.map((json) => Book.fromJson(json)).toList(),
      'pagination': {
        'totalPages': pagination['totalPages'] ?? 1,
        'currentPage': pagination['currentPage'] ?? page,
        'totalItems': pagination['totalItems'] ?? 0,
      },
    };
  }

  static Future<Book> createBook(Map<String, dynamic> bookData) async {
    final data = await _request('POST', '/books', body: bookData);
    return Book.fromJson(data['data']['book']);
  }

  static Future<Book> getBookById(String id) async {
    final data = await _request('GET', '/books/$id');
    return Book.fromJson(data['data']['book']);
  }

  static Future<Book> updateBook(
    String id,
    Map<String, dynamic> bookData,
  ) async {
    final data = await _request('PUT', '/books/$id', body: bookData);
    return Book.fromJson(data['data']['book']);
  }

  static Future<void> deleteBook(String id) async {
    await _request('DELETE', '/books/$id');
  }

  static Future<Map<String, dynamic>> getCategoriesStats() async {
    final data = await _request('GET', '/books/categories');
    return data['data'];
  }
}
