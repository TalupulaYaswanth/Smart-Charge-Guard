import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/smart_charge_theme.dart';

enum AppDestination {
  dashboard,
  batteryGuard,
  alarms,
  soundMusic,
  security,
  settings,
}

class SmartSidebarDrawer extends StatelessWidget {
  final AppDestination currentDestination;
  final ValueChanged<AppDestination> onSelectDestination;
  final int batteryLevel;
  final bool isCharging;
  final bool isChargeGuardActive;
  final int targetPercentage;
  final String alarmSummary;
  final bool isAlarmEnabled;
  final String soundLabel;
  final bool isPinLocked;
  final bool isSharingApk;
  final VoidCallback onShareApk;

  const SmartSidebarDrawer({
    super.key,
    required this.currentDestination,
    required this.onSelectDestination,
    required this.batteryLevel,
    required this.isCharging,
    required this.isChargeGuardActive,
    required this.targetPercentage,
    required this.alarmSummary,
    required this.isAlarmEnabled,
    required this.soundLabel,
    required this.isPinLocked,
    required this.isSharingApk,
    required this.onShareApk,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: (MediaQuery.of(context).size.width * 0.80).clamp(264.0, 320.0),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF070E1A),
              Color(0xFF0A1424),
              Color(0xFF061B17),
            ],
            stops: [0.0, 0.58, 1.0],
          ),
          border: Border(
            right: BorderSide(
              color: SmartChargeColors.bluePrimary.withOpacity(0.28),
              width: 1.2,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.65),
              blurRadius: 30,
              offset: const Offset(8, 0),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Brand header with mini dual-ring icon & live battery pill
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const SizedBox(
                          width: 44,
                          height: 44,
                          child: CustomPaint(
                            painter: _MiniDualRingLogoPainter(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ChargeAlarm',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Smart Charge Suite',
                                style: TextStyle(
                                  color: SmartChargeColors.textMuted,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Close menu',
                          icon: const Icon(
                            Icons.close_rounded,
                            color: SmartChargeColors.textSecondary,
                            size: 20,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white.withOpacity(0.045),
                        border: Border.all(
                          color: (isCharging
                                  ? SmartChargeColors.greenPrimary
                                  : SmartChargeColors.bluePrimary)
                              .withOpacity(0.32),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            isCharging
                                ? Icons.battery_charging_full_rounded
                                : Icons.battery_std_rounded,
                            color: isCharging
                                ? SmartChargeColors.greenGlow
                                : SmartChargeColors.blueGlow,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Battery $batteryLevel% · ${isCharging ? 'Charging' : 'Unplugged'}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  isChargeGuardActive
                                      ? 'Charge Guard Active ($targetPercentage%)'
                                      : 'Charge Guard Paused',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: isChargeGuardActive
                                        ? SmartChargeColors.greenLabel
                                        : SmartChargeColors.textMuted,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GlowingDot(
                            color: isChargeGuardActive
                                ? SmartChargeColors.greenPrimary
                                : SmartChargeColors.textMuted,
                            size: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(color: Color(0x18FFFFFF), height: 1, indent: 18, endIndent: 18),

              // Scrollable navigation items
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  children: [
                    const _SectionLabel('MAIN'),
                    _SidebarTile(
                      icon: Icons.dashboard_rounded,
                      title: 'Dashboard',
                      subtitle: 'Live time & alarm dial',
                      accentColor: SmartChargeColors.blueGlow,
                      selected: currentDestination == AppDestination.dashboard,
                      onTap: () => onSelectDestination(AppDestination.dashboard),
                    ),
                    _SidebarTile(
                      icon: Icons.bolt_rounded,
                      title: 'Battery Guard',
                      subtitle: '$targetPercentage% protection · $batteryLevel%',
                      accentColor: SmartChargeColors.greenGlow,
                      selected: currentDestination == AppDestination.batteryGuard,
                      onTap: () => onSelectDestination(AppDestination.batteryGuard),
                    ),
                    _SidebarTile(
                      icon: Icons.alarm_rounded,
                      title: 'Alarms & Schedule',
                      subtitle: isAlarmEnabled ? alarmSummary : 'All alarms off',
                      accentColor: SmartChargeColors.greenPrimary,
                      selected: currentDestination == AppDestination.alarms,
                      onTap: () => onSelectDestination(AppDestination.alarms),
                    ),
                    const SizedBox(height: 14),
                    const _SectionLabel('AUDIO & SYSTEM'),
                    _SidebarTile(
                      icon: Icons.music_note_rounded,
                      title: 'Alarm Sound',
                      subtitle: 'Source: $soundLabel',
                      accentColor: SmartChargeColors.blueBright,
                      selected: currentDestination == AppDestination.soundMusic,
                      onTap: () => onSelectDestination(AppDestination.soundMusic),
                    ),
                    _SidebarTile(
                      icon: Icons.shield_rounded,
                      title: 'Security Shield',
                      subtitle: isPinLocked ? 'PIN lock enabled' : 'Anti-tamper active',
                      accentColor: SmartChargeColors.greenGlow,
                      selected: currentDestination == AppDestination.security,
                      onTap: () => onSelectDestination(AppDestination.security),
                    ),
                    _SidebarTile(
                      icon: Icons.settings_rounded,
                      title: 'Settings',
                      subtitle: 'Clock format, volume & API',
                      accentColor: SmartChargeColors.textSecondary,
                      selected: currentDestination == AppDestination.settings,
                      onTap: () => onSelectDestination(AppDestination.settings),
                    ),
                  ],
                ),
              ),

              const Divider(color: Color(0x18FFFFFF), height: 1, indent: 18, endIndent: 18),

              // Footer actions
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                child: Column(
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: isSharingApk
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                onShareApk();
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: SmartChargeColors.greenPrimary.withOpacity(0.10),
                            border: Border.all(
                              color: SmartChargeColors.greenPrimary.withOpacity(0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              if (isSharingApk)
                                const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: SmartChargeColors.greenGlow,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.share_rounded,
                                  color: SmartChargeColors.greenGlow,
                                  size: 18,
                                ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Share ChargeAlarm APK',
                                  style: TextStyle(
                                    color: SmartChargeColors.greenBright,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: SmartChargeColors.greenGlow,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        GlowingDot(color: SmartChargeColors.bluePrimary, size: 6),
                        SizedBox(width: 6),
                        Text(
                          'Smart Charge Alarm · v1.0.0',
                          style: TextStyle(
                            color: SmartChargeColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.4,
                          ),
                        ),
                        SizedBox(width: 6),
                        GlowingDot(color: SmartChargeColors.greenPrimary, size: 6),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Text(
        text,
        style: const TextStyle(
          color: SmartChargeColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: selected
                  ? accentColor.withOpacity(0.14)
                  : Colors.transparent,
              border: Border.all(
                color: selected
                    ? accentColor.withOpacity(0.55)
                    : Colors.transparent,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 3.5,
                  height: selected ? 26 : 0,
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    color: selected ? accentColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: accentColor.withOpacity(0.75),
                              blurRadius: 8,
                            ),
                          ]
                        : null,
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: selected
                        ? accentColor.withOpacity(0.20)
                        : Colors.white.withOpacity(0.05),
                  ),
                  child: Icon(
                    icon,
                    size: 19,
                    color: selected ? accentColor : SmartChargeColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected ? Colors.white : SmartChargeColors.textSecondary,
                          fontSize: 13.5,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: selected
                              ? accentColor.withOpacity(0.92)
                              : SmartChargeColors.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.chevron_right_rounded,
                    color: accentColor,
                    size: 18,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniDualRingLogoPainter extends CustomPainter {
  const _MiniDualRingLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = size.width * 0.44;
    final innerR = size.width * 0.30;

    final bgPaint = Paint()..color = const Color(0xFF0A1424);
    canvas.drawCircle(center, outerR + 2, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, outerR + 2, borderPaint);

    final blueGlow = Paint()
      ..color = SmartChargeColors.bluePrimary.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerR),
      -math.pi / 2,
      math.pi * 1.55,
      false,
      blueGlow,
    );

    final bluePaint = Paint()
      ..color = SmartChargeColors.blueBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerR),
      -math.pi / 2,
      math.pi * 1.55,
      false,
      bluePaint,
    );

    final greenGlow = Paint()
      ..color = SmartChargeColors.greenPrimary.withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      -math.pi / 2,
      math.pi * 1.15,
      false,
      greenGlow,
    );

    final greenPaint = Paint()
      ..color = SmartChargeColors.greenBright
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: innerR),
      -math.pi / 2,
      math.pi * 1.15,
      false,
      greenPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
