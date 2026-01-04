import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

class CloudinaryService {
  final String cloudName = 'dbzkhhtwx';
  final String apiKey = '832348484891837';
  final String apiSecret = '04vmG8vfYj1-S1EO0TGPJ72xlKA';

  Future<String?> uploadImage(File imageFile) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();

    // Generate Signature
    // Parameters to sign: timestamp
    // String to sign: "timestamp=1234567890" + api_secret
    final String toSign = 'timestamp=$timestamp$apiSecret';
    final String signature = sha1.convert(utf8.encode(toSign)).toString();

    var uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );
    var request = http.MultipartRequest('POST', uri);

    request.fields['timestamp'] = timestamp;
    request.fields['api_key'] = apiKey;
    request.fields['signature'] = signature;

    var multipartFile = await http.MultipartFile.fromPath(
      'file',
      imageFile.path,
    );
    request.files.add(multipartFile);

    try {
      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.toBytes();
        var responseString = String.fromCharCodes(responseData);
        var jsonResponse = jsonDecode(responseString);
        return jsonResponse['secure_url'];
      } else {
        print('Cloudinary Upload Failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error uploading to Cloudinary: $e');
      return null;
    }
  }
}
