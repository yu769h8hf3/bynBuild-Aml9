import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_info.dart';
import '../services/launcher_service.dart';
import '../widgets/animated_background.dart';
import '../widgets/anime_theme.dart';
import '../widgets/control_center_shade.dart';
import '../widgets/glass_app_icon.dart';
import '../widgets/glass_box.dart';
import '../widgets/lock_screen_overlay.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  static const String _kThemeKey = 'anime_theme_id';
  static const String _kWallpaperKey = 'anime_wallpaper_idx';
  static const String _kLockClockKey = 'lock_clock_idx';
  static const String _kLockOnStartKey = 'lock_on_start';
  static const String _kBlurKey = 'glass_blur';
  static const String _kParticlesKey = 'show_particles';
  static const String _kIconStyleKey = 'icon_style';
  static const String _kIconTintKey = 'icon_tint_mode';
  static const String _kHomePinsKey = 'home_pinned_pkgs';
  static const String _kDockPinsKey = 'dock_pinned_pkgs';

  late final AnimationController _drawerController;
  late final Animation<double> _drawerFade;
  late final Animation<Offset> _drawerSlide;

  late final AnimationController _shadeController;
  late final Animation<double> _shadeFade;
  late final Animation<Offset> _shadeSlide;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  Timer? _clockTimer;
  Timer? _batteryTimer;
  DateTime _now = DateTime.now();
  BatteryInfo _battery = const BatteryInfo(level: -1, isCharging: false);

  List<AppInfo> _allApps = [];
  List<String> _homePins = [];
  List<String> _dockPins = [];

  bool _loading = true;
  bool _isDefaultLauncher = true;
  bool _drawerOpen = false;
  bool _shadeOpen = false;
  bool _locked = false;
  bool _lockOnStart = false;
  int _shadeTab = 1;
  bool _sortAscending = true;
  String _searchQuery = '';
  String? _errorMsg;

  AnimeTheme _theme = AnimeTheme.presets.first;
  AnimeWallpaper _wallpaper = AnimeWallpaper.sakuraNight;
  LockClockStyle _lockClockStyle = LockClockStyle.vertical;
  double _blur = 18.0;
  bool _showParticles = true;
  GlassIconStyle _iconStyle = GlassIconStyle.rounded;
  IconTintMode _iconTintMode = IconTintMode.glassTint;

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
    WidgetsBinding.instance.addObserver(this);

    _drawerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _drawerFade = CurvedAnimation(
      parent: _drawerController,
      curve: Curves.easeOutCubic,
    );
    _drawerSlide = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _drawerController, curve: Curves.easeOutCubic),
    );

    _shadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _shadeFade = CurvedAnimation(
      parent: _shadeController,
      curve: Curves.easeOutCubic,
    );
    _shadeSlide = Tween<Offset>(
      begin: const Offset(0, -0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _shadeController, curve: Curves.easeOutCubic),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
    _batteryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _refreshBattery();
    });

    _bootstrap();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();
    _batteryTimer?.cancel();
    _drawerController.dispose();
    _shadeController.dispose();
    _pulseController.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkDefaultLauncher();
      _refreshBattery();
      _loadApps(silent: true);
    }
  }

  Future<void> _bootstrap() async {
    await _loadPrefs();
    await Future.wait([
      _loadApps(),
      _checkDefaultLauncher(),
      _refreshBattery(),
    ]);
  }

  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeId = prefs.getString(_kThemeKey);
      final wpIdx = prefs.getInt(_kWallpaperKey);
      final clockIdx = prefs.getInt(_kLockClockKey);
      final lockOnStart = prefs.getBool(_kLockOnStartKey);
      final blur = prefs.getDouble(_kBlurKey);
      final particles = prefs.getBool(_kParticlesKey);
      final styleIdx = prefs.getInt(_kIconStyleKey);
      final tintIdx = prefs.getInt(_kIconTintKey);
      final homePins = prefs.getStringList(_kHomePinsKey);
      final dockPins = prefs.getStringList(_kDockPinsKey);

      if (!mounted) return;
      setState(() {
        _theme = AnimeTheme.byId(themeId);
        if (wpIdx != null && wpIdx >= 0 && wpIdx < AnimeWallpaper.values.length) {
          _wallpaper = AnimeWallpaper.values[wpIdx];
        }
        if (clockIdx != null &&
            clockIdx >= 0 &&
            clockIdx < LockClockStyle.values.length) {
          _lockClockStyle = LockClockStyle.values[clockIdx];
        }
        if (lockOnStart != null) {
          _lockOnStart = lockOnStart;
          _locked = lockOnStart;
        }
        if (blur != null) _blur = blur.clamp(6.0, 28.0);
        if (particles != null) _showParticles = particles;
        if (styleIdx != null &&
            styleIdx >= 0 &&
            styleIdx < GlassIconStyle.values.length) {
          _iconStyle = GlassIconStyle.values[styleIdx];
        }
        if (tintIdx != null &&
            tintIdx >= 0 &&
            tintIdx < IconTintMode.values.length) {
          _iconTintMode = IconTintMode.values[tintIdx];
        }
        _homePins = homePins ?? [];
        _dockPins = dockPins ?? [];
      });
    } catch (_) {}
  }

  Future<void> _savePrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kThemeKey, _theme.id);
      await prefs.setInt(_kWallpaperKey, _wallpaper.index);
      await prefs.setInt(_kLockClockKey, _lockClockStyle.index);
      await prefs.setBool(_kLockOnStartKey, _lockOnStart);
      await prefs.setDouble(_kBlurKey, _blur);
      await prefs.setBool(_kParticlesKey, _showParticles);
      await prefs.setInt(_kIconStyleKey, _iconStyle.index);
      await prefs.setInt(_kIconTintKey, _iconTintMode.index);
      await prefs.setStringList(_kHomePinsKey, _homePins);
      await prefs.setStringList(_kDockPinsKey, _dockPins);
    } catch (_) {}
  }

  Future<void> _checkDefaultLauncher() async {
    final isDef = await LauncherService.isDefaultLauncher();
    if (mounted) setState(() => _isDefaultLauncher = isDef);
  }

  Future<void> _refreshBattery() async {
    final info = await LauncherService.getBatteryInfo();
    if (mounted) setState(() => _battery = info);
  }

  Future<void> _loadApps({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() {
        _loading = true;
        _errorMsg = null;
      });
    }

    try {
      final apps = await LauncherService.getInstalledApps();
      if (!mounted) return;

      final availablePkgs = apps.map((a) => a.packageName).toSet();
      List<String> nextDock =
          _dockPins.where(availablePkgs.contains).toList();
      List<String> nextHome =
          _homePins.where(availablePkgs.contains).toList();

      if (nextDock.isEmpty && apps.isNotEmpty) {
        nextDock = apps.take(4).map((a) => a.packageName).toList();
      }
      if (nextHome.isEmpty && apps.isNotEmpty) {
        nextHome = apps
            .where((a) => !nextDock.contains(a.packageName))
            .take(8)
            .map((a) => a.packageName)
            .toList();
      }

      setState(() {
        _allApps = apps;
        _dockPins = nextDock;
        _homePins = nextHome;
        _loading = false;
        _errorMsg = apps.isEmpty ? 'لم يتم العثور على تطبيقات مثبتة' : null;
      });
      await _savePrefs();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMsg = 'تعذر تحميل التطبيقات، اسحب أو اضغط إعادة المحاولة';
      });
    }
  }

  void _openDrawer({bool focusSearch = false}) {
    if (_shadeOpen) _closeShade();
    if (!_drawerOpen) {
      setState(() => _drawerOpen = true);
      _drawerController.forward();
    }
    if (focusSearch) {
      Future.delayed(const Duration(milliseconds: 180), () {
        if (mounted && _drawerOpen) _searchFocus.requestFocus();
      });
    }
  }

  void _closeDrawer() {
    if (_drawerOpen) {
      _searchFocus.unfocus();
      _drawerController.reverse().then((_) {
        if (mounted) {
          setState(() {
            _drawerOpen = false;
            _searchController.clear();
            _searchQuery = '';
          });
        }
      });
    }
  }

  void _openShade({int tab = 1}) {
    if (_drawerOpen) _closeDrawer();
    setState(() {
      _shadeTab = tab;
      _shadeOpen = true;
    });
    _shadeController.forward(from: 0.0);
  }

  void _closeShade() {
    if (_shadeOpen) {
      _shadeController.reverse().then((_) {
        if (mounted) setState(() => _shadeOpen = false);
      });
    }
  }

  Future<void> _launch(AppInfo app) async {
    final ok = await LauncherService.launchApp(app.packageName);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF1F1633),
          behavior: SnackBarBehavior.floating,
          content: Text('تعذر فتح ${app.name}'),
        ),
      );
    }
  }

  List<AppInfo> get _homeApps {
    final map = {for (final a in _allApps) a.packageName: a};
    return _homePins.map((p) => map[p]).whereType<AppInfo>().toList();
  }

  List<AppInfo> get _dockApps {
    final map = {for (final a in _allApps) a.packageName: a};
    return _dockPins.map((p) => map[p]).whereType<AppInfo>().take(4).toList();
  }

  List<AppInfo> get _filteredApps {
    final q = _searchQuery.trim().toLowerCase();
    final list = q.isEmpty
        ? List<AppInfo>.from(_allApps)
        : _allApps
            .where((a) =>
                a.name.toLowerCase().contains(q) ||
                a.packageName.toLowerCase().contains(q))
            .toList();
    list.sort((a, b) {
      final cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
      return _sortAscending ? cmp : -cmp;
    });
    return list;
  }

  void _toggleHomePin(AppInfo app) {
    setState(() {
      if (_homePins.contains(app.packageName)) {
        _homePins.remove(app.packageName);
      } else {
        if (_homePins.length >= 16) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              behavior: SnackBarBehavior.floating,
              content: Text('الحد الأقصى على الشاشة الرئيسية 16 تطبيقًا'),
            ),
          );
          return;
        }
        _homePins.add(app.packageName);
      }
    });
    _savePrefs();
  }

  void _toggleDockPin(AppInfo app) {
    setState(() {
      if (_dockPins.contains(app.packageName)) {
        _dockPins.remove(app.packageName);
      } else {
        if (_dockPins.length >= 4) {
          _dockPins.removeAt(0);
        }
        _dockPins.add(app.packageName);
      }
    });
    _savePrefs();
  }

  void _showAppActions(AppInfo app) {
    final isOnHome = _homePins.contains(app.packageName);
    final isOnDock = _dockPins.contains(app.packageName);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: GlassBox(
            blur: _blur + 4,
            opacity: 0.22,
            borderRadius: 28,
            tintColor: _theme.bgColors.first,
            borderColor: _theme.primary.withValues(alpha: 0.45),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 8),
                    if (app.iconBytes != null)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          app.iconBytes!,
                          width: 44,
                          height: 44,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Icon(Icons.apps_rounded, color: _theme.accent, size: 38),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            app.packageName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _sheetAction(
                  icon: Icons.open_in_new_rounded,
                  label: 'فتح التطبيق',
                  onTap: () {
                    Navigator.pop(ctx);
                    _launch(app);
                  },
                ),
                _sheetAction(
                  icon: isOnHome
                      ? Icons.remove_circle_outline_rounded
                      : Icons.push_pin_rounded,
                  label: isOnHome
                      ? 'إزالة من الشاشة الرئيسية'
                      : 'تثبيت على الشاشة الرئيسية',
                  onTap: () {
                    Navigator.pop(ctx);
                    _toggleHomePin(app);
                  },
                ),
                _sheetAction(
                  icon: isOnDock
                      ? Icons.dock_rounded
                      : Icons.add_to_home_screen_rounded,
                  label: isOnDock
                      ? 'إزالة من الشريط السفلي'
                      : 'تثبيت في الشريط السفلي',
                  onTap: () {
                    Navigator.pop(ctx);
                    _toggleDockPin(app);
                  },
                ),
                _sheetAction(
                  icon: Icons.info_outline_rounded,
                  label: 'معلومات التطبيق',
                  onTap: () {
                    Navigator.pop(ctx);
                    LauncherService.openAppInfo(app.packageName);
                  },
                ),
                _sheetAction(
                  icon: Icons.delete_outline_rounded,
                  label: 'إلغاء التثبيت',
                  color: const Color(0xFFFF7A90),
                  onTap: () {
                    Navigator.pop(ctx);
                    LauncherService.uninstallApp(app.packageName);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sheetAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final c = color ?? Colors.white.withValues(alpha: 0.92);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: c, size: 22),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: c,
                fontSize: 14.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.92,
              expand: false,
              builder: (_, scrollCtrl) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 16),
                  child: GlassBox(
                    blur: _blur + 6,
                    opacity: 0.24,
                    borderRadius: 30,
                    tintColor: _theme.bgColors.first,
                    borderColor: _theme.primary.withValues(alpha: 0.42),
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                    child: SingleChildScrollView(
                      controller: scrollCtrl,
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.auto_awesome_rounded,
                                  color: _theme.accent, size: 22),
                              const SizedBox(width: 10),
                              const Text(
                                'تخصيص انيمي ماتريال',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _sectionTitle('خلفيات أنيمي حية (متحركة)'),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 68,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: AnimeWallpaper.values.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) {
                                final wp = AnimeWallpaper.values[i];
                                final selected = wp == _wallpaper;
                                return GestureDetector(
                                  onTap: () {
                                    setState(() => _wallpaper = wp);
                                    setModalState(() {});
                                    _savePrefs();
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    width: 102,
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: wp.previewColors,
                                      ),
                                      border: Border.all(
                                        color: selected
                                            ? Colors.white
                                            : Colors.white
                                                .withValues(alpha: 0.22),
                                        width: selected ? 2.2 : 1.0,
                                      ),
                                    ),
                                    child: Align(
                                      alignment: Alignment.bottomRight,
                                      child: Text(
                                        wp.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w700,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black87,
                                              blurRadius: 6,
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
                          const SizedBox(height: 14),
                          _sectionTitle('ساعة شاشة القفل المتحركة'),
                          const SizedBox(height: 8),
                          Row(
                            children: LockClockStyle.values.map((st) {
                              final selected = st == _lockClockStyle;
                              return Expanded(
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() => _lockClockStyle = st);
                                      setModalState(() {});
                                      _savePrefs();
                                    },
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 9),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        color: selected
                                            ? _theme.primary
                                                .withValues(alpha: 0.44)
                                            : Colors.white
                                                .withValues(alpha: 0.1),
                                        border: Border.all(
                                          color: selected
                                              ? _theme.accent
                                              : Colors.white
                                                  .withValues(alpha: 0.2),
                                        ),
                                      ),
                                      child: Text(
                                        st.label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'إظهار شاشة القفل عند تشغيل التطبيق',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 13),
                            ),
                            activeColor: _theme.primary,
                            value: _lockOnStart,
                            onChanged: (v) {
                              setState(() => _lockOnStart = v);
                              setModalState(() {});
                              _savePrefs();
                            },
                          ),
                          const SizedBox(height: 8),
                          _sectionTitle('المظهر اللوني'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: AnimeTheme.presets.map((t) {
                              final selected = t.id == _theme.id;
                              return GestureDetector(
                                onTap: () {
                                  setState(() => _theme = t);
                                  setModalState(() {});
                                  _savePrefs();
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 220),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    gradient: LinearGradient(
                                      colors: selected
                                          ? [t.primary, t.secondary]
                                          : [
                                              Colors.white
                                                  .withValues(alpha: 0.12),
                                              Colors.white
                                                  .withValues(alpha: 0.06),
                                            ],
                                    ),
                                    border: Border.all(
                                      color: selected
                                          ? Colors.white.withValues(alpha: 0.7)
                                          : Colors.white.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Text(
                                    t.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          _sectionTitle('شكل الأيقونات'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _styleChip(
                                label: 'مربع',
                                value: GlassIconStyle.rounded,
                                setModalState: setModalState,
                              ),
                              const SizedBox(width: 6),
                              _styleChip(
                                label: 'دائري',
                                value: GlassIconStyle.circle,
                                setModalState: setModalState,
                              ),
                              const SizedBox(width: 6),
                              _styleChip(
                                label: 'ناعم',
                                value: GlassIconStyle.capsule,
                                setModalState: setModalState,
                              ),
                              const SizedBox(width: 6),
                              _styleChip(
                                label: 'عائم',
                                value: GlassIconStyle.floating,
                                setModalState: setModalState,
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _sectionTitle('نمط أيقونات Glassify'),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _tintChip(
                                label: 'أصلي',
                                value: IconTintMode.original,
                                setModalState: setModalState,
                              ),
                              const SizedBox(width: 8),
                              _tintChip(
                                label: 'جلاسيفاي',
                                value: IconTintMode.glassTint,
                                setModalState: setModalState,
                              ),
                              const SizedBox(width: 8),
                              _tintChip(
                                label: 'نيون جلاس',
                                value: IconTintMode.neonGlow,
                                setModalState: setModalState,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _sectionTitle('قوة تأثير الزجاج'),
                              const Spacer(),
                              Text(
                                '${_blur.round()}',
                                style: TextStyle(
                                  color: _theme.accent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _blur,
                            min: 6,
                            max: 28,
                            activeColor: _theme.primary,
                            inactiveColor: Colors.white.withValues(alpha: 0.2),
                            onChanged: (v) {
                              setState(() => _blur = v);
                              setModalState(() {});
                            },
                            onChangeEnd: (_) => _savePrefs(),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'جزيئات وبتلات متحركة',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 13.5),
                            ),
                            activeColor: _theme.primary,
                            value: _showParticles,
                            onChanged: (v) {
                              setState(() => _showParticles = v);
                              setModalState(() {});
                              _savePrefs();
                            },
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _glassButton(
                                  icon: Icons.lock_outline_rounded,
                                  label: 'عرض شاشة القفل',
                                  primary: true,
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    setState(() => _locked = true);
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _glassButton(
                                  icon: Icons.home_rounded,
                                  label: 'واجهة افتراضية',
                                  primary: false,
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    LauncherService.openDefaultLauncherSettings();
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: Colors.white.withValues(alpha: 0.85),
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _styleChip({
    required String label,
    required GlassIconStyle value,
    required StateSetter setModalState,
  }) {
    final selected = _iconStyle == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _iconStyle = value);
          setModalState(() {});
          _savePrefs();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? _theme.primary.withValues(alpha: 0.42)
                : Colors.white.withValues(alpha: 0.1),
            border: Border.all(
              color: selected
                  ? _theme.accent.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _tintChip({
    required String label,
    required IconTintMode value,
    required StateSetter setModalState,
  }) {
    final selected = _iconTintMode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _iconTintMode = value);
          setModalState(() {});
          _savePrefs();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: selected
                ? _theme.secondary.withValues(alpha: 0.44)
                : Colors.white.withValues(alpha: 0.1),
            border: Border.all(
              color: selected
                  ? _theme.accent.withValues(alpha: 0.85)
                  : Colors.white.withValues(alpha: 0.2),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _glassButton({
    required IconData icon,
    required String label,
    required bool primary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: primary
              ? LinearGradient(colors: [_theme.primary, _theme.secondary])
              : null,
          color: primary ? null : Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: Colors.white.withValues(alpha: primary ? 0.45 : 0.22),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formattedTime() {
    int h = _now.hour;
    final m = _now.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'م' : 'ص';
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$m $period';
  }

  String _formattedDate() {
    final w = _weekdaysAr[(_now.weekday - 1) % 7];
    final mon = _monthsAr[(_now.month - 1) % 12];
    return '$w، ${_now.day} $mon';
  }

  @override
  Widget build(BuildContext context) {
    final bool overlayOpen = _drawerOpen || _shadeOpen || _locked;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_locked) return;
        if (_shadeOpen) {
          _closeShade();
        } else if (_drawerOpen) {
          _closeDrawer();
        }
      },
      child: Scaffold(
        backgroundColor: _theme.bgColors.first,
        body: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedAnimeBackground(
              theme: _theme,
              wallpaper: _wallpaper,
              showParticles: _showParticles,
            ),
            SafeArea(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onVerticalDragEnd: (details) {
                  final v = details.primaryVelocity ?? 0;
                  if (!overlayOpen && v < -300) {
                    _openDrawer();
                  } else if (!overlayOpen && v > 320) {
                    _openShade(tab: 1);
                  } else if (_drawerOpen && v > 350) {
                    _closeDrawer();
                  }
                },
                child: AnimatedOpacity(
                  opacity: overlayOpen ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 240),
                  child: IgnorePointer(
                    ignoring: overlayOpen,
                    child: _buildHomeContent(),
                  ),
                ),
              ),
            ),
            if (_drawerOpen && !_locked)
              SafeArea(
                child: FadeTransition(
                  opacity: _drawerFade,
                  child: SlideTransition(
                    position: _drawerSlide,
                    child: _buildAppDrawer(),
                  ),
                ),
              ),
            if (_shadeOpen && !_locked)
              SafeArea(
                child: FadeTransition(
                  opacity: _shadeFade,
                  child: SlideTransition(
                    position: _shadeSlide,
                    child: ControlCenterShade(
                      theme: _theme,
                      blur: _blur,
                      battery: _battery,
                      initialTab: _shadeTab,
                      onClose: _closeShade,
                    ),
                  ),
                ),
              ),
            if (_locked)
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: LockScreenOverlay(
                  key: const ValueKey('lock_overlay'),
                  theme: _theme,
                  blur: _blur,
                  battery: _battery,
                  clockStyle: _lockClockStyle,
                  onUnlock: () => setState(() => _locked = false),
                  onOpenNotifications: () => _openShade(tab: 0),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    final homeApps = _homeApps;
    final dockApps = _dockApps;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          _buildTopBar(),
          const SizedBox(height: 14),
          _buildClockWidget(),
          if (!_isDefaultLauncher) ...[
            const SizedBox(height: 12),
            _buildDefaultLauncherBanner(),
          ],
          const SizedBox(height: 14),
          _buildSearchPill(),
          const SizedBox(height: 16),
          Expanded(
            child: _loading
                ? Center(
                    child: CircularProgressIndicator(
                      color: _theme.primary,
                      strokeWidth: 2.5,
                    ),
                  )
                : _errorMsg != null
                    ? _buildEmptyState()
                    : _buildHomeGrid(homeApps),
          ),
          const SizedBox(height: 10),
          _buildSwipeHint(),
          const SizedBox(height: 8),
          _buildGlassDock(dockApps),
          const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        GlassBox(
          blur: _blur * 0.7,
          opacity: 0.16,
          borderRadius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: _theme.accent,
                size: 15,
              ),
              const SizedBox(width: 6),
              const Text(
                'انيمي ماتريال',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => setState(() => _locked = true),
          child: GlassBox(
            shape: BoxShape.circle,
            blur: _blur * 0.7,
            opacity: 0.18,
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.lock_outline_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => _openShade(tab: 0),
          child: GlassBox(
            shape: BoxShape.circle,
            blur: _blur * 0.7,
            opacity: 0.18,
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.notifications_rounded,
              color: _theme.accent,
              size: 17,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: () => _openShade(tab: 1),
          child: GlassBox(
            shape: BoxShape.circle,
            blur: _blur * 0.7,
            opacity: 0.18,
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.tune_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: _showSettingsSheet,
          child: GlassBox(
            shape: BoxShape.circle,
            blur: _blur * 0.7,
            opacity: 0.18,
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.palette_outlined,
              color: Colors.white,
              size: 17,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildClockWidget() {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (context, child) {
        final glow = 0.16 + (_pulseAnim.value * 0.14);
        return GlassBox(
          blur: _blur,
          opacity: 0.15,
          borderRadius: 28,
          borderColor:
              Colors.white.withValues(alpha: 0.30 + _pulseAnim.value * 0.12),
          shadows: [
            BoxShadow(
              color: _theme.primary.withValues(alpha: glow),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: child!,
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _formattedTime(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _formattedDate(),
                  style: TextStyle(
                    color: _theme.accent.withValues(alpha: 0.95),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _openShade(tab: 1),
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_theme.primary, _theme.secondary],
                ),
                boxShadow: [
                  BoxShadow(
                    color: _theme.primary.withValues(alpha: 0.45),
                    blurRadius: 16,
                  ),
                ],
              ),
              child: const Icon(
                Icons.blur_on_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefaultLauncherBanner() {
    return GestureDetector(
      onTap: LauncherService.openDefaultLauncherSettings,
      child: GlassBox(
        blur: _blur * 0.8,
        opacity: 0.2,
        borderRadius: 18,
        tintColor: _theme.primary,
        borderColor: _theme.accent.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.home_outlined, color: _theme.accent, size: 20),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'اضغط لتعيين انيمي ماتريال كواجهة رئيسية للهاتف',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchPill() {
    return GestureDetector(
      onTap: () => _openDrawer(focusSearch: true),
      child: GlassBox(
        blur: _blur,
        opacity: 0.14,
        borderRadius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.search_rounded, color: _theme.accent, size: 20),
            const SizedBox(width: 10),
            Text(
              'ابحث في تطبيقاتك (${_allApps.length})',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeGrid(List<AppInfo> apps) {
    if (apps.isEmpty) {
      return Center(
        child: GlassBox(
          blur: _blur,
          opacity: 0.12,
          borderRadius: 24,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: const Text(
            'اضغط مطولًا على أي تطبيق من القائمة لتثبيته هنا',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 13.5),
          ),
        ),
      );
    }

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 10,
        childAspectRatio: 0.80,
      ),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        return TweenAnimationBuilder<double>(
          key: ValueKey('home_${app.packageName}'),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 260 + (index * 35).clamp(0, 320)),
          curve: Curves.easeOutBack,
          builder: (context, value, child) {
            return Transform.scale(
              scale: 0.82 + (0.18 * value),
              child: Opacity(opacity: value.clamp(0.0, 1.0), child: child),
            );
          },
          child: GlassAppIcon(
            app: app,
            theme: _theme,
            style: _iconStyle,
            tintMode: _iconTintMode,
            blur: _blur,
            onTap: () => _launch(app),
            onLongPress: () => _showAppActions(app),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: GlassBox(
        blur: _blur,
        opacity: 0.16,
        borderRadius: 24,
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.apps_outage_rounded, color: _theme.accent, size: 38),
            const SizedBox(height: 10),
            Text(
              _errorMsg ?? 'لا توجد بيانات',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 14),
            _glassButton(
              icon: Icons.refresh_rounded,
              label: 'إعادة التحميل',
              primary: true,
              onTap: _loadApps,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwipeHint() {
    return GestureDetector(
      onTap: () => _openDrawer(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _pulseAnim,
            builder: (context, _) {
              return Transform.translate(
                offset: Offset(0, -3.0 * _pulseAnim.value),
                child: Icon(
                  Icons.keyboard_arrow_up_rounded,
                  color: Colors.white.withValues(alpha: 0.72),
                  size: 22,
                ),
              );
            },
          ),
          Text(
            'اسحب للأعلى للتطبيقات • للأسفل للتحكم والإشعارات',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.65),
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassDock(List<AppInfo> dockApps) {
    return GlassBox(
      blur: _blur + 2,
      opacity: 0.20,
      borderRadius: 30,
      borderColor: Colors.white.withValues(alpha: 0.34),
      shadows: [
        BoxShadow(
          color: _theme.primary.withValues(alpha: 0.24),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ...dockApps.take(2).map(
                (app) => GlassAppIcon(
                  app: app,
                  theme: _theme,
                  style: _iconStyle,
                  tintMode: _iconTintMode,
                  blur: _blur,
                  iconSize: 52,
                  showLabel: false,
                  onTap: () => _launch(app),
                  onLongPress: () => _showAppActions(app),
                ),
              ),
          GestureDetector(
            onTap: () => _openDrawer(),
            child: AnimatedBuilder(
              animation: _pulseAnim,
              builder: (context, child) {
                return Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_theme.primary, _theme.secondary],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _theme.primary.withValues(
                          alpha: 0.36 + _pulseAnim.value * 0.22,
                        ),
                        blurRadius: 16 + _pulseAnim.value * 6,
                      ),
                    ],
                  ),
                  child: child,
                );
              },
              child: const Icon(
                Icons.grid_view_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
          ...dockApps.skip(2).take(2).map(
                (app) => GlassAppIcon(
                  app: app,
                  theme: _theme,
                  style: _iconStyle,
                  tintMode: _iconTintMode,
                  blur: _blur,
                  iconSize: 52,
                  showLabel: false,
                  onTap: () => _launch(app),
                  onLongPress: () => _showAppActions(app),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildAppDrawer() {
    final apps = _filteredApps;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: GlassBox(
        blur: _blur + 6,
        opacity: 0.18,
        borderRadius: 30,
        tintColor: _theme.bgColors.first,
        borderColor: Colors.white.withValues(alpha: 0.26),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
        child: Column(
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: _closeDrawer,
                  child: GlassBox(
                    shape: BoxShape.circle,
                    blur: _blur * 0.5,
                    opacity: 0.18,
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'كل التطبيقات',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'ترتيب',
                  onPressed: () {
                    setState(() => _sortAscending = !_sortAscending);
                  },
                  icon: Icon(
                    Icons.sort_by_alpha_rounded,
                    color: _theme.accent,
                    size: 21,
                  ),
                ),
                IconButton(
                  tooltip: 'تحديث',
                  onPressed: () => _loadApps(),
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            GlassBox(
              blur: _blur * 0.6,
              opacity: 0.15,
              borderRadius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                onChanged: (v) => setState(() => _searchQuery = v),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                cursorColor: _theme.primary,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: 'ابحث باسم التطبيق...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.55),
                    fontSize: 13.5,
                  ),
                  icon: Icon(
                    Icons.search_rounded,
                    color: _theme.accent,
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Colors.white70,
                            size: 18,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: apps.isEmpty
                  ? Center(
                      child: Text(
                        _searchQuery.isEmpty
                            ? 'لا توجد تطبيقات متاحة'
                            : 'لا توجد نتائج لـ "$_searchQuery"',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 14,
                        ),
                      ),
                    )
                  : GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 8,
                        childAspectRatio: 0.78,
                      ),
                      itemCount: apps.length,
                      itemBuilder: (context, index) {
                        final app = apps[index];
                        return GlassAppIcon(
                          key: ValueKey('drawer_${app.packageName}'),
                          app: app,
                          theme: _theme,
                          style: _iconStyle,
                          tintMode: _iconTintMode,
                          blur: _blur,
                          onTap: () => _launch(app),
                          onLongPress: () => _showAppActions(app),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
