import 'package:flutter/services.dart';
import '../models/app_info.dart';

class LauncherService {
  static const MethodChannel _channel =
      MethodChannel('anime_material/launcher');

  static Future<List<AppInfo>> getInstalledApps() async {
    try {
      final List<dynamic>? raw =
          await _channel.invokeMethod<List<dynamic>>('getInstalledApps');
      if (raw == null) return [];
      final apps = raw
          .whereType<Map<dynamic, dynamic>>()
          .map(AppInfo.fromMap)
          .where((a) => a.packageName.isNotEmpty)
          .toList();
      apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return apps;
    } on PlatformException {
      return [];
    } catch (_) {
      return [];
    }
  }

  static Future<bool> launchApp(String packageName) async {
    try {
      final bool? ok = await _channel.invokeMethod<bool>(
        'launchApp',
        {'packageName': packageName},
      );
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAppInfo(String packageName) async {
    try {
      await _channel.invokeMethod<void>(
        'openAppInfo',
        {'packageName': packageName},
      );
    } catch (_) {}
  }

  static Future<void> uninstallApp(String packageName) async {
    try {
      await _channel.invokeMethod<void>(
        'uninstallApp',
        {'packageName': packageName},
      );
    } catch (_) {}
  }

  static Future<bool> isDefaultLauncher() async {
    try {
      final bool? res =
          await _channel.invokeMethod<bool>('isDefaultLauncher');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openDefaultLauncherSettings() async {
    try {
      await _channel.invokeMethod<void>('openDefaultLauncherSettings');
    } catch (_) {}
  }

  static Future<BatteryInfo> getBatteryInfo() async {
    try {
      final Map<dynamic, dynamic>? res =
          await _channel.invokeMethod<Map<dynamic, dynamic>>('getBatteryInfo');
      return BatteryInfo.fromMap(res);
    } catch (_) {
      return const BatteryInfo(level: -1, isCharging: false);
    }
  }
}
