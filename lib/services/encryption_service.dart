import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class EncryptionService {
  // Encrypt JSON string and return both ciphertext + IV
  static Map<String, Uint8List> encryptData(
    String jsonData,
    Uint8List vaultKey,
  ) {
    final key = encrypt.Key(vaultKey);

    // Generate a random IV (16 bytes for AES)
    final iv = encrypt.IV.fromSecureRandom(16);

    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypter.encrypt(jsonData, iv: iv);

    return {"ciphertext": encrypted.bytes, "iv": iv.bytes};
  }

  // Decrypt Base64 ciphertext using the stored IV
  static String decryptData(
    String base64Cipher,
    String base64Iv,
    Uint8List vaultKey,
  ) {
    // vaultKey is assumed to be your derived key (from KEK/DEK flow)
    final key = encrypt.Key(vaultKey);

    // Decode both ciphertext and IV from base64
    final encryptedBytes = base64Decode(base64Cipher);
    final ivBytes = base64Decode(base64Iv);

    final iv = encrypt.IV(ivBytes);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    final encrypted = encrypt.Encrypted(encryptedBytes);

    // Decrypt with correct IV
    return encrypter.decrypt(encrypted, iv: iv);
  }

  // HMAC label
  static Uint8List computeLabelHMAC(String label, Uint8List vaultKey) {
    final hmacSha256 = Hmac(sha256, vaultKey);
    final digest = hmacSha256.convert(utf8.encode(label));
    final bash64Hmac = base64Encode(digest.bytes);

    return base64Decode(bash64Hmac);
  }
}
