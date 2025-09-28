import 'dart:convert';
import 'dart:typed_data';

import 'package:pass_dock/services/encryption_service.dart';

class VaultItem {
  final String id;
  final String userId;
  final String label;
  final String? username;
  final String? email;
  final String? password;
  final String? backupCodes;
  final String? recoveryEmail;
  final String? phoneNumber;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  VaultItem({
    required this.id,
    required this.userId,
    required this.label,
    required this.password,

    required this.createdAt,
    required this.updatedAt,

    this.username,
    this.email,
    this.backupCodes,
    this.recoveryEmail,
    this.phoneNumber,
    this.description,
  });

  static VaultItem getVaultItem(Map<String, dynamic> item, Uint8List vaultKey) {
    final decryptedData = EncryptionService.decryptData(
      item['ciphertext'],
      item['iv'],
      vaultKey,
    );

    Map<String, dynamic> jsonData = jsonDecode(decryptedData);

    return VaultItem(
      id: item['id'],
      userId: item['user_id'],
      label: jsonData['label'] ?? "",
      password: jsonData['password'],

      username: jsonData['username'],
      email: jsonData['email'],
      backupCodes: jsonData['backup_codes'],
      recoveryEmail: jsonData['recovery_email'],
      phoneNumber: jsonData['phone_number'],
      description: jsonData['description'],

      updatedAt: DateTime.parse(item["updated_at"]).toLocal(),
      createdAt: DateTime.parse(item["created_at"]).toLocal(),
    );
  }

  static final List<VaultItem> dummyData = [
    VaultItem(
      id: "1",
      userId: "1",
      label: "GitHub",
      password: "1",

      username: "byte-master",
      email: "example@gmail.com",
      backupCodes: "200300 400500 200300 400500 200300 400500 200300 400500",
      recoveryEmail: "example@recovery.com",
      phoneNumber: "1234567890",
      description: "Dummy date",

      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
    VaultItem(
      id: "1",
      userId: "1",
      label: "Linkedin",
      password: "1",

      username: "vivek",
      email: "example@gmail.com",
      backupCodes: "200300 400500",
      recoveryEmail: "example@recovery.com",
      phoneNumber: "1234567890",
      description: "Dummy date",

      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ),
  ];
}
