import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageManager {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _keySavedMobile = 'remember_me_mobile';
  static const String _keySavedPassword = 'remember_me_password';

  static Future<void> saveCredentials(String mobile, String password) async {
    await _storage.write(key: _keySavedMobile, value: mobile);
    await _storage.write(key: _keySavedPassword, value: password);
  }

  static Future<String?> getSavedMobile() async {
    return await _storage.read(key: _keySavedMobile);
  }

  static Future<String?> getSavedPassword() async {
    return await _storage.read(key: _keySavedPassword);
  }

  static Future<void> clearCredentials() async {
    await _storage.delete(key: _keySavedMobile);
    await _storage.delete(key: _keySavedPassword);
  }
}
