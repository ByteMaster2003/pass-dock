import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pass_dock/data/vault_item.dart';
import 'package:intl/intl.dart';
import 'package:pass_dock/services/api_service.dart';
import 'package:pass_dock/services/encryption_service.dart';
import 'package:pass_dock/services/session_manager.dart';
import 'package:pass_dock/utils/crypto.dart';
import 'package:pass_dock/widgets/dialog.dart';
import 'package:pass_dock/widgets/theme_icon.dart';

class VaultItemPage extends StatefulWidget {
  final VaultItem? item;
  final bool? isEdit;
  final bool? isNew;
  const VaultItemPage({super.key, this.item, this.isEdit, this.isNew});

  @override
  State<VaultItemPage> createState() => _VaultItemPageState();
}

class _VaultItemPageState extends State<VaultItemPage> {
  final _labelController = TextEditingController();
  final _usernameController = TextEditingController();

  final _backupCodesController = TextEditingController();
  final _recoveryEmailController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  VaultItem? _item;
  bool _isEdit = false;
  bool _isNew = false;
  bool _hidePass = true;

  @override
  void initState() {
    super.initState();

    _item = widget.item;
    _isEdit = widget.isEdit ?? false;
    _isNew = widget.isNew ?? false;

    if (_item != null) {
      _labelController.text = _item?.label ?? "-";
      _usernameController.text = _item?.username ?? "-";

      _emailController.text = _item?.email ?? "-";
      _passwordController.text = _item?.password ?? "";
      _descriptionController.text = _item?.description ?? "-";

      _backupCodesController.text = _item?.backupCodes ?? "-";
      _recoveryEmailController.text = _item?.recoveryEmail ?? "-";
      _phoneNumberController.text = _item?.phoneNumber ?? "-";
    }
  }

  // Function to copy text to clipboard and show feedback (same as above)
  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: Duration(seconds: 5),
        content: Text(
          'Content copied to clipboard!',
          style: TextStyle(color: Colors.white),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showSnackBar(Text content, Color? bg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: Duration(seconds: 5),
        content: content,
        behavior: SnackBarBehavior.floating,
        backgroundColor: bg ?? Colors.green,
      ),
    );
  }

  void _makeApiCall() async {
    final Uint8List? vaultKey = await SessionManager.getVaultKey();
    if (vaultKey == null) {
      _showSnackBar(
        Text(
          "Vault key not found, please login again",
          style: TextStyle(color: Colors.white),
        ),
        Colors.red.shade900,
      );
      return;
    }
    final accessToken = await SessionManager.getAccessToken();

    final jsonData = jsonEncode({
      'label': _labelController.text,
      'password': _passwordController.text,
      'username': _usernameController.text,
      'email': _emailController.text,
      'backup_codes': _backupCodesController.text,
      'recovery_email': _recoveryEmailController.text,
      'phone_number': _phoneNumberController.text,
      'description': _descriptionController.text,
    });
    final result = EncryptionService.encryptData(jsonData, vaultKey);
    final payload = {
      'label': EncryptionService.computeLabelHMAC(
        _labelController.text,
        vaultKey,
      ),
      'iv': result['iv'],
      'ciphertext': result['ciphertext'],
    };

    try {
      if (_isNew) {
        final response = await ApiService.post("/vault", payload, {
          'Content-Type': "application/json",
          'Authorization': 'Bearer $accessToken',
        });

        if (response['success']) {
          _showSnackBar(
            Text(response['message'] ?? "New Item Created Successfully"),
            Colors.green,
          );
          setState(() {
            _isNew = false;
          });
        } else {
          _showSnackBar(
            Text(
              response['message'] ?? "Something went wrong",
              style: TextStyle(color: Colors.white),
            ),
            Colors.red.shade900,
          );
        }
      }
      if (_isEdit) {
        final itemId = _item!.id;
        final response = await ApiService.put("/vault/$itemId", payload, {
          'Content-Type': "application/json",
          'Authorization': 'Bearer $accessToken',
        });

        if (response['success']) {
          _showSnackBar(
            Text(response['message'] ?? "Vault Item Updated Successfully"),
            Colors.green,
          );

          setState(() {
            _isEdit = false;
          });
        } else {
          _showSnackBar(
            Text(
              response['message'] ?? "Something went wrong",
              style: TextStyle(color: Colors.white),
            ),
            Colors.red.shade900,
          );
        }
      }
    } catch (e) {
      _showSnackBar(Text(e.toString()), Colors.red.shade900);
    }
  }

  void _deleteItem() async {
    final bool? confirmed = await showConfirmationDialog(
      context,
      'Confirm Deletion',
      'Are you sure you want to permanently delete this item? This action cannot be undone.',
    );

    if (confirmed == true) {
      try {
        final accessToken = await SessionManager.getAccessToken();

        final itemId = _item!.id;
        final response = await ApiService.delete("/vault/$itemId", {
          'Authorization': 'Bearer $accessToken',
        });

        if (response['success']) {
          _showSnackBar(
            Text(response['message'] ?? "Vault Item Deleted Successfully"),
            Colors.green,
          );

          if (mounted) Navigator.pop(context);
        } else {
          _showSnackBar(
            Text(
              response['message'] ?? "Something went wrong",
              style: TextStyle(color: Colors.white),
            ),
            Colors.red.shade900,
          );
        }
      } catch (e) {
        _showSnackBar(Text(e.toString()), Colors.red.shade900);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    double deviceWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.only(right: 6.0),
        centerTitle: deviceWidth > 500,
        title: Text(
          _isEdit
              ? "Update Vault Item"
              : _isNew
              ? "New Vault Item"
              : "Vault Item",
        ),
        actions: [
          ThemeIcon(),
          IconButton(
            icon: Icon(_isEdit ? Icons.close : Icons.edit),
            onPressed: () => {
              setState(() {
                _isEdit = !_isEdit;
              }),
            },
            color: _isEdit ? Colors.red.shade900 : null,
          ),
          if (!_isEdit && !_isNew)
            IconButton(
              icon: Icon(Icons.delete),
              onPressed: () => _deleteItem(),
              color: Colors.red.shade700,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            margin: EdgeInsets.only(top: deviceWidth > 500 ? 50.0 : 0),
            padding: const EdgeInsets.all(20.0),
            width: deviceWidth > 500 ? 500 : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              spacing: 10.0,
              children: [
                // Label Field
                TextField(
                  controller: _labelController,
                  readOnly: !_isNew && !_isEdit,
                  decoration: InputDecoration(
                    labelText: "Label",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                  ),
                ),

                // Username Field
                TextField(
                  controller: _usernameController,
                  readOnly: !_isNew && !_isEdit,
                  decoration: InputDecoration(
                    labelText: "Username",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                    suffixIcon: _isEdit || _isNew
                        ? null
                        : InkWell(
                            onTap: () => _copyToClipboard(
                              context,
                              _usernameController.text,
                            ),
                            child: const Icon(Icons.copy),
                          ),
                  ),
                ),

                // Email Field
                TextField(
                  controller: _emailController,
                  readOnly: !_isNew && !_isEdit,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                    suffixIcon: _isEdit || _isNew
                        ? null
                        : InkWell(
                            onTap: () => _copyToClipboard(
                              context,
                              _emailController.text,
                            ),
                            child: const Icon(Icons.copy),
                          ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),

                // Password field
                TextField(
                  controller: _passwordController,
                  obscureText: _hidePass,
                  readOnly: !_isNew && !_isEdit,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.only(right: 12.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 10.0,
                        children: [
                          if (_isEdit || _isNew)
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _passwordController.text =
                                      CryptoUtil.generateRandomPassword();
                                });
                              },
                              borderRadius: BorderRadius.circular(30.0),
                              child: const Icon(Icons.password),
                            ),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _hidePass = !_hidePass;
                              });
                            },
                            borderRadius: BorderRadius.circular(30.0),
                            child: const Icon(Icons.remove_red_eye),
                          ),
                          if (!(_isEdit || _isNew))
                            InkWell(
                              onTap: () => _copyToClipboard(
                                context,
                                _passwordController.text,
                              ),
                              child: const Icon(Icons.copy),
                            ),
                        ],
                      ),
                    ),
                  ),
                  keyboardType: TextInputType.visiblePassword,
                ),

                // Description field
                TextField(
                  controller: _descriptionController,
                  readOnly: !_isNew && !_isEdit,

                  decoration: InputDecoration(
                    labelText: "Description",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                  ),
                ),

                // Backup Codes field
                TextField(
                  controller: _backupCodesController,
                  readOnly: !_isNew && !_isEdit,

                  maxLines: null,
                  decoration: InputDecoration(
                    labelText: "Backup Codes",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                  ),
                ),

                // Recovery Email field
                TextField(
                  controller: _recoveryEmailController,
                  readOnly: !_isNew && !_isEdit,

                  decoration: InputDecoration(
                    labelText: "Recovery Email",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                    suffixIcon: _isEdit || _isNew
                        ? null
                        : InkWell(
                            onTap: () => _copyToClipboard(
                              context,
                              _recoveryEmailController.text,
                            ),
                            child: const Icon(Icons.copy),
                          ),
                  ),
                ),

                // Phone Number field
                TextField(
                  controller: _phoneNumberController,
                  readOnly: !_isNew && !_isEdit,

                  decoration: InputDecoration(
                    labelText: "Phone Number",
                    border: !_isNew && !_isEdit
                        ? InputBorder.none
                        : OutlineInputBorder(),
                    suffixIcon: _isEdit || _isNew
                        ? null
                        : InkWell(
                            onTap: () => _copyToClipboard(
                              context,
                              _phoneNumberController.text,
                            ),
                            child: const Icon(Icons.copy),
                          ),
                  ),
                ),

                if (_isEdit)
                  ElevatedButton(
                    onPressed: () => _makeApiCall(),
                    child: Text("Update"),
                  ),
                if (_isNew)
                  ElevatedButton(
                    onPressed: () => _makeApiCall(),
                    child: Text("Create"),
                  ),

                SizedBox(height: 20.0),
                if (_item != null && !(_isEdit || _isNew))
                  Text(
                    "Last updated: ${DateFormat('dd MMM yyyy, hh:mm a').format(_item!.updatedAt)}",
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
