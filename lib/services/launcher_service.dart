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

  static Future<ControlState> getControlState() async {
    try {
      final Map<dynamic, dynamic>? res =
          await _channel.invokeMethod<Map<dynamic, dynamic>>('getControlState');
      return ControlState.fromMap(res);
    } catch (_) {
      return ControlState.initial();
    }
  }

  static Future<double> setMediaVolume(double value) async {
    try {
      final double? res = await _channel.invokeMethod<double>(
        'setMediaVolume',
        {'value': value.clamp(0.0, 1.0)},
      );
      return res ?? value;
    } catch (_) {
      return value;
    }
  }

  static Future<int> cycleRingerMode() async {
    try {
      final int? res = await _channel.invokeMethod<int>('cycleRingerMode');
      return res ?? 2;
    } catch (_) {
      return 2;
    }
  }

  static Future<bool> toggleFlashlight() async {
    try {
      final bool? res = await _channel.invokeMethod<bool>('toggleFlashlight');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<double> setBrightness(double value) async {
    try {
      final double? res = await _channel.invokeMethod<double>(
        'setBrightness',
        {'value': value.clamp(0.05, 1.0)},
      );
      return res ?? value;
    } catch (_) {
      return value;
    }
  }

  static Future<void> openWriteSettings() async {
    try {
      await _channel.invokeMethod<void>('openWriteSettings');
    } catch (_) {}
  }

  static Future<void> openQuickSetting(String target) async {
    try {
      await _channel.invokeMethod<void>(
        'openQuickSetting',
        {'target': target},
      );
    } catch (_) {}
  }

  static Future<bool> isNotificationAccessEnabled() async {
    try {
      final bool? res =
          await _channel.invokeMethod<bool>('isNotificationAccessEnabled');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openNotificationAccessSettings() async {
    try {
      await _channel.invokeMethod<void>('openNotificationAccessSettings');
    } catch (_) {}
  }

  static Future<List<AppNotificationItem>> getNotifications() async {
    try {
      final List<dynamic>? raw =
          await _channel.invokeMethod<List<dynamic>>('getNotifications');
      if (raw == null) return [];
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map(AppNotificationItem.fromMap)
          .where((n) => n.key.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<bool> dismissNotification(String key) async {
    try {
      final bool? res = await _channel.invokeMethod<bool>(
        'dismissNotification',
        {'key': key},
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> clearAllNotifications() async {
    try {
      final bool? res =
          await _channel.invokeMethod<bool>('clearAllNotifications');
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> openNotification(String key) async {
    try {
      final bool? res = await _channel.invokeMethod<bool>(
        'openNotification',
        {'key': key},
      );
      return res ?? false;
    } catch (_) {
      return false;
    }
  }
}
