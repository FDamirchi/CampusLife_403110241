import 'package:flutter/services.dart';
import 'locale.dart';

abstract final class LocalSecurity {
  static const _channel = MethodChannel('campuslife/security');
  static Future<Map<String,bool>> status() async {
    try {
      final value = await _channel.invokeMapMethod<String,bool>('status');
      return value ?? {};
    } on MissingPluginException { return {}; }
  }
  static Future<bool> locked() async {
    try { return await _channel.invokeMethod<bool>('locked') ?? false; }
    on MissingPluginException { return false; }
  }
  static Future<bool> action(String name,[Object? args]) async {
    try { return await _channel.invokeMethod<bool>(name,args) ?? false; }
    on PlatformException { return false; }
    on MissingPluginException { return false; }
  }
  static Future<bool> biometric({required bool enable}) => action(enable?'enableBio':'unlockBio', AppLocale.english);
}
