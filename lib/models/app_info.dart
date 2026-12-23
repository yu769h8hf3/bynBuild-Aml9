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
