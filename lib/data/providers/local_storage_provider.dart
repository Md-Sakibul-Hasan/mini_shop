import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageProvider extends GetxService {
  late final SharedPreferences _preferences;

  Future<LocalStorageProvider> init() async {
    _preferences = await SharedPreferences.getInstance();
    return this;
  }

  String? getString(String key) => _preferences.getString(key);

  Future<bool> setString(String key, String value) =>
      _preferences.setString(key, value);

  bool containsKey(String key) => _preferences.containsKey(key);

  Future<bool> remove(String key) => _preferences.remove(key);

  Future<bool> clear() => _preferences.clear();
}
