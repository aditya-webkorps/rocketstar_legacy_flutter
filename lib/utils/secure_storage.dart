import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Helper class to access the Flutter iOS/Android secure storage.
class SecureStorage {
  // Single instance of SecureStorage class
  static SecureStorage? _secureStorage;

  final FlutterSecureStorage _storage;

  // Private internal constructor
  SecureStorage._internal() : this._storage = FlutterSecureStorage();

  // Factory constructor to provice single instance.
  factory SecureStorage() {
    if (_secureStorage == null) _secureStorage = SecureStorage._internal();

    return _secureStorage!;
  }

  /// Reads and returns the value for given key from SecureStorage.
  Future<String?> read(String key) async {
    // Read from secure storage
    String? value = await _storage.read(key: key);

    return value;
  }

  /// Encrypts and saves the [key] with the given [value].
  Future<void> write(String key, String value) async {
    await _storage.write(key: key, value: value);
    return;
  }

  /// Deletes associated value for the given [key].
  Future<void> delete(String key) async {
    await _storage.delete(key: key);
    return;
  }

  /// Delete all keys.
  Future<void> deleteAll() async {
    await _storage.deleteAll();
    return;
  }
}
