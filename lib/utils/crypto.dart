import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:crypto/crypto.dart';

class CryptoUtil {
  // Generate a random 32-byte vault key
  static List<int> generateVaultKey() {
    final rand = Random.secure();
    return List<int>.generate(32, (_) => rand.nextInt(256));
  }

  // Derive AES key from password using SHA256 (simple KDF)
  static encrypt.Key deriveKeyFromPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes).bytes;
    return encrypt.Key(Uint8List.fromList(hash));
  }

  // Encrypt vault key with password-derived key
  static Map<String, String> encryptVaultKey(
    List<int> vaultKey,
    String password,
  ) {
    final key = deriveKeyFromPassword(password);
    final iv = encrypt.IV.fromLength(
      16,
    ); // static IV for KEK is acceptable here
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encryptBytes(vaultKey, iv: iv);

    return {
      "enc_vault_key": base64Encode(encrypted.bytes),
      "iv": base64Encode(iv.bytes),
    };
  }

  // Decrypt vault key with password-derived key
  static Uint8List decryptVaultKey(
    String encryptedVaultKey,
    String password,
    String base64Iv,
  ) {
    final key = deriveKeyFromPassword(password);
    final ivBytes = base64Decode(base64Iv);

    final iv = encrypt.IV(ivBytes);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encryptedBytes = base64Decode(encryptedVaultKey);
    final encrypted = encrypt.Encrypted(encryptedBytes);

    final decrypted = encrypter.decryptBytes(encrypted, iv: iv);
    return Uint8List.fromList(decrypted); // raw vault key bytes
  }

  // Utility function to generate a random password
  static String generateRandomPassword({
    int length = 20,
    bool hasLetters = true,
    bool hasNumbers = true,
    bool hasSymbols = true,
  }) {
    const letters = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ';
    const numbers = '0123456789';
    const symbols = '!@#\$%^&*()-_+=';

    String validChars = '';
    if (hasLetters) validChars += letters;
    if (hasNumbers) validChars += numbers;
    if (hasSymbols) validChars += symbols;

    if (validChars.isEmpty) {
      return '';
    }

    final random = Random.secure();
    return List.generate(
      length,
      (index) => validChars[random.nextInt(validChars.length)],
    ).join();
  }
}
