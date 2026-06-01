import 'package:shared_preferences/shared_preferences.dart';

enum CacheKeyLevel { defaultLevel, userLevel, communityLevel, tenantLevel }

class VCache {
  static Future<SharedPreferences> _prefs = SharedPreferences.getInstance();

  //缓存String类型数据
  static setStringCache(String value, String key,
      {CacheKeyLevel level = CacheKeyLevel.defaultLevel}) async {
    SharedPreferences prefs = await _prefs;
    await prefs.setString(key, value);
  }

  //读取String类型数据
  static Future<String?> getStringCache(String key) async {
    SharedPreferences prefs = await _prefs;
    String? value = prefs.getString(key);
    return value;
  }

  //清除String类型数据
  static Future<bool?> removeStringCache(String key) async {
    SharedPreferences prefs = await _prefs;
    return prefs.remove(key);
  }
}
