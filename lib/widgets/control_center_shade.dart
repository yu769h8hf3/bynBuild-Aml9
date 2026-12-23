import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../services/launcher_service.dart';
import 'anime_theme.dart';
import 'glass_box.dart';

class ControlCenterShade extends StatefulWidget {
  final AnimeTheme theme;
  final double blur;
  final BatteryInfo battery;
  final int initialTab;
  final VoidCallback onClose;

  const ControlCenterShade({
    super.key,
    required this.theme,
    required this.blur,
    required this.battery,
    this.initialTab = 1,
    required this.onClose,
  });

  @override
  State<ControlCenterShade> createState() => _ControlCenterShadeState();
}

class _ControlCenterShadeState extends State<ControlCenterShade> {
  late int _tab;
  ControlState _state = ControlState.initial();
  List<AppNotificationItem> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _refresh();
  }

  Future<void> _refresh() async {
    final results = await Future.wait([
      LauncherService.getControlState(),
      LauncherService.getNotifications(),
    ]);
    if (!mounted) return;
    setState(() {
      _state = results[0] as ControlState;
      _notifications = results[1] as List<AppNotificationItem>;
      _loading = false;
    });
  }

  String _relativeTime(int postTimeMillis) {
    if (postTimeMillis <= 0) return 'الآن';
    final diff = DateTime.now()
        .difference(DateTime.fromMillisecondsSinceEpoch(postTimeMillis));
    if (diff.inSeconds < 60) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    return 'منذ ${diff.inDays} ي';
  }

  IconData _ringerIcon(int mode) {
    switch (mode) {
      case 0:
        return Icons.volume_off_rounded;
      case 1:
        return Icons.vibration_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  String _ringerLabel(int mode) {
    switch (mode) {
      case 0:
        return 'صامت';
      case 1:
        return 'اهتزاز';
      default:
        return 'رنين';
    }
  }

  Color _notifAccent(AppNotificationItem n) {
    if (n.color != 0) {
      return Color(n.color).withValues(alpha: 1.0);
    }
    return widget.theme.primary;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) < -360) widget.onClose();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        child: GlassBox(
          blur: widget.blur + 8,
          opacity: 0.22,
          borderRadius: 32,
          tintColor: widget.theme.bgColors.first,
          borderColor: widget.theme.primary.withValues(alpha: 0.45),
          shadows: [
            BoxShadow(
              color: widget.theme.primary.withValues(alpha: 0.28),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 14),
              _buildTabs(),
              const SizedBox(height: 14),
              Expanded(
                child: _loading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: widget.theme.primary,
                          strokeWidth: 2.5,
                        ),
                      )
                    : AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: _tab == 0
                            ? _buildNotificationsTab()
                            : _buildControlCenterTab(),
                      ),
              ),
              const SizedBox(height: 6),
              GestureDetector(
                onTap: widget.onClose,
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(Icons.auto_awesome_rounded, color: widget.theme.accent, size: 19),
        const SizedBox(width: 8),
        const Expanded(
          child: Text(
            'مركز التحكم والإشعارات',
            style: TextStyle(
              color: Colors.white,
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (widget.battery.level >= 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.battery.isCharging
                      ? Icons.battery_charging_full_rounded
                      : Icons.battery_std_rounded,
                  color: widget.battery.isCharging
                      ? const Color(0xFF7BFFB2)
                      : widget.theme.accent,
                  size: 14,
                ),
                const SizedBox(width: 3),
                Text(
                  '${widget.battery.level}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: _refresh,
          child: GlassBox(
            shape: BoxShape.circle,
            blur: widget.blur * 0.4,
            opacity: 0.16,
            padding: const EdgeInsets.all(7),
            child: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: widget.onClose,
          child: GlassBox(
            shape: BoxShape.circle,
            blur: widget.blur * 0.4,
            opacity: 0.16,
            padding: const EdgeInsets.all(7),
            child: const Icon(
              Icons.close_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return GlassBox(
      blur: widget.blur * 0.5,
      opacity: 0.12,
      borderRadius: 20,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _tabItem(
            index: 1,
            icon: Icons.tune_rounded,
            label: 'لوحة التحكم',
          ),
          _tabItem(
            index: 0,
            icon: Icons.notifications_rounded,
            label: 'الإشعارات (${_notifications.length})',
          ),
        ],
      ),
    );
  }

  Widget _tabItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final active = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _tab = index);
          _refresh();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: active
                ? LinearGradient(
                    colors: [widget.theme.primary, widget.theme.secondary],
                  )
                : null,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: widget.theme.primary.withValues(alpha: 0.42),
                      blurRadius: 14,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: active ? 1.0 : 0.72),
                  fontSize: 12.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControlCenterTab() {
    return SingleChildScrollView(
      key: const ValueKey('cc_tab'),
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.05,
            children: [
              _quickTile(
                icon: Icons.wifi_rounded,
                label: 'واي فاي',
                active: false,
                onTap: () => LauncherService.openQuickSetting('wifi'),
              ),
              _quickTile(
                icon: Icons.bluetooth_rounded,
                label: 'بلوتوث',
                active: false,
                onTap: () => LauncherService.openQuickSetting('bluetooth'),
              ),
              _quickTile(
                icon: _state.flashlightOn
                    ? Icons.flashlight_on_rounded
                    : Icons.flashlight_off_rounded,
                label: 'الفلاش',
                active: _state.flashlightOn,
                onTap: () async {
                  final on = await LauncherService.toggleFlashlight();
                  if (!mounted) return;
                  setState(() {
                    _state = ControlState(
                      volume: _state.volume,
                      ringerMode: _state.ringerMode,
                      brightness: _state.brightness,
                      canWriteBrightness: _state.canWriteBrightness,
                      flashlightOn: on,
                      notificationAccess: _state.notificationAccess,
                    );
                  });
                },
              ),
              _quickTile(
                icon: _ringerIcon(_state.ringerMode),
                label: _ringerLabel(_state.ringerMode),
                active: _state.ringerMode != 2,
                onTap: () async {
                  final mode = await LauncherService.cycleRingerMode();
                  if (!mounted) return;
                  setState(() {
                    _state = ControlState(
                      volume: _state.volume,
                      ringerMode: mode,
                      brightness: _state.brightness,
                      canWriteBrightness: _state.canWriteBrightness,
                      flashlightOn: _state.flashlightOn,
                      notificationAccess: _state.notificationAccess,
                    );
                  });
                },
              ),
              _quickTile(
                icon: Icons.airplanemode_active_rounded,
                label: 'الطيران',
                active: false,
                onTap: () => LauncherService.openQuickSetting('airplane'),
              ),
              _quickTile(
                icon: Icons.settings_rounded,
                label: 'الإعدادات',
                active: false,
                onTap: () => LauncherService.openQuickSetting('settings'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildGlassSliderCard(
            title: 'مستوى الصوت (الوسائط)',
            icon: _state.volume <= 0.01
                ? Icons.volume_mute_rounded
                : (_state.volume < 0.5
                    ? Icons.volume_down_rounded
                    : Icons.volume_up_rounded),
            value: _state.volume,
            min: 0.0,
            max: 1.0,
            accentColor: widget.theme.primary,
            onChanged: (v) async {
              setState(() {
                _state = ControlState(
                  volume: v,
                  ringerMode: _state.ringerMode,
                  brightness: _state.brightness,
                  canWriteBrightness: _state.canWriteBrightness,
                  flashlightOn: _state.flashlightOn,
                  notificationAccess: _state.notificationAccess,
                );
              });
              await LauncherService.setMediaVolume(v);
            },
            trailingAction: IconButton(
              tooltip: 'إعدادات الصوت',
              onPressed: () => LauncherService.openQuickSetting('sound'),
              icon: Icon(
                Icons.graphic_eq_rounded,
                color: widget.theme.accent,
                size: 20,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildGlassSliderCard(
            title: 'سطوع الشاشة',
            icon: Icons.wb_sunny_rounded,
            value: _state.brightness,
            min: 0.05,
            max: 1.0,
            accentColor: widget.theme.secondary,
            onChanged: (v) async {
              setState(() {
                _state = ControlState(
                  volume: _state.volume,
                  ringerMode: _state.ringerMode,
                  brightness: v,
                  canWriteBrightness: _state.canWriteBrightness,
                  flashlightOn: _state.flashlightOn,
                  notificationAccess: _state.notificationAccess,
                );
              });
              await LauncherService.setBrightness(v);
            },
            trailingAction: !_state.canWriteBrightness
                ? TextButton(
                    onPressed: () async {
                      await LauncherService.openWriteSettings();
                    },
                    child: Text(
                      'إذن',
                      style: TextStyle(
                        color: widget.theme.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _quickTile({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutBack,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: active
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.theme.primary.withValues(alpha: 0.85),
                    widget.theme.secondary.withValues(alpha: 0.8),
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: 0.16),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                ),
          border: Border.all(
            color: active
                ? Colors.white.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.24),
            width: 1.2,
          ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: widget.theme.primary.withValues(alpha: 0.45),
                    blurRadius: 16,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlassSliderCard({
    required String title,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required Color accentColor,
    required ValueChanged<double> onChanged,
    Widget? trailingAction,
  }) {
    final pct = ((value / max) * 100).round().clamp(0, 100);
    return GlassBox(
      blur: widget.blur * 0.6,
      opacity: 0.14,
      borderRadius: 24,
      borderColor: accentColor.withValues(alpha: 0.36),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentColor.withValues(alpha: 0.25),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  color: widget.theme.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (trailingAction != null) trailingAction,
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 7,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
              activeTrackColor: accentColor,
              inactiveTrackColor: Colors.white.withValues(alpha: 0.16),
              thumbColor: Colors.white,
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab() {
    if (!_state.notificationAccess) {
      return Center(
        key: const ValueKey('notif_perm'),
        child: GlassBox(
          blur: widget.blur * 0.6,
          opacity: 0.16,
          borderRadius: 26,
          borderColor: widget.theme.primary.withValues(alpha: 0.45),
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [widget.theme.primary, widget.theme.secondary],
                  ),
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'تفعيل قراءة الإشعارات',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'اسمح لـ انيمي ماتريال بالوصول إلى الإشعارات لعرضها هنا بتصميم جلاس وأنيميشن مميز.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: LauncherService.openNotificationAccessSettings,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      colors: [widget.theme.primary, widget.theme.secondary],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: widget.theme.primary.withValues(alpha: 0.45),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const Text(
                    'فتح إعدادات الإشعارات',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_notifications.isEmpty) {
      return Center(
        key: const ValueKey('notif_empty'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              color: widget.theme.accent.withValues(alpha: 0.7),
              size: 44,
            ),
            const SizedBox(height: 10),
            Text(
              'لا توجد إشعارات الآن',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.8),
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      key: const ValueKey('notif_list'),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () async {
              await LauncherService.clearAllNotifications();
              await _refresh();
            },
            icon: Icon(
              Icons.clear_all_rounded,
              color: widget.theme.accent,
              size: 18,
            ),
            label: Text(
              'مسح الكل',
              style: TextStyle(
                color: widget.theme.accent,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: _notifications.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final n = _notifications[index];
              final accent = _notifAccent(n);

              return TweenAnimationBuilder<double>(
                key: ValueKey('anim_${n.key}'),
                tween: Tween(begin: 0.0, end: 1.0),
                duration:
                    Duration(milliseconds: 220 + (index * 40).clamp(0, 240)),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Transform.translate(
                    offset: Offset(0, 14 * (1 - value)),
                    child: Opacity(opacity: value, child: child),
                  );
                },
                child: Dismissible(
                  key: ValueKey(n.key),
                  direction: n.isClearable
                      ? DismissDirection.horizontal
                      : DismissDirection.none,
                  onDismissed: (_) async {
                    setState(() {
                      _notifications.removeWhere((item) => item.key == n.key);
                    });
                    await LauncherService.dismissNotification(n.key);
                  },
                  child: GestureDetector(
                    onTap: () async {
                      await LauncherService.openNotification(n.key);
                      widget.onClose();
                    },
                    child: GlassBox(
                      blur: widget.blur * 0.6,
                      opacity: 0.16,
                      borderRadius: 22,
                      tintColor: accent,
                      borderColor: accent.withValues(alpha: 0.52),
                      shadows: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.22),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 4,
                            height: 44,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [accent, widget.theme.accent],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.appName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: widget.theme.accent,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _relativeTime(n.postTime),
                                      style: TextStyle(
                                        color:
                                            Colors.white.withValues(alpha: 0.6),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                                if (n.title.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    n.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                                if (n.text.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    n.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.84),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (n.isClearable)
                            IconButton(
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: () async {
                                setState(() {
                                  _notifications
                                      .removeWhere((item) => item.key == n.key);
                                });
                                await LauncherService.dismissNotification(
                                    n.key);
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Colors.white60,
                                size: 17,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
