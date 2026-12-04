import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImageKitService {
  static final _uuid = const Uuid();

  static Map<String, String> getAuthenticationParameters() {
    final privateKey = dotenv.env['IMAGEKIT_PRIVATE_KEY'] ?? '';
    if (privateKey.isEmpty) {
      throw Exception('IMAGEKIT_PRIVATE_KEY not found in .env');
    }

    // Generate unique token
    final token = _uuid.v4();

    // Generate expire timestamp (valid for 30 minutes)
    final expireTimestamp = DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch ~/ 1000;
    final expire = expireTimestamp.toString();

    // Create signature: HMAC-SHA1 of (token + expire) using privateKey
    final hmac = Hmac(sha1, utf8.encode(privateKey));
    final defaultData = token + expire;
    final digest = hmac.convert(utf8.encode(defaultData));
    final signature = digest.toString();

    return {
      'token': token,
      'expire': expire,
      'signature': signature,
    };
  }
}
