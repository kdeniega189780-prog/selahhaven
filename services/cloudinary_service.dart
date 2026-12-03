import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// Error with a message that is safe to show to the user.
class CloudinaryException implements Exception {
  CloudinaryException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Uploads a picture to Cloudinary (unsigned upload, no API secret needed).
class CloudinaryService {
  CloudinaryService._();

  static const String cloudName = 'n3ywdde1';
  static const String uploadPreset = 'selahhaven';

  /// Uploads the image and returns its https link (secure_url).
  static Future<String> uploadImage(Uint8List bytes, String filename) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(
          http.MultipartFile.fromBytes('file', bytes, filename: filename),
        );

      final streamed = await request.send().timeout(
        const Duration(seconds: 30),
      );
      final body = await streamed.stream.bytesToString();

      if (streamed.statusCode != 200) {
        throw CloudinaryException(
          'Photo upload failed. Check your cloud name and upload preset.',
        );
      }

      final url = (jsonDecode(body) as Map<String, dynamic>)['secure_url'];
      if (url is! String || url.isEmpty) {
        throw CloudinaryException('Photo upload failed. Please try again.');
      }
      return url;
    } on TimeoutException {
      throw CloudinaryException('Photo upload timed out. Check your internet.');
    } on CloudinaryException {
      rethrow;
    } catch (_) {
      throw CloudinaryException(
        'Could not upload the photo. Check your internet.',
      );
    }
  }
}
