import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// HTTP 客户端封装，支持动态设置 baseUrl
class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  factory HttpClient() => _instance;
  HttpClient._internal();

  static const String _baseUrlKey = 'http_base_url';
  
  late Dio _dio;
  String? _baseUrl;

  /// 获取当前 baseUrl
  String? get baseUrl => _baseUrl;

  /// 初始化，从本地存储加载 baseUrl
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_baseUrlKey);
    
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl ?? '',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // 添加拦截器用于日志
    _dio.interceptors.add(LogInterceptor(
      request: false,
      requestHeader: false,
      requestBody: false,
      responseHeader: false,
      responseBody: false,
      error: true,
    ));
  }

  /// 设置 baseUrl 并保存到本地存储
  Future<void> setBaseUrl(String url) async {
    // 移除末尾斜杠
    _baseUrl = url.endsWith('/') ? url.substring(0, url.length - 1) : url;
    _dio.options.baseUrl = _baseUrl!;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, _baseUrl!);
  }

  /// 清除 baseUrl
  Future<void> clearBaseUrl() async {
    _baseUrl = null;
    _dio.options.baseUrl = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_baseUrlKey);
  }

  /// 设置默认请求头
  void setDefaultHeaders(Map<String, String> headers) {
    _dio.options.headers.addAll(headers);
  }

  /// 添加单个默认请求头
  void addDefaultHeader(String key, String value) {
    _dio.options.headers[key] = value;
  }

  /// 构建完整 URL
  String _buildUrl(String path) {
    // 如果是完整URL，直接返回
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (_baseUrl == null || _baseUrl!.isEmpty) {
      throw Exception('Base URL 未设置，请先调用 setBaseUrl()');
    }
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return '$_baseUrl$normalizedPath';
  }

  /// GET 请求
  Future<Response> get(
    String path, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        _buildUrl(path),
        queryParameters: queryParameters,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// POST 请求
  Future<Response> post(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final response = await _dio.post(
        _buildUrl(path),
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PUT 请求
  Future<Response> put(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final response = await _dio.put(
        _buildUrl(path),
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// DELETE 请求
  Future<Response> delete(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final response = await _dio.delete(
        _buildUrl(path),
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// PATCH 请求
  Future<Response> patch(
    String path, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    try {
      final response = await _dio.patch(
        _buildUrl(path),
        data: body,
        options: Options(headers: headers),
      );
      return response;
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// 处理 Dio 错误
  Exception _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return Exception('连接超时');
      case DioExceptionType.sendTimeout:
        return Exception('发送超时');
      case DioExceptionType.receiveTimeout:
        return Exception('接收超时');
      case DioExceptionType.badResponse:
        return Exception('HTTP 错误: ${e.response?.statusCode}');
      case DioExceptionType.cancel:
        return Exception('请求已取消');
      case DioExceptionType.connectionError:
        return Exception('连接错误: ${e.message}');
      default:
        return Exception('未知错误: ${e.message}');
    }
  }
}

/// 全局 HTTP 客户端实例
final httpClient = HttpClient();
