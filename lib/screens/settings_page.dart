import 'package:flutter/material.dart';
import '../services/clock_alarm_service.dart';
import '../services/preferences_service.dart';
import '../theme/smart_charge_theme.dart';

class SettingsPage extends StatefulWidget {
  final VoidCallback onMenuTap;
  final int targetPercentage;
  final ValueChanged<int> onTargetChanged;
  final VoidCallback onDisableBatterySaver;
  final VoidCallback onShareApk;
  final bool isSharingApk;

  const SettingsPage({
    super.key,
    required this.onMenuTap,
    required this.targetPercentage,
    required this.onTargetChanged,
    required this.onDisableBatterySaver,
    required this.onShareApk,
    required this.isSharingApk,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late int _target;
  late double _volume;
  late bool _vibrate;
  late final TextEditingController _clientIdController;
  late final TextEditingController _clientSecretController;

  @override
  void initState() {
    super.initState();
    final prefs = PreferencesService.instance;
    _target = widget.targetPercentage;
    _volume = prefs.volume;
    _vibrate = prefs.vibrateEnabled;
    _clientIdController = TextEditingController(text: prefs.spotifyClientId);
    _clientSecretController = TextEditingController(text: prefs.spotifyClientSecret);
  }

  @override
  void didUpdateWidget(covariant SettingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetPercentage != widget.targetPercentage) {
      _target = widget.targetPercentage;
    }
  }

  @override
  void dispose() {
    _clientIdController.dispose();
    _clientSecretController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final prefs = PreferencesService.instance;
    await prefs.setTargetPercentage(_target);
    await prefs.setVolume(_volume);
    await prefs.setVibrateEnabled(_vibrate);
    await prefs.setSpotifyClientId(_clientIdController.text.trim());
    await prefs.setSpotifyClientSecret(_clientSecretController.text.trim());
    widget.onTargetChanged(_target);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Settings saved!'),
          backgroundColor: SmartChargeColors.greenPrimary,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clockService = ClockAlarmService.instance;

    return AnimatedBuilder(
      animation: clockService,
      builder: (context, _) {
        final use24h = clockService.use24HourFormat;

        return SafeArea(
          child: Column(
            children: [
              SmartPageTopBar(
                title: 'Settings',
                subtitle: 'Clock display, charge threshold & audio API',
                onMenuTap: widget.onMenuTap,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  children: [
                    // Display & Clock format
                    GlassCard(
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: SmartChargeColors.bluePrimary.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.schedule_rounded,
                              color: SmartChargeColors.blueGlow,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '24-Hour Clock Format',
                                  style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  'Toggle between 12h AM/PM and 24h time',
                                  style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: use24h,
                            activeColor: SmartChargeColors.blueGlow,
                            onChanged: (val) => clockService.setUse24HourFormat(val),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Charge target slider
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Target Battery Level',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: SmartChargeColors.greenPrimary.withOpacity(0.16),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '$_target%',
                                  style: const TextStyle(
                                    color: SmartChargeColors.greenBright,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            '80% is recommended to reduce lithium-ion battery wear.',
                            style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                          ),
                          Slider(
                            value: _target.toDouble().clamp(70.0, 100.0),
                            min: 70,
                            max: 100,
                            divisions: 30,
                            activeColor: SmartChargeColors.greenPrimary,
                            inactiveColor: Colors.white12,
                            onChanged: (val) => setState(() => _target = val.round()),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Volume & vibration
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Alarm Playback Volume',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5),
                              ),
                              Text(
                                '${(_volume * 100).round()}%',
                                style: const TextStyle(
                                  color: SmartChargeColors.blueBright,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: _volume.clamp(0.1, 1.0),
                            min: 0.1,
                            max: 1.0,
                            activeColor: SmartChargeColors.blueGlow,
                            inactiveColor: Colors.white12,
                            onChanged: (val) => setState(() => _volume = val),
                          ),
                          const Divider(color: Colors.white10, height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Vibrate on Alarm',
                                style: TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                              ),
                              Switch(
                                value: _vibrate,
                                activeColor: SmartChargeColors.greenGlow,
                                onChanged: (val) => setState(() => _vibrate = val),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Android Battery Optimization
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.battery_alert_rounded, color: SmartChargeColors.warning, size: 21),
                              SizedBox(width: 8),
                              Text(
                                'Android Battery Optimization',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Exclude ChargeAlarm from Doze mode so background monitoring and alarms fire reliably while locked.',
                            style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SmartChargeColors.warning,
                              side: const BorderSide(color: SmartChargeColors.warning),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.security_rounded, size: 18),
                            label: const Text('Exempt from Battery Optimization'),
                            onPressed: widget.onDisableBatterySaver,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Optional Spotify Developer API config
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.api_rounded, color: Color(0xFF1DB954), size: 21),
                              SizedBox(width: 8),
                              Text(
                                'Spotify Web API (Optional)',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Leave blank to use the built-in music preview catalog automatically.',
                            style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _clientIdController,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Spotify Client ID',
                              labelStyle: const TextStyle(color: SmartChargeColors.textMuted),
                              filled: true,
                              fillColor: const Color(0xFF0A1424),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _clientSecretController,
                            obscureText: true,
                            style: const TextStyle(color: Colors.white, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Spotify Client Secret',
                              labelStyle: const TextStyle(color: SmartChargeColors.textMuted),
                              filled: true,
                              fillColor: const Color(0xFF0A1424),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SmartChargeColors.greenPrimary,
                          foregroundColor: const Color(0xFF041A10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: const Icon(Icons.save_rounded),
                        label: const Text(
                          'SAVE SETTINGS',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                        ),
                        onPressed: _saveSettings,
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SmartChargeColors.blueBright,
                          side: const BorderSide(color: SmartChargeColors.bluePrimary),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        icon: widget.isSharingApk
                            ? const SizedBox(
                                width: 17,
                                height: 17,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: SmartChargeColors.blueBright,
                                ),
                              )
                            : const Icon(Icons.share_rounded, size: 19),
                        label: const Text('SHARE APK VIA WHATSAPP', style: TextStyle(fontWeight: FontWeight.w700)),
                        onPressed: widget.isSharingApk ? null : widget.onShareApk,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
