import 'package:shared_preferences/shared_preferences.dart';

enum SettingKey {
  userName,
  baseUrl,
}

Map<String, dynamic> defaultSettings = {
  SettingKey.userName.name: 'admin',
  SettingKey.baseUrl.name: 'http://172.16.2.54:3000',
  // SettingKey.baseUrl.name: 'http://127.0.0.1:3000',
};

/// 全局设置管理类，统一管理应用配置项的读取与保存
class SettingsManager {
  static final SettingsManager _instance = SettingsManager._internal();
  factory SettingsManager() => _instance;
  SettingsManager._internal();

  late SharedPreferences _prefs;
  bool _initialized = false;

  /// 初始化 SharedPreferences 实例
  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _initialized = true;
  }

  /// 确保已初始化
  void _checkInitialized() {
    if (!_initialized) {
      throw Exception('SettingsManager 尚未初始化，请先在 main() 中调用 init()');
    }
  }

  /// 获取设置项，支持 String, bool, int, double, List<String>
  T? getSetting<T>(String key) {
    _checkInitialized();
    if (!_prefs.containsKey(key)) return defaultSettings[key] as T?;

    if (T == String) return _prefs.getString(key) as T?;
    if (T == bool) return _prefs.getBool(key) as T?;
    if (T == int) return _prefs.getInt(key) as T?;
    if (T == double) return _prefs.getDouble(key) as T?;
    if (T == List<String>) return _prefs.getStringList(key) as T?;

    return _prefs.get(key) as T?;
  }

  /// 获取设置项，带默认值
  T getSettingWithDefault<T>(String key, T defaultValue) {
    return getSetting<T>(key) ?? defaultSettings[key] as T? ?? defaultValue;
  }

  /// 保存设置项
  Future<bool> setSetting<T>(String key, T value) async {
    _checkInitialized();

    if (value is String) return await _prefs.setString(key, value);
    if (value is bool) return await _prefs.setBool(key, value);
    if (value is int) return await _prefs.setInt(key, value);
    if (value is double) return await _prefs.setDouble(key, value);
    if (value is List<String>) return await _prefs.setStringList(key, value);

    throw ArgumentTypeException('不支持的设置项类型: ${value.runtimeType}');
  }

  /// 删除指定设置项
  Future<bool> removeSetting(String key) async {
    _checkInitialized();
    return await _prefs.remove(key);
  }

  /// 清空所有设置
  Future<bool> clear() async {
    _checkInitialized();
    return await _prefs.clear();
  }
}

class ArgumentTypeException implements Exception {
  final String message;
  ArgumentTypeException(this.message);
  @override
  String toString() => 'ArgumentTypeException: $message';
}

/// 全局单例方便直接使用
final settingsManager = SettingsManager();
