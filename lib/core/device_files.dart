import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart' show MethodChannel;

abstract final class DeviceFiles {
  static const _channel = MethodChannel('campuslife/files');
  static Future<bool> exportJson(String json) async => await _channel.invokeMethod<bool>('export',json) ?? false;
  static Future<String?> importJson() => _channel.invokeMethod<String>('import');
  static Future<String?> pickImage() => _channel.invokeMethod<String>('image');
  static Uint8List? imageBytes(String encoded) {
    if (encoded.isEmpty) return null;
    try { return base64Decode(encoded); } on FormatException { return null; }
  }
}
