import 'package:flutter/material.dart';
import '../services/battery_service.dart';
import '../services/security_service.dart';
import '../theme/smart_charge_theme.dart';
import '../widgets/battery_ring_widget.dart';

class BatteryGuardPage extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onOpenSecurity;
  final VoidCallback onDisableBatterySaver;
  final ValueChanged<bool> onToggleProtection;
  final ValueChanged<int> onTargetChanged;
  final VoidCallback onTestAlarm;
  final VoidCallback onStopAlarm;
  final VoidCallback onShareApk;
  final bool isProtectionActive;
  final bool isBatteryOptimizationIgnored;
  final bool isSharingApk;
  final int targetPercentage;

  static const List<int> _targetOptions = [70, 75, 80, 85, 90, 100];

  const BatteryGuardPage({
    super.key,
    required this.onMenuTap,
    required this.onOpenSecurity,
    required this.onDisableBatterySaver,
    required this.onToggleProtection,
    required this.onTargetChanged,
    required this.onTestAlarm,
    required this.onStopAlarm,
    required this.onShareApk,
    required this.isProtectionActive,
    required this.isBatteryOptimizationIgnored,
    required this.isSharingApk,
    required this.targetPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final batteryService = BatteryService.instance;

    return SafeArea(
      child: Column(
        children: [
          SmartPageTopBar(
            title: 'Battery Guard',
            subtitle: 'Overcharge protection & foreground monitor',
            onMenuTap: onMenuTap,
            actions: [
              GlassCard(
                onTap: onOpenSecurity,
                borderRadius: 12,
                padding: const EdgeInsets.all(9),
                fillColor: SmartChargeColors.cardFillStrong.withOpacity(0.76),
                child: const Icon(
                  Icons.shield_rounded,
                  color: SmartChargeColors.greenGlow,
                  size: 19,
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Active battery threshold firing banner
                  ValueListenableBuilder<bool>(
                    valueListenable: batteryService.alarmTriggeredNotifier,
                    builder: (context, triggered, _) {
                      if (!triggered) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF1744), Color(0xFFFF5252)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF1744).withOpacity(0.4),
                              blurRadius: 16,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 30),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BATTERY HIT $targetPercentage%!',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Text(
                                    'Unplug charger now to protect battery health.',
                                    style: TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: Colors.red.shade900,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onPressed: onStopAlarm,
                              child: const Text('DISMISS', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                  // Battery live ring card
                  ValueListenableBuilder<int>(
                    valueListenable: batteryService.batteryLevelNotifier,
                    builder: (context, level, _) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: batteryService.isChargingNotifier,
                        builder: (context, isCharging, _) {
                          return GlassCard(
                            borderRadius: 24,
                            borderColor: (isCharging
                                    ? SmartChargeColors.greenPrimary
                                    : SmartChargeColors.bluePrimary)
                                .withOpacity(0.38),
                            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isCharging
                                        ? SmartChargeColors.greenPrimary.withOpacity(0.14)
                                        : Colors.white.withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isCharging
                                          ? SmartChargeColors.greenPrimary.withOpacity(0.75)
                                          : Colors.white24,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isCharging ? Icons.power_rounded : Icons.power_off_rounded,
                                        color: isCharging
                                            ? SmartChargeColors.greenGlow
                                            : SmartChargeColors.textSecondary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isCharging
                                            ? 'PLUGGED IN · CHARGING'
                                            : 'UNPLUGGED · DISCHARGING',
                                        style: TextStyle(
                                          color: isCharging
                                              ? SmartChargeColors.greenBright
                                              : SmartChargeColors.textSecondary,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11.5,
                                          letterSpacing: 0.9,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                BatteryRingWidget(
                                  percentage: level,
                                  isCharging: isCharging,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  isCharging && level >= targetPercentage
                                      ? 'Target $targetPercentage% Reached — Unplug Device'
                                      : 'Target: $targetPercentage% Battery Health Protection',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isCharging && level >= targetPercentage
                                        ? SmartChargeColors.dangerLight
                                        : SmartChargeColors.blueBright,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Master Protection Alarm Switch
                  GlassCard(
                    borderColor: isProtectionActive
                        ? SmartChargeColors.greenPrimary.withOpacity(0.45)
                        : SmartChargeColors.borderSubtle,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: isProtectionActive
                                ? SmartChargeColors.greenPrimary.withOpacity(0.18)
                                : Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.power_settings_new_rounded,
                            color: isProtectionActive
                                ? SmartChargeColors.greenGlow
                                : SmartChargeColors.textMuted,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$targetPercentage% Charge Protection Alarm',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Rings loud alarm when plugged-in battery hits threshold.',
                                style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isProtectionActive,
                          activeColor: SmartChargeColors.greenGlow,
                          activeTrackColor: SmartChargeColors.greenPrimary.withOpacity(0.3),
                          inactiveThumbColor: Colors.white38,
                          inactiveTrackColor: Colors.white12,
                          onChanged: onToggleProtection,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Target Percentage Chooser Chips
                  GlassCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Target Alarm Threshold',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '80% recommended',
                              style: TextStyle(
                                color: SmartChargeColors.greenGlow,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _targetOptions.map((target) {
                            final selected = targetPercentage == target;
                            return ChoiceChip(
                              label: Text('$target%'),
                              selected: selected,
                              selectedColor: SmartChargeColors.greenPrimary,
                              backgroundColor: const Color(0xFF0A1424),
                              labelStyle: TextStyle(
                                color: selected ? const Color(0xFF041A10) : SmartChargeColors.textSecondary,
                                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                              ),
                              side: BorderSide(
                                color: selected
                                    ? SmartChargeColors.greenPrimary
                                    : Colors.white12,
                              ),
                              onSelected: (_) => onTargetChanged(target),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Anti-Tamper Security Shield Badge
                  GlassCard(
                    onTap: onOpenSecurity,
                    borderColor: SmartChargeColors.greenPrimary.withOpacity(0.24),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: SmartChargeColors.greenPrimary.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_rounded,
                            color: SmartChargeColors.greenGlow,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  const Text(
                                    'Anti-Tamper Shield Active',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: SecurityService.instance.isPinLockEnabled
                                          ? SmartChargeColors.greenPrimary.withOpacity(0.2)
                                          : Colors.white10,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      SecurityService.instance.isPinLockEnabled
                                          ? 'PIN LOCKED'
                                          : 'PIN UNLOCKED',
                                      style: TextStyle(
                                        color: SecurityService.instance.isPinLockEnabled
                                            ? SmartChargeColors.greenGlow
                                            : SmartChargeColors.textMuted,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Device integrity safe · ProGuard obfuscated · HTTPS enforced',
                                style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: Colors.white38, size: 20),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Sleep-Mode Safe Foreground Service Badge
                  GlassCard(
                    borderColor: SmartChargeColors.bluePrimary.withOpacity(0.26),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: SmartChargeColors.bluePrimary.withOpacity(0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_moon_rounded,
                            color: SmartChargeColors.blueGlow,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Sleep-Mode Foreground Service',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Wakes screen and rings alarm when phone is locked.',
                                style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        if (!isBatteryOptimizationIgnored)
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: onDisableBatterySaver,
                            child: const Text(
                              'FIX SAVER',
                              style: TextStyle(
                                color: SmartChargeColors.blueBright,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons: Test Alarm & Share APK
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: SmartChargeColors.greenPrimary,
                              foregroundColor: const Color(0xFF041A10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: const Icon(Icons.play_circle_fill_rounded, size: 20),
                            label: const Text('TEST ALARM', style: TextStyle(fontWeight: FontWeight.w800)),
                            onPressed: onTestAlarm,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SmartChargeColors.blueBright,
                              side: const BorderSide(color: SmartChargeColors.bluePrimary, width: 1.4),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            icon: isSharingApk
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: SmartChargeColors.blueBright,
                                    ),
                                  )
                                : const Icon(Icons.share_rounded, size: 19),
                            label: const Text('SHARE APK', style: TextStyle(fontWeight: FontWeight.w800)),
                            onPressed: isSharingApk ? null : onShareApk,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
