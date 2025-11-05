import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class StorageService {
  StorageService({String fileName = 'usage_records.json'}) : _fileName = fileName;

  final String _fileName;

  Future<File> _resolveFile() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_fileName');
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString(jsonEncode(<dynamic>[]));
    }
    return file;
  }

  Future<List<Map<String, dynamic>>> readList() async {
    final file = await _resolveFile();
    final raw = await file.readAsString();
    final data = jsonDecode(raw);
    if (data is List) return data.cast<Map<String, dynamic>>();
    return <Map<String, dynamic>>[];
  }

  Future<void> writeList(List<Map<String, dynamic>> data) async {
    final file = await _resolveFile();
    await file.writeAsString(jsonEncode(data));
  }
}


