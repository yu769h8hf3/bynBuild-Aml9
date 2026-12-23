import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_info.dart';
import '../services/launcher_service.dart';
import '../widgets/anime_theme.dart';
import '../widgets/glass_box.dart';

enum LockClockStyle { vertical, horizontal, orbit }

extension LockClockStyleInfo on LockClockStyle {
  String get label {
    switch (this) {
      case LockClockStyle.vertical:
        return 'عمودي';
      case LockClockStyle.horizontal:
        return 'أفقي';
      case LockClockStyle.orbit:
        return 'حلقة';
    }
  }
}

class LockScreenOverlay extends StatefulWidget {
  final AnimeTheme theme;
  final double blur;
  final BatteryInfo battery;
  final LockClockStyle clockStyle;
  final VoidCallback onUnlock;
  final VoidCallback onOpenNotifications;

  const LockScreenOverlay({
    super.key,
    required this.theme,
    required this.blur,
    required this.battery,
    required this.clockStyle,
    required this.onUnlock,
    required this.onOpenNotifications,
  });

  @override
  State<LockScreenOverlay> createState() => _LockScreenOverlayState();
}

class _LockScreenOverlayState extends State<LockScreenOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  Timer? _timer;
  DateTime _now = DateTime.now();
  double _dragProgress = 0.0;
  bool _flashOn = false;
  int _notifCount = 0;

  static const List<String> _weekdaysAr = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _monthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final results = await Future.wait([
      LauncherService.getControlState(),
      LauncherService.getNotifications(),
    ]);
    if (!mounted) return;
    final state = results[0] as ControlState;
    final notifs = results[1] as List<AppNotificationItem>;
    setState(() {
      _flashOn = state.flashlightOn;
      _notifCount = notifs.length;
    });
  }

  @override
  void dispose() {
    _anim.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String _hourStr() {
    int h = _now.hour % 12;
    if (h == 0) h = 12;
    return h.toString().padLeft(2, '0');
  }

  String _minStr() => _now.minute.toString().padLeft(2, '0');
  String _periodStr() => _now.hour >= 12 ? 'م' : 'ص';
  String _dateStr() {
    final w = _weekdaysAr[(_now.weekday - 1) % 7];
    final mon = _monthsAr[(_now.month - 1) % 12];
    return '$w، ${_now.day} $mon';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.lock_rounded,
                    color: widget.theme.accent.withValues(alpha: 0.9), size: 18),
                const SizedBox(width: 6),
                const Text(
                  'انيمي ماتريال',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                if (widget.battery.level >= 0)
                  GlassBox(
                    blur: widget.blur * 0.5,
                    opacity: 0.16,
                    borderRadius: 14,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                        const SizedBox(width: 4),
                        Text(
                          '${widget.battery.level}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const Spacer(flex: 2),
            AnimatedBuilder(
              animation: _anim,
              builder: (context, _) => _buildClock(),
            ),
            const SizedBox(height: 18),
            if (_notifCount > 0)
              GestureDetector(
                onTap: () {
                  widget.onUnlock();
                  widget.onOpenNotifications();
                },
                child: GlassBox(
                  blur: widget.blur * 0.7,
                  opacity: 0.18,
                  borderRadius: 20,
                  borderColor: widget.theme.accent.withValues(alpha: 0.5),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.notifications_active_rounded,
                          color: widget.theme.accent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        '$_notifCount إشعار جديد — اضغط للعرض',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const Spacer(flex: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () async {
                    final on = await LauncherService.toggleFlashlight();
                    if (mounted) setState(() => _flashOn = on);
                  },
                  child: GlassBox(
                    shape: BoxShape.circle,
                    blur: widget.blur * 0.7,
                    opacity: _flashOn ? 0.34 : 0.18,
                    tintColor: _flashOn ? widget.theme.primary : Colors.white,
                    borderColor: _flashOn
                        ? widget.theme.accent
                        : Colors.white.withValues(alpha: 0.32),
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      _flashOn
                          ? Icons.flashlight_on_rounded
                          : Icons.flashlight_off_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    widget.onUnlock();
                    widget.onOpenNotifications();
                  },
                  child: GlassBox(
                    shape: BoxShape.circle,
                    blur: widget.blur * 0.7,
                    opacity: 0.18,
                    borderColor: Colors.white.withValues(alpha: 0.32),
                    padding: const EdgeInsets.all(14),
                    child: Icon(
                      Icons.notifications_rounded,
                      color: widget.theme.accent,
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _buildSlideToUnlock(),
          ],
        ),
      ),
    );
  }

  Widget _buildClock() {
    final pulse = 0.5 + 0.5 * sin(_anim.value * pi * 2);
    final glowShadow = [
      Shadow(
        color: widget.theme.primary.withValues(alpha: 0.45 + pulse * 0.25),
        blurRadius: 22 + pulse * 8,
      ),
    ];

    switch (widget.clockStyle) {
      case LockClockStyle.horizontal:
        return GlassBox(
          blur: widget.blur,
          opacity: 0.16,
          borderRadius: 30,
          borderColor: widget.theme.accent.withValues(alpha: 0.42),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_hourStr()}:${_minStr()}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 64,
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                      shadows: glowShadow,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      _periodStr(),
                      style: TextStyle(
                        color: widget.theme.accent,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _dateStr(),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );

      case LockClockStyle.orbit:
        return SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: _anim.value * pi * 2,
                child: Container(
                  width: 212,
                  height: 212,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.theme.primary.withValues(alpha: 0.65),
                      width: 2.5,
                    ),
                    gradient: SweepGradient(
                      colors: [
                        widget.theme.primary.withValues(alpha: 0.5),
                        Colors.transparent,
                        widget.theme.secondary.withValues(alpha: 0.5),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              GlassBox(
                shape: BoxShape.circle,
                blur: widget.blur,
                opacity: 0.18,
                borderColor: Colors.white.withValues(alpha: 0.36),
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${_hourStr()}:${_minStr()}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        shadows: glowShadow,
                      ),
                    ),
                    Text(
                      _periodStr(),
                      style: TextStyle(
                        color: widget.theme.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _dateStr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

      case LockClockStyle.vertical:
        return Column(
          children: [
            Text(
              _hourStr(),
              style: TextStyle(
                color: Colors.white,
                fontSize: 92,
                fontWeight: FontWeight.w900,
                height: 0.9,
                shadows: glowShadow,
              ),
            ),
            Text(
              _minStr(),
              style: TextStyle(
                color: widget.theme.accent,
                fontSize: 92,
                fontWeight: FontWeight.w900,
                height: 0.9,
                shadows: glowShadow,
              ),
            ),
            const SizedBox(height: 12),
            GlassBox(
              blur: widget.blur * 0.6,
              opacity: 0.15,
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Text(
                '${_dateStr()} • ${_periodStr()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildSlideToUnlock() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double maxTravel = max(120.0, constraints.maxWidth - 72.0);
        return GlassBox(
          blur: widget.blur,
          opacity: 0.18,
          borderRadius: 34,
          borderColor: Colors.white.withValues(alpha: 0.36),
          padding: const EdgeInsets.all(6),
          child: SizedBox(
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                AnimatedOpacity(
                  opacity: (1.0 - _dragProgress * 1.4).clamp(0.0, 1.0),
                  duration: const Duration(milliseconds: 100),
                  child: Text(
                    'اسحب لفتح الشاشة',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.88),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Positioned(
                  right: _dragProgress * maxTravel,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (d) {
                      setState(() {
                        _dragProgress =
                            (_dragProgress - d.delta.dx / maxTravel)
                                .clamp(0.0, 1.0);
                      });
                    },
                    onHorizontalDragEnd: (_) {
                      if (_dragProgress >= 0.72) {
                        widget.onUnlock();
                      } else {
                        setState(() => _dragProgress = 0.0);
                      }
                    },
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [widget.theme.primary, widget.theme.secondary],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: widget.theme.primary.withValues(alpha: 0.55),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
