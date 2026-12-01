import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

class UploadedFile {
  final String url;
  final String name;
  const UploadedFile({required this.url, required this.name});
}

class UploadService {
  static const _cloudName = 'h3tx1ubd';
  static const _uploadPreset = 'notice_board_unsigned';

  Future<UploadedFile> upload(PlatformFile file) async {
    final uri =
        Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/auto/upload');

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = _uploadPreset
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        file.bytes!,
        filename: file.name,
      ));

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200) {
      throw Exception('Upload failed (${response.statusCode}): ${response.body}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return UploadedFile(url: data['secure_url'], name: file.name);
  }
}