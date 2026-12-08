import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class CachedPayload {
  const CachedPayload({required this.rawJson, required this.savedAt});
  final String rawJson;
  final DateTime savedAt;
}

class FileCache {
  FileCache({Future<Directory> Function()? directoryProvider})
      : _directoryProvider =
            directoryProvider ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _directoryProvider;
  static const _fileName = 'meals_cache.json';

  Future<File> _file() async {
    final dir = await _directoryProvider();
    return File('${dir.path}/$_fileName');
  }

  Future<void> write(String rawJson) async {
    final file = await _file();
    final envelope = jsonEncode({
      'savedAt': DateTime.now().toIso8601String(),
      'data': rawJson,
    });
    await file.writeAsString(envelope, flush: true);
  }

  Future<CachedPayload?> read() async {
    final file = await _file();
    if (!await file.exists()) return null;
    try {
      final text = await file.readAsString();
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic>) return null;
      final savedAtStr = decoded['savedAt'] as String?;
      final data = decoded['data'] as String?;
      if (savedAtStr == null || data == null) return null;
      return CachedPayload(
        rawJson: data,
        savedAt: DateTime.parse(savedAtStr),
      );
    } catch (_) {
      return null;
    }
  }
}