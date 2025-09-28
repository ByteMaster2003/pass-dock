import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pass_dock/data/vault_item.dart';
import 'package:pass_dock/services/api_service.dart';
import 'package:pass_dock/services/session_manager.dart';
import 'package:pass_dock/utils/snack_bar.dart';

// Data notifier
class DataNotifier with ChangeNotifier {
  bool _isAuthenticated = false;
  bool get isAuthenticated => _isAuthenticated;

  List<VaultItem> _allItems = [];
  List<VaultItem> get vaultItems => _allItems;

  String _searchText = "";
  String get searchText => _searchText;

  bool _isDarkMode = true;
  bool get isDarkMode => _isDarkMode;

  List<VaultItem> get filteredItems {
    if (_searchText.isEmpty) return _allItems;

    final pattern = RegExp(_searchText, caseSensitive: false);
    return _allItems.where((item) => pattern.hasMatch(item.label)).toList();
  }

  Future<void> fetchVaultData(BuildContext context) async {
    showErrorSnackBar(String message) {
      if (context.mounted) {
        showSnackBar(
          context,
          Text(message, style: TextStyle(color: Colors.white)),
          color: Colors.red.shade900,
        );
      }
    }

    try {
      // Get vaultKey and AccessToken
      final Uint8List? vaultKey = await SessionManager.getVaultKey();
      if (vaultKey == null) {
        showErrorSnackBar("Vault key not found, please login again");
        return;
      }
      final accessToken = await SessionManager.getAccessToken();

      // Make API call
      final Map<String, dynamic> response = await ApiService.get("/vault", {
        'Authorization': 'Bearer $accessToken',
      });

      if (response['success']) {
        final data = response['data'];
        if (data == null || data.length == 0) {
          if (context.mounted) {
            showSnackBar(
              context,
              Text(
                response['message'] ?? "No Data Found!",
                style: TextStyle(color: Colors.white),
              ),
              color: Colors.blue.shade900,
            );
          }
        } else {
          final List<VaultItem> items = [];
          for (var item in data) {
            items.add(VaultItem.getVaultItem(item, vaultKey));
          }
          _allItems = items;
        }
      } else {
        showErrorSnackBar(response['message'] ?? "Something went wrong");

        if (response['message'] != null &&
            response['message'].toString().contains(
              "Invalid or expired session",
            )) {
          SessionManager.clear();
          if (context.mounted) {
            Navigator.pushReplacementNamed(context, "/login");
          }
        }
      }
    } catch (e) {
      showErrorSnackBar(e.toString());
    }

    notifyListeners();
  }

  set isAuthenticated(bool value) {
    _isAuthenticated = value;
    notifyListeners();
  }

  set setDarkMode(bool value) {
    _isDarkMode = value;
    notifyListeners();
  }

  set setVaultList(List<VaultItem> newList) {
    _allItems = newList;
    notifyListeners();
  }

  set setSearchText(String newText) {
    _searchText = newText;
    notifyListeners();
  }
}
