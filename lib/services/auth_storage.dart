import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

class AuthStorage {
  static Map<String, dynamic>? _webMemoryAuth;

  Future<File> get _authFile async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/medivault_auth.json');
  }

  Future<Map<String, dynamic>?> readAuthData() async {
    if (kIsWeb) {
      return _webMemoryAuth;
    }
    try {
      final file = await _authFile;
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      return jsonDecode(content) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser({
    required String fullName,
    required String email,
    required String password,
    required bool isLoggedIn,
  }) async {
    final data = <String, dynamic>{
      'fullName': fullName,
      'email': email,
      'password': password,
      'isLoggedIn': isLoggedIn,
    };
    if (kIsWeb) {
      _webMemoryAuth = data;
      return;
    }
    try {
      final file = await _authFile;
      await file.writeAsString(jsonEncode(data));
    } catch (_) {}
  }

  Future<void> setLoggedIn(bool status) async {
    if (kIsWeb) {
      if (_webMemoryAuth != null) {
        _webMemoryAuth!['isLoggedIn'] = status;
      }
      return;
    }
    try {
      final existing = await readAuthData();
      if (existing != null) {
        existing['isLoggedIn'] = status;
        final file = await _authFile;
        await file.writeAsString(jsonEncode(existing));
      }
    } catch (_) {}
  }
}