import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

Future<String> createRecordingPath() async => '';

Future<void> deleteRecording(String path) async =>
    web.URL.revokeObjectURL(path);

Future<Uint8List> readRecording(String path) async =>
    (await http.get(Uri.parse(path))).bodyBytes;
