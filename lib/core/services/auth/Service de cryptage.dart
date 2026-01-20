import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:encrypt/encrypt.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';

/// ==========================
/// 🔐 SERVICE DE CHIFFREMENT
/// ==========================
class EncryptionService {
  EncryptionService._();

  static final _key = Key.fromSecureRandom(32);
  static final _encrypter = Encrypter(AES(_key, mode: AESMode.cbc));

  static String encrypt(String plainText) {
    final iv = IV.fromSecureRandom(16);
    final encrypted = _encrypter.encrypt(plainText, iv: iv);
    return '${iv.base64}:${encrypted.base64}';
  }

  static String decrypt(String encryptedText) {
    final parts = encryptedText.split(':');
    final iv = IV.fromBase64(parts[0]);
    final encrypted = Encrypted.fromBase64(parts[1]);
    return _encrypter.decrypt(encrypted, iv: iv);
  }
}

/// ==========================
/// 🔐 STOCKAGE SÉCURISÉ HIVE
/// ==========================
class SecureStorage {
  SecureStorage._();

  static const _secureStorage = FlutterSecureStorage();
  static const _keyName = 'hive_encryption_key';

  static Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(dir.path);

    final encryptionKey = await _getEncryptionKey();
    await Hive.openBox(
      'messages',
      encryptionCipher: HiveAesCipher(encryptionKey),
    );
  }

  /// Génère ou récupère une clé AES 256 bits
  static Future<Uint8List> _getEncryptionKey() async {
    final storedKey = await _secureStorage.read(key: _keyName);

    if (storedKey != null) {
      return base64Url.decode(storedKey);
    }

    final key = _generateSecureKey();
    await _secureStorage.write(
      key: _keyName,
      value: base64UrlEncode(key),
    );

    return key;
  }

  static Uint8List _generateSecureKey() {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(32, (_) => random.nextInt(256)),
    );
  }
}
