import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:frontend/models/category.dart';
import 'package:frontend/models/product.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class API {
  static final String baseUrl = resolveBaseUrl();

  static String resolveBaseUrl() {
    if (Platform.isAndroid) return 'http://10.0.2.2:4000';
    return 'http://localhost:4000';
  }

  Future<String?> _token() async {
    const storage = FlutterSecureStorage();
    return storage.read(key: 'token');
  }

  Future<bool> login(String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/auth/login');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final storage = FlutterSecureStorage();
        final jsonResponse = jsonDecode(response.body);
        await storage.write(key: 'token', value: jsonResponse['token']);
      }
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Failed to login: $e');
    }
  }

  Future<bool> signup(String username, String email, String password) async {
    try {
      final url = Uri.parse('$baseUrl/auth/signup');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
        }),
      );
      if (response.statusCode == 201) {
        final storage = FlutterSecureStorage();
        final jsonResponse = jsonDecode(response.body);
        await storage.write(key: 'token', value: jsonResponse['token']);
      }
      return response.statusCode == 201;
    } catch (e) {
      throw Exception('Failed to signup: $e');
    }
  }

  Future<bool> forgetPassword(String email) async {
    try {
      final url = Uri.parse('$baseUrl/auth/forget-password');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email}),
      );
      if (response.statusCode != 200) {
        throw Exception(
          'Failed to send password reset email: ${response.body}',
        );
      }
      return true;
    } catch (e) {
      throw Exception('Failed to send password reset email: $e');
    }
  }

  Future<bool> resetPassword(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      final url = Uri.parse('$baseUrl/auth/reset-password');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'otp': otp,
          'newPassword': newPassword,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to reset password: ${response.body}');
      }
      final storage = FlutterSecureStorage();
      final jsonResponse = jsonDecode(response.body);
      await storage.write(key: 'token', value: jsonResponse['token']);
      return response.statusCode == 200;
    } catch (e) {
      throw Exception('Failed to reset password: $e');
    }
  }

  Future<List<Category>> getCategories({String? search}) async {
    final uri = Uri.parse('$baseUrl/categories');

    final res = await http.get(
      uri,
      headers: {'Content-Type': 'application/json'},
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to load categories: ${res.body}');
    }
    return (jsonDecode(res.body) as List)
        .map((json) => Category.fromJson(json))
        .toList();
  }

  Future<Category> createCategory(String name, String description) async {
    final token = await _token();
    final res = await http.post(
      Uri.parse('$baseUrl/categories'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'description': description}),
    );
    if (res.statusCode != 201) {
      throw Exception('Failed to create category: ${res.body}');
    }
    return Category.fromJson(jsonDecode(res.body));
  }

  Future<Category> updateCategory(
    String id,
    String name,
    String description,
  ) async {
    final token = await _token();
    final res = await http.put(
      Uri.parse('$baseUrl/categories/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'description': description}),
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to update category: ${res.body}');
    }
    return Category.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteCategory(String id) async {
    final token = await _token();
    final res = await http.delete(
      Uri.parse('$baseUrl/categories/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to delete category: ${res.body}');
    }
  }

  Future<List<Product>> getProducts({
    String? search,
    String? name,
    double? price,
    int? categoryId,
    int? page,
    int? limit,
  }) async {
    try {
      final params = <String, String>{};
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (name != null && name.isNotEmpty) params['name'] = name;
      if (price != null) params['price'] = price.toString();
      if (page != null) params['page'] = page.toString();
      if (limit != null) params['limit'] = limit.toString();
      if (categoryId != null) params['category_id'] = categoryId.toString();

      final uri = Uri.parse(
        '$baseUrl/products',
      ).replace(queryParameters: params.isNotEmpty ? params : null);

      final res = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode != 200) {
        throw Exception('Failed to load products: ${res.body}');
      }

      return (jsonDecode(res.body) as List)
          .map((json) => Product.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Product> createProduct({
    required String name,
    required String price,
    required String description,
    required String categoryId,
    required File imageFile,
  }) async {
    final token = await _token();
    final uri = Uri.parse('$baseUrl/products');

    final request = http.MultipartRequest('POST', uri)
      ..fields['name'] = name
      ..fields['price'] = price
      ..fields['description'] = description
      ..fields['category_id'] = categoryId
      ..files.add(await http.MultipartFile.fromPath('image', imageFile.path));

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    print(token);
    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode != 201) {
      throw Exception('Failed to create product: ${res.body}');
    }
    return Product.fromJson(jsonDecode(res.body));
  }

  Future<Product> updateProduct({
    required String id,
    required String name,
    required String price,
    required String description,
    required String categoryId,
    File? imageFile,
  }) async {
    final token = await _token();
    final uri = Uri.parse('$baseUrl/products/$id');

    final request = http.MultipartRequest('PUT', uri)
      ..fields['name'] = name
      ..fields['price'] = price
      ..fields['description'] = description
      ..fields['category_id'] = categoryId;

    if (imageFile != null) {
      request.files.add(
        await http.MultipartFile.fromPath('image', imageFile.path),
      );
    }

    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);

    if (res.statusCode != 200) {
      throw Exception('Failed to update product: ${res.body}');
    }
    return Product.fromJson(jsonDecode(res.body));
  }

  Future<void> deleteProduct(String id) async {
    final token = await _token();
    final res = await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode != 200) {
      throw Exception('Failed to delete product: ${res.body}');
    }
  }
}
