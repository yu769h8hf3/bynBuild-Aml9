import 'dart:typed_data';

class AppInfo {
  final String name;
  final String packageName;
  final Uint8List? iconBytes;

  const AppInfo({
    required this.name,
    required this.packageName,
    this.iconBytes,
  });

  factory AppInfo.fromMap(Map<dynamic, dynamic> map) {
    final dynamic rawIcon = map['icon'];
    return AppInfo(
      name: (map['name'] ?? '').toString(),
      packageName: (map['packageName'] ?? '').toString(),
      iconBytes: rawIcon is Uint8List
          ? rawIcon
          : (rawIcon is List<int> ? Uint8List.fromList(rawIcon) : null),
    );
  }
}

class BatteryInfo {
  final int level;
  final bool isCharging;

  const BatteryInfo({required this.level, required this.isCharging});

  factory BatteryInfo.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) {
      return const BatteryInfo(level: -1, isCharging: false);
    }
    return BatteryInfo(
      level: (map['level'] as num?)?.toInt() ?? -1,
      isCharging: map['isCharging'] == true,
    );
  }
}

class ControlState {
  final double volume;
  final int ringerMode;
  final double brightness;
  final bool canWriteBrightness;
  final bool flashlightOn;
  final bool notificationAccess;

  const ControlState({
    required this.volume,
    required this.ringerMode,
    required this.brightness,
    required this.canWriteBrightness,
    required this.flashlightOn,
    required this.notificationAccess,
  });

  factory ControlState.initial() => const ControlState(
        volume: 0.5,
        ringerMode: 2,
        brightness: 0.6,
        canWriteBrightness: false,
        flashlightOn: false,
        notificationAccess: false,
      );

  factory ControlState.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null) return ControlState.initial();
    return ControlState(
      volume: ((map['volume'] as num?)?.toDouble() ?? 0.5).clamp(0.0, 1.0),
      ringerMode: (map['ringerMode'] as num?)?.toInt() ?? 2,
      brightness:
          ((map['brightness'] as num?)?.toDouble() ?? 0.6).clamp(0.05, 1.0),
      canWriteBrightness: map['canWriteBrightness'] == true,
      flashlightOn: map['flashlightOn'] == true,
      notificationAccess: map['notificationAccess'] == true,
    );
  }
}

class AppNotificationItem {
  final String key;
  final String packageName;
  final String appName;
  final String title;
  final String text;
  final int postTime;
  final int color;
  final bool isClearable;

  const AppNotificationItem({
    required this.key,
    required this.packageName,
    required this.appName,
    required this.title,
    required this.text,
    required this.postTime,
    required this.color,
    required this.isClearable,
  });

  factory AppNotificationItem.fromMap(Map<dynamic, dynamic> map) {
    return AppNotificationItem(
      key: (map['key'] ?? '').toString(),
      packageName: (map['packageName'] ?? '').toString(),
      appName: (map['appName'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      postTime: (map['postTime'] as num?)?.toInt() ?? 0,
      color: (map['color'] as num?)?.toInt() ?? 0,
      isClearable: map['isClearable'] != false,
    );
  }
}
