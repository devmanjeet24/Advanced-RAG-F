import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/constants.dart';
import '../models/chat_message.dart';
import '../models/rag_result.dart';
import '../models/user_profile.dart';

class ApiService {
  static String? _token;

  // ── Token management ──────────────────────────────────────────────────────

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  static Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static bool get isLoggedIn => _token != null;

  // ── Headers ───────────────────────────────────────────────────────────────

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ── Auth ──────────────────────────────────────────────────────────────────

  static Future<void> register(String email, String password, String username) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/auth/register'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'username': username,
      }),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) {
      throw Exception(data['detail'] ?? 'Registration failed');
    }
  }

  static Future<void> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await _saveToken(data['token']);
    } else {
      throw Exception(data['detail'] ?? 'Login failed');
    }
  }

  // ── Chat ──────────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> chat(
    String message,
    List<ChatMessage> history,
  ) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/chat/'),
      headers: _headers,
      body: jsonEncode({
        'message': message,
        'history': history.map((m) => m.toJson()).toList(),
        'stream': false,
      }),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Chat failed (${res.statusCode})');
  }

  static Future<String> quickChat(String question) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/chat/quick')
        .replace(queryParameters: {'q': question});
    final res = await http.get(uri);
    if (res.statusCode == 200) return jsonDecode(res.body)['answer'] as String;
    throw Exception('Quick chat failed');
  }

  // ── RAG ───────────────────────────────────────────────────────────────────

  static Future<RagResult> ragQuery({
    required String query,
    required String strategy,
    String? fileId,
    int topK = 5,
  }) async {
    final filters = <String, dynamic>{};
    if (fileId != null) filters['file_id'] = fileId;

    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/rag/query'),
      headers: _headers,
      body: jsonEncode({
        'query': query,
        'strategy': strategy,
        'top_k': topK,
        'filters': filters,
        'user_filter': true,
      }),
    );
    if (res.statusCode == 200) return RagResult.fromJson(jsonDecode(res.body));
    throw Exception('RAG query failed (${res.statusCode})');
  }

  static Future<Map<String, dynamic>> transformQuery(
    String query,
    String strategy,
  ) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/rag/transform')
        .replace(queryParameters: {'q': query, 'strategy': strategy});
    final res = await http.post(uri, headers: _headers);
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Transform failed');
  }

  // ── User ──────────────────────────────────────────────────────────────────

  static Future<UserProfile> getProfile() async {
    final res = await http.get(
      Uri.parse('${AppConfig.baseUrl}/user/me'),
      headers: _headers,
    );
    if (res.statusCode == 200) return UserProfile.fromJson(jsonDecode(res.body));
    throw Exception('Profile fetch failed');
  }

  // ── Evaluation ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> evalScore(
    String answer,
    List<String> context,
  ) async {
    final res = await http.post(
      Uri.parse('${AppConfig.baseUrl}/eval/score'),
      headers: _headers,
      body: jsonEncode({'answer': answer, 'context': context}),
    );
    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Eval failed');
  }
}