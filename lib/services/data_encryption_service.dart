//femcare_plus\lib\services\data_encryption_service.dart
import 'package:encrypt/encrypt.dart';

class DataEncryptionService {
  final key = Key.fromUtf8('my32lengthSuperSecretKey1234567890');
  final iv = IV.fromLength(16);

  String encryptData(String data) {
    final encrypter = Encrypter(AES(key));
    return encrypter.encrypt(data, iv: iv).base64;
  }

  String decryptData(String encryptedData) {
    final encrypter = Encrypter(AES(key));
    return encrypter.decrypt64(encryptedData, iv: iv);
  }
}