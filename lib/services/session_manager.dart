import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pass_dock/utils/crypto.dart';

class SessionManager {
  static bool isLoggedIn = false;
  static String? accessToken;
  static String? refreshToken;
  static Uint8List? vaultKey;

  static final _storage = FlutterSecureStorage();

  static Future<void> saveTokens(
    String accessToken,
    String encVaultKey,
    String password,
    String base64Iv,
  ) async {
    await _storage.write(key: 'access_token', value: accessToken);
    accessToken = accessToken;

    vaultKey = CryptoUtil.decryptVaultKey(encVaultKey, password, base64Iv);
    await _storage.write(key: 'vault_key', value: base64Encode(vaultKey!));

    isLoggedIn = true;
  }

  Future<bool> checkSession() async {
    // Check Access Token
    accessToken = await _storage.read(key: "access_token");

    // Check login status
    isLoggedIn = accessToken != null;
    final vaultKeyStr = await _storage.read(key: "vault_key");

    if (vaultKeyStr == null) {
      accessToken = null;
      isLoggedIn = false;
    }
    vaultKey = base64Decode(vaultKeyStr ?? "");

    return isLoggedIn;
  }

  static Future<String?> getAccessToken() async {
    return await _storage.read(key: "access_token");
  }

  static Future<Uint8List?> getVaultKey() async {
    final vaultKeyStr = await _storage.read(key: "vault_key");
    return base64Decode(vaultKeyStr ?? "");
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: "refresh_token");
  }

  static Future<void> clear() async {
    await _storage.deleteAll();
    accessToken = null;
    refreshToken = null;
    vaultKey = null;
    isLoggedIn = false;
  }
}
