import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/alarm_track.dart';
import 'screens/alarms_page.dart';
import 'screens/battery_guard_page.dart';
import 'screens/security_page.dart';
import 'screens/settings_page.dart';
import 'screens/smart_dashboard_page.dart';
import 'screens/sound_music_page.dart';
import 'screens/track_selector_modal.dart';
import 'services/battery_service.dart';
import 'services/clock_alarm_service.dart';
import 'services/preferences_service.dart';
import 'services/security_service.dart';
import 'theme/smart_charge_theme.dart';
import 'widgets/smart_sidebar_drawer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Modern transparent system bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: SmartChargeColors.bgBase,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await PreferencesService.instance.init();
  await SecurityService.instance.initialize();
  await BatteryService.instance.initialize();
  await ClockAlarmService.instance.initialize();

  runApp(const ChargeAlarmApp());
}

class ChargeAlarmApp extends StatelessWidget {
  const ChargeAlarmApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ChargeAlarm',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: SmartChargeColors.bgBase,
        colorScheme: const ColorScheme.dark(
          primary: SmartChargeColors.greenPrimary,
          secondary: SmartChargeColors.bluePrimary,
          surface: SmartChargeColors.cardFill,
        ),
      ),
      home: const AppShellScreen(),
    );
  }
}

class AppShellScreen extends StatefulWidget {
  const AppShellScreen({super.key});

  @override
  State<AppShellScreen> createState() => _AppShellScreenState();
}

class _AppShellScreenState extends State<AppShellScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final BatteryService _batteryService = BatteryService.instance;
  final ClockAlarmService _clockService = ClockAlarmService.instance;
  final TextEditingController _uriController = TextEditingController();

  static const MethodChannel _apkChannel = MethodChannel('com.chargealarm.app/apk_share');

  AppDestination _currentDestination = AppDestination.dashboard;

  String _selectedPlatform = BatteryService.defaultPlatform;
  String _selectedSongTitle = 'Crystal Chime Alert';
  String _selectedSongArtist = 'Built-in Tone';
  String? _selectedSongArtwork;
  int _targetPercentage = 80;
  bool _isProtectionActive = true;
  bool _isSharingApk = false;
  bool _isBatteryOptimizationIgnored = false;
  bool _isSpotifyInstalled = false;
  bool _isJioSaavnInstalled = false;
  bool _isYtMusicInstalled = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  @override
  void dispose() {
    _uriController.dispose();
    super.dispose();
  }

  String get _soundShortLabel {
    switch (_selectedPlatform) {
      case 'Spotify':
        return 'Spotify';
      case 'JioSaavn':
        return 'JioSaavn';
      case 'YouTube Music':
        return 'YT Music';
      case 'Default Ringtone/URL':
        return 'Chime';
      case 'Search Songs':
      default:
        final trimmed = _selectedSongTitle.trim();
        if (trimmed.isEmpty || trimmed.toLowerCase().contains('chime')) {
          return 'Chime';
        }
        return trimmed.length <= 10 ? trimmed : '${trimmed.substring(0, 9)}…';
    }
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final isIgnoring = await _batteryService.isIgnoringBatteryOptimizations();
    final isSpotify = await _batteryService.isAppInstalled('com.spotify.music');
    final isJioSaavn = await _batteryService.isAppInstalled('com.jiosaavn.android');
    final isYtMusic = await _batteryService.isAppInstalled('com.google.android.apps.youtube.music');

    if (!mounted) return;
    final storedPlatform =
        prefs.getString('music_platform') ?? BatteryService.defaultPlatform;
    final storedUri = prefs.getString('music_uri') ?? '';
    final storedMode = prefs.getString('alarm_trigger_mode');
    final resolvedMode = BatteryService.resolveTriggerMode(
      storedPlatform,
      storedUri,
      explicitMode: storedMode,
    );
    final sanitizedUri =
        resolvedMode == BatteryService.modeDefault ? '' : storedUri;

    setState(() {
      _selectedPlatform = storedPlatform;
      _uriController.text = sanitizedUri;
      _selectedSongTitle = prefs.getString('selected_song_title') ?? 'Crystal Chime Alert';
      _selectedSongArtist = prefs.getString('selected_song_artist') ?? 'Built-in Tone';
      _selectedSongArtwork = prefs.getString('selected_song_artwork');
      _targetPercentage = prefs.getInt('target_percentage') ?? 80;
      _isProtectionActive = prefs.getBool('alarm_protection_enabled') ?? true;
      _isBatteryOptimizationIgnored = isIgnoring;
      _isSpotifyInstalled = isSpotify;
      _isJioSaavnInstalled = isJioSaavn;
      _isYtMusicInstalled = isYtMusic;
    });

    await prefs.setString('alarm_trigger_mode', resolvedMode);
    if (storedUri != sanitizedUri) {
      await prefs.setString('music_uri', sanitizedUri);
    }

    _batteryService.setProtectionActive(_isProtectionActive);
  }

  Future<void> _savePreferences({bool showFeedback = true}) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmedUri = _uriController.text.trim();
    final resolvedMode = BatteryService.resolveTriggerMode(
      _selectedPlatform,
      trimmedUri,
    );
    final sanitizedUri =
        resolvedMode == BatteryService.modeDefault ? '' : trimmedUri;

    if (_uriController.text != sanitizedUri) {
      _uriController.text = sanitizedUri;
    }

    await prefs.setString('selected_song_title', _selectedSongTitle);
    await prefs.setString('selected_song_artist', _selectedSongArtist);
    if (_selectedSongArtwork != null) {
      await prefs.setString('selected_song_artwork', _selectedSongArtwork!);
    } else {
      await prefs.remove('selected_song_artwork');
    }

    await _batteryService.updateConfig(
      targetLevel: _targetPercentage,
      musicPlatform: _selectedPlatform,
      musicUri: sanitizedUri,
      triggerMode: resolvedMode,
    );

    if (mounted) {
      setState(() {});
    }

    if (showFeedback && mounted) {
      final modeLabel = resolvedMode == BatteryService.modeCustom
          ? 'Custom Trigger'
          : 'Default Alarm';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Saved: $_selectedPlatform ($modeLabel active)'),
          backgroundColor: SmartChargeColors.greenPrimary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _openDrawer() {
    _scaffoldKey.currentState?.openDrawer();
  }

  void _selectDestination(AppDestination destination) {
    Navigator.of(context).pop(); // close left sidebar drawer
    if (_currentDestination != destination) {
      setState(() => _currentDestination = destination);
    }
  }

  Future<void> _setProtectionActive(bool val) async {
    if (_isProtectionActive && !val) {
      final ok = await _verifyPinIfEnabled(actionDescription: 'disable charge protection');
      if (!ok) return;
    }
    if (!mounted) return;
    setState(() => _isProtectionActive = val);
    _batteryService.setProtectionActive(val);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          val
              ? 'Smart Charge Guard active ($_targetPercentage% target)'
              : 'Smart Charge Guard paused',
        ),
        backgroundColor: val ? SmartChargeColors.greenPrimary : const Color(0xFF28374E),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _onTargetPercentageChanged(int target) async {
    if (target == _targetPercentage) return;
    if (_isProtectionActive) {
      final ok = await _verifyPinIfEnabled(
        actionDescription: 'change the target charge threshold',
      );
      if (!ok) return;
    }
    if (!mounted) return;
    setState(() => _targetPercentage = target);
    await _savePreferences(showFeedback: false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Target charge threshold updated to $target%'),
          backgroundColor: SmartChargeColors.greenPrimary,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _onPlatformSelected(String platform) async {
    if (_batteryService.alarmTriggeredNotifier.value ||
        _clockService.firingAlarmNotifier.value != null) {
      _clockService.clearFiringAlarm();
      await _batteryService.stopAlarm();
    }

    final currentUri = _uriController.text.trim().toLowerCase();
    setState(() {
      _selectedPlatform = platform;
      if (platform == 'Spotify') {
        if (!currentUri.startsWith('spotify:') &&
            !currentUri.contains('open.spotify.com')) {
          _uriController.text = '';
        }
        _selectedSongTitle = 'Spotify Music Alarm';
        _selectedSongArtist = 'Opens Spotify & Plays Track';
        _selectedSongArtwork = null;
      } else if (platform == 'JioSaavn') {
        if (!currentUri.startsWith('jiosaavn:') &&
            !currentUri.contains('jiosaavn.com')) {
          _uriController.text = '';
        }
        _selectedSongTitle = 'JioSaavn Music Alarm';
        _selectedSongArtist = 'Opens JioSaavn & Plays Track';
        _selectedSongArtwork = null;
      } else if (platform == 'YouTube Music') {
        if (!currentUri.contains('youtube.com') &&
            !currentUri.contains('youtu.be')) {
          _uriController.text = '';
        }
        _selectedSongTitle = 'YouTube Music Alarm';
        _selectedSongArtist = 'Opens YouTube Music & Plays Track';
        _selectedSongArtwork = null;
      } else if (platform == 'Search Songs') {
        if (!BatteryService.isDirectStreamUrl(currentUri)) {
          _uriController.text = '';
          _selectedSongTitle = 'Crystal Chime Alert';
          _selectedSongArtist = 'Built-in Tone';
          _selectedSongArtwork = null;
        }
      } else if (platform == 'Default Ringtone/URL') {
        _uriController.text = '';
        _selectedSongTitle = 'Crystal Chime Alert';
        _selectedSongArtist = 'Loud Built-in Alarm Sound';
        _selectedSongArtwork = null;
      }
    });

    await _savePreferences(showFeedback: false);
  }

  void _openSongSelectorModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TrackSelectorModal(
        onTrackSelected: (AlarmTrack track) async {
          if (_batteryService.alarmTriggeredNotifier.value ||
              _clockService.firingAlarmNotifier.value != null) {
            _clockService.clearFiringAlarm();
            await _batteryService.stopAlarm();
          }
          setState(() {
            _selectedPlatform = track.source == 'fallback'
                ? BatteryService.defaultPlatform
                : 'Search Songs';
            _uriController.text = track.source == 'fallback' ? '' : track.previewUrl;
            _selectedSongTitle = track.title;
            _selectedSongArtist = track.artist;
            _selectedSongArtwork = track.albumArtUrl;
          });
          await _savePreferences(showFeedback: true);
        },
      ),
    );
  }

  Future<void> _requestBatteryOptimizationExemption() async {
    final ignored = await _batteryService.requestIgnoreBatteryOptimizations();
    if (!mounted) return;
    setState(() => _isBatteryOptimizationIgnored = ignored);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ignored
              ? 'Battery optimization already exempted!'
              : 'Battery optimization settings opened.',
        ),
        backgroundColor: SmartChargeColors.bluePrimary,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _testAlarm() async {
    await _savePreferences(showFeedback: false);
    final trimmedUri = _uriController.text.trim();
    final mode = BatteryService.resolveTriggerMode(_selectedPlatform, trimmedUri);
    await _batteryService.triggerMusicPlayback(
      _selectedPlatform,
      mode == BatteryService.modeDefault ? '' : trimmedUri,
      triggerMode: mode,
    );
    if (mounted) {
      final modeLabel = mode == BatteryService.modeCustom
          ? 'Custom Trigger'
          : 'Default Alarm';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Testing $_selectedPlatform ($modeLabel)…'),
          backgroundColor: SmartChargeColors.bluePrimary,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _stopAlarm() async {
    final ok = await _verifyPinIfEnabled(actionDescription: 'dismiss the alarm');
    if (!ok) return;
    _clockService.clearFiringAlarm();
    await _batteryService.stopAlarm();
  }

  /// Extracts the installed APK and shares it directly via WhatsApp / system share sheet.
  Future<void> _shareApkViaWhatsApp() async {
    setState(() => _isSharingApk = true);
    try {
      final String? apkPath = await _apkChannel.invokeMethod<String>('getApkPath');
      if (apkPath != null && apkPath.isNotEmpty && File(apkPath).existsSync()) {
        final xFile = XFile(
          apkPath,
          name: 'ChargeAlarm.apk',
          mimeType: 'application/vnd.android.package-archive',
        );
        await Share.shareXFiles(
          [xFile],
          text: 'Install ChargeAlarm: Smart Charge Alarm & 80% Battery Protection APK!',
          subject: 'ChargeAlarm APK File',
        );
      } else {
        await Share.share(
          'ChargeAlarm App: Smart Charge Alarm & 80% battery protection with Spotify, JioSaavn & Music alarms!',
          subject: 'ChargeAlarm Android App',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Share error: $e'),
            backgroundColor: SmartChargeColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSharingApk = false);
      }
    }
  }

  Future<bool> _verifyPinIfEnabled({required String actionDescription}) async {
    if (!SecurityService.instance.isPinLockEnabled) return true;

    final verified = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _PinVerifyDialog(actionDescription: actionDescription),
    );
    return verified ?? false;
  }

  Widget _buildActivePage() {
    switch (_currentDestination) {
      case AppDestination.dashboard:
        return SmartDashboardPage(
          key: const ValueKey('page_dashboard'),
          onMenuTap: _openDrawer,
          onOpenSettings: () => setState(() => _currentDestination = AppDestination.settings),
          onOpenSoundSelector: _openSongSelectorModal,
          onOpenAlarmsPage: () => setState(() => _currentDestination = AppDestination.alarms),
          onToggleChargeGuard: () => _setProtectionActive(!_isProtectionActive),
          onDisableBatterySaver: _requestBatteryOptimizationExemption,
          onTestAlarm: _testAlarm,
          onStopAlarm: _stopAlarm,
          isChargeGuardActive: _isProtectionActive,
          isBatteryOptimizationIgnored: _isBatteryOptimizationIgnored,
          targetPercentage: _targetPercentage,
          soundShortLabel: _soundShortLabel,
        );

      case AppDestination.batteryGuard:
        return BatteryGuardPage(
          key: const ValueKey('page_battery_guard'),
          onMenuTap: _openDrawer,
          onOpenSecurity: () => setState(() => _currentDestination = AppDestination.security),
          onDisableBatterySaver: _requestBatteryOptimizationExemption,
          onToggleProtection: _setProtectionActive,
          onTargetChanged: _onTargetPercentageChanged,
          onTestAlarm: _testAlarm,
          onStopAlarm: _stopAlarm,
          onShareApk: _shareApkViaWhatsApp,
          isProtectionActive: _isProtectionActive,
          isBatteryOptimizationIgnored: _isBatteryOptimizationIgnored,
          isSharingApk: _isSharingApk,
          targetPercentage: _targetPercentage,
        );

      case AppDestination.alarms:
        return AlarmsPage(
          key: const ValueKey('page_alarms'),
          onMenuTap: _openDrawer,
          soundLabel: _soundShortLabel,
          onOpenSoundSelector: () => setState(() => _currentDestination = AppDestination.soundMusic),
        );

      case AppDestination.soundMusic:
        return SoundMusicPage(
          key: const ValueKey('page_sound_music'),
          onMenuTap: _openDrawer,
          selectedPlatform: _selectedPlatform,
          selectedSongTitle: _selectedSongTitle,
          selectedSongArtist: _selectedSongArtist,
          selectedSongArtwork: _selectedSongArtwork,
          uriController: _uriController,
          isSpotifyInstalled: _isSpotifyInstalled,
          isJioSaavnInstalled: _isJioSaavnInstalled,
          isYtMusicInstalled: _isYtMusicInstalled,
          onPlatformSelected: _onPlatformSelected,
          onOpenSongCatalog: _openSongSelectorModal,
          onSavePreferences: _savePreferences,
          onApplyPreset: (uri, title, artist) {
            setState(() {
              _uriController.text = uri;
              _selectedSongTitle = title;
              _selectedSongArtist = artist;
            });
            _savePreferences(showFeedback: true);
          },
          onTestAlarm: _testAlarm,
        );

      case AppDestination.security:
        return SecurityPage(
          key: const ValueKey('page_security'),
          onMenuTap: _openDrawer,
          onSecurityChanged: () {
            if (mounted) setState(() {});
          },
        );

      case AppDestination.settings:
        return SettingsPage(
          key: const ValueKey('page_settings'),
          onMenuTap: _openDrawer,
          targetPercentage: _targetPercentage,
          onTargetChanged: _onTargetPercentageChanged,
          onDisableBatterySaver: _requestBatteryOptimizationExemption,
          onShareApk: _shareApkViaWhatsApp,
          isSharingApk: _isSharingApk,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _currentDestination == AppDestination.dashboard,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
          Navigator.of(context).pop();
          return;
        }
        if (_currentDestination != AppDestination.dashboard) {
          setState(() => _currentDestination = AppDestination.dashboard);
        }
      },
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _batteryService.batteryLevelNotifier,
          _batteryService.isChargingNotifier,
          _clockService,
        ]),
        builder: (context, _) {
          final primaryAlarm = _clockService.primaryAlarm;
          final alarmSummary =
              '${primaryAlarm.formattedTime(use24Hour: _clockService.use24HourFormat)} · ${primaryAlarm.enabled ? 'Active' : 'Off'}';

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: SmartChargeColors.bgBase,
            drawerScrimColor: Colors.black.withOpacity(0.58),
            drawer: SmartSidebarDrawer(
              currentDestination: _currentDestination,
              onSelectDestination: _selectDestination,
              batteryLevel: _batteryService.batteryLevel,
              isCharging: _batteryService.isCharging,
              isChargeGuardActive: _isProtectionActive,
              targetPercentage: _targetPercentage,
              alarmSummary: alarmSummary,
              isAlarmEnabled: primaryAlarm.enabled,
              soundLabel: _soundShortLabel,
              isPinLocked: SecurityService.instance.isPinLockEnabled,
              isSharingApk: _isSharingApk,
              onShareApk: _shareApkViaWhatsApp,
            ),
            body: SmartChargeBackground(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _buildActivePage(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PinVerifyDialog extends StatefulWidget {
  final String actionDescription;

  const _PinVerifyDialog({required this.actionDescription});

  @override
  State<_PinVerifyDialog> createState() => _PinVerifyDialogState();
}

class _PinVerifyDialogState extends State<_PinVerifyDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ok = await SecurityService.instance.verifyPin(_controller.text.trim());
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _errorText = 'Incorrect PIN. Access denied.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0E1726),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Row(
        children: [
          Icon(Icons.shield_rounded, color: SmartChargeColors.greenGlow),
          SizedBox(width: 10),
          Text('Enter Security PIN', style: TextStyle(color: Colors.white, fontSize: 17)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Anti-tamper protection is active. Enter your 4-digit PIN to ${widget.actionDescription}.',
            style: const TextStyle(color: SmartChargeColors.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            maxLength: 4,
            obscureText: true,
            textAlign: TextAlign.center,
            onChanged: (_) {
              if (_errorText != null) setState(() => _errorText = null);
            },
            onSubmitted: (_) => _submit(),
            style: const TextStyle(color: Colors.white, letterSpacing: 8, fontSize: 20),
            decoration: InputDecoration(
              hintText: '••••',
              counterText: '',
              errorText: _errorText,
              filled: true,
              fillColor: const Color(0xFF070D19),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('CANCEL', style: TextStyle(color: Colors.white60)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: SmartChargeColors.greenPrimary,
            foregroundColor: const Color(0xFF041A10),
          ),
          onPressed: _submit,
          child: const Text('VERIFY', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
