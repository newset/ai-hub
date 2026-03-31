import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// HTTP 客户端封装，支持动态设置 baseUrl
class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  factory HttpClient() => _instance;
  HttpClient._internal();

  static const String _baseUrlKey = 'http_base_url';
  
  String? _baseUrl;
  Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  /// 获取当前 baseUrl
  String? get baseUrl => _baseUrl;

  /// 初始化，从本地存储加载 baseUrl
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_baseUrlKey);
  }

  /// 设置 baseUrl 并保存到本地存储
  Future<void> setBaseUrl(String url) async {
    // 移除末尾斜杠
    _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, _baseUrl!);
  }

  /// 清除 baseUrl
  Future<void> clearBaseUrl() async {
    _baseUrl = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_baseUrlKey);
  }

  /// 设置默认请求头
  void setDefaultHeaders(Map<String, String> headers) {
    _defaultHeaders = {..._defaultHeaders, ...headers};
  }

  /// 添加单个默认请求头
  void addDefaultHeader(String key, String value) {
    _defaultHeaders[key] = value;
  }

  /// 构建完整 URL
  String _buildUrl(String path) {
    if (_baseUrl == null) {
      throw Exception('Base URL 未设置，请先调用 setBaseUrl()');
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$_baseUrl$normalizedPath';
  }

  /// GET 请求
  Future<HttpResponse> get(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    final uri = Uri.parse(_buildUrl(path)).replace(
      queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
    
    final response = await http.get(
      uri,
      headers: {..._defaultHeaders, ...?headers},
    );
    
    return HttpResponse.fromHttp(response);
  }

  /// POST 请求
  Future<HttpResponse> post(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse(_buildUrl(path));
    
    final response = await http.post(
      uri,
      headers: {..._defaultHeaders, ...?headers},
      body: body is String ? body : jsonEncode(body),
    );
    
    return HttpResponse.fromHttp(response);
  }

  /// PUT 请求
  Future<HttpResponse> put(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse(_buildUrl(path));
    
    final response = await http.put(
      uri,
      headers: {..._defaultHeaders, ...?headers},
      body: body is String ? body : jsonEncode(body),
    );
    
    return HttpResponse.fromHttp(response);
  }

  /// DELETE 请求
  Future<HttpResponse> delete(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse(_buildUrl(path));
    
    final response = await http.delete(
      uri,
      headers: {..._defaultHeaders, ...?headers},
      body: body is String ? body : jsonEncode(body),
    );
    
    return HttpResponse.fromHttp(response);
  }

  /// PATCH 请求
  Future<HttpResponse> patch(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final uri = Uri.parse(_buildUrl(path));
    
    final response = await http.patch(
      uri,
      headers: {..._defaultHeaders, ...?headers},
      body: body is String ? body : jsonEncode(body),
    );
    
    return HttpResponse.fromHttp(response);
  }
}

/// HTTP 响应封装
class HttpResponse {
  final int statusCode;
  final String body;
  final Map<String, String> headers;

  HttpResponse({
    required this.statusCode,
    required this.body,
    required this.headers,
  });

  factory HttpResponse.fromHttp(http.Response response) {
    return HttpResponse(
      statusCode: response.statusCode,
      body: response.body,
      headers: response.headers,
    );
  }

  /// 是否成功 (2xx)
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// 解析 JSON 响应
  dynamic get json {
    if (body.isEmpty) return null;
    return jsonDecode(body);
  }

  /// 解析 JSON 列表响应
  List<dynamic> get jsonList {
    if (body.isEmpty) return [];
    return jsonDecode(body) as List<dynamic>;
  }

  @override
  String toString() {
    return 'HttpResponse(statusCode: $statusCode, body: $body)';
  }
}

/// 全局 HTTP 客户端实例
final httpClient = HttpClient();
