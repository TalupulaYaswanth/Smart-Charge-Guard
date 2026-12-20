import 'package:flutter/material.dart';
import '../services/security_service.dart';
import '../theme/smart_charge_theme.dart';

class SecurityPage extends StatefulWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onSecurityChanged;

  const SecurityPage({
    super.key,
    required this.onMenuTap,
    required this.onSecurityChanged,
  });

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  final SecurityService _securityService = SecurityService.instance;
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController = TextEditingController();

  bool _isPinEnabled = false;
  bool _isScreenSecure = false;
  bool _isScanning = false;
  Map<String, dynamic> _status = {};

  @override
  void initState() {
    super.initState();
    _isPinEnabled = _securityService.isPinLockEnabled;
    _isScreenSecure = _securityService.isScreenSecure;
    _status = _securityService.deviceSecurityStatus;
    _rescan();
  }

  @override
  void dispose() {
    _pinController.dispose();
    _confirmPinController.dispose();
    super.dispose();
  }

  Future<void> _rescan() async {
    setState(() => _isScanning = true);
    final status = await _securityService.scanDeviceSecurity();
    if (mounted) {
      setState(() {
        _status = status;
        _isScanning = false;
      });
    }
  }

  void _showSetPinDialog() {
    _pinController.clear();
    _confirmPinController.clear();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0E1726),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: SmartChargeColors.greenGlow),
            SizedBox(width: 10),
            Text('Set Anti-Tamper PIN', style: TextStyle(color: Colors.white, fontSize: 17)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create a 4-digit PIN to protect Charge Guard settings and alarm dismissal.',
              style: TextStyle(color: SmartChargeColors.textSecondary, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _pinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, letterSpacing: 8, fontSize: 20),
              decoration: InputDecoration(
                hintText: '••••',
                counterText: '',
                filled: true,
                fillColor: const Color(0xFF070D19),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmPinController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              obscureText: true,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, letterSpacing: 8, fontSize: 20),
              decoration: InputDecoration(
                hintText: 'Confirm PIN',
                counterText: '',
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
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartChargeColors.greenPrimary,
              foregroundColor: const Color(0xFF041A10),
            ),
            onPressed: () async {
              final pin = _pinController.text.trim();
              final confirm = _confirmPinController.text.trim();
              if (pin.length != 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PIN must be 4 digits.')),
                );
                return;
              }
              if (pin != confirm) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('PINs do not match.')),
                );
                return;
              }
              await _securityService.setPin(pin);
              if (mounted) setState(() => _isPinEnabled = true);
              widget.onSecurityChanged();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Anti-tamper PIN enabled.'),
                    backgroundColor: SmartChargeColors.greenPrimary,
                  ),
                );
              }
            },
            child: const Text('SAVE PIN', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRemovePinDialog() {
    _pinController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF0E1726),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Enter Current PIN', style: TextStyle(color: Colors.white, fontSize: 17)),
        content: TextField(
          controller: _pinController,
          keyboardType: TextInputType.number,
          maxLength: 4,
          obscureText: true,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, letterSpacing: 8, fontSize: 20),
          decoration: InputDecoration(
            hintText: '••••',
            counterText: '',
            filled: true,
            fillColor: const Color(0xFF070D19),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: SmartChargeColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final ok = await _securityService.verifyPin(_pinController.text.trim());
              if (ok) {
                await _securityService.removePin();
                if (mounted) setState(() => _isPinEnabled = false);
                widget.onSecurityChanged();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('PIN lock disabled.')),
                  );
                }
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Incorrect PIN!')),
                );
              }
            },
            child: const Text('DISABLE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isRooted = _status['isRooted'] == true;
    final isDebugger = _status['isDebugger'] == true;
    final isDeviceSecure = !isRooted && !isDebugger;

    return SafeArea(
      child: Column(
        children: [
          SmartPageTopBar(
            title: 'Security Shield',
            subtitle: 'Anti-tamper PIN, screen privacy & integrity',
            onMenuTap: widget.onMenuTap,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              children: [
                GlassCard(
                  borderRadius: 20,
                  fillColor: (isDeviceSecure
                          ? SmartChargeColors.cardGreenFill
                          : const Color(0xFF2B1218))
                      .withOpacity(0.76),
                  borderColor: (isDeviceSecure
                          ? SmartChargeColors.greenPrimary
                          : SmartChargeColors.danger)
                      .withOpacity(0.55),
                  child: Row(
                    children: [
                      Icon(
                        isDeviceSecure ? Icons.verified_user_rounded : Icons.gpp_bad_rounded,
                        color: isDeviceSecure
                            ? SmartChargeColors.greenGlow
                            : SmartChargeColors.dangerLight,
                        size: 38,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isDeviceSecure ? 'SHIELD ACTIVE · SECURED' : 'INTEGRITY WARNING',
                              style: TextStyle(
                                color: isDeviceSecure
                                    ? SmartChargeColors.greenBright
                                    : SmartChargeColors.dangerLight,
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              isDeviceSecure
                                  ? 'No root exploits, no debuggers attached, HTTPS strictly enforced.'
                                  : 'Root or active debugger detected on this device.',
                              style: const TextStyle(color: SmartChargeColors.textSecondary, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // PIN Lock
                GlassCard(
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: SmartChargeColors.bluePrimary.withOpacity(0.16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.pin_rounded, color: SmartChargeColors.blueGlow, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Anti-Tamper PIN Lock',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                                ),
                                Text(
                                  'Protects Charge Guard toggle & dismissal',
                                  style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPinEnabled,
                            activeColor: SmartChargeColors.greenGlow,
                            onChanged: (val) => val ? _showSetPinDialog() : _showRemovePinDialog(),
                          ),
                        ],
                      ),
                      if (_isPinEnabled) ...[
                        const Divider(color: Colors.white10, height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Protected with 4-digit PIN',
                              style: TextStyle(
                                color: SmartChargeColors.greenGlow,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextButton(
                              onPressed: _showSetPinDialog,
                              child: const Text(
                                'CHANGE PIN',
                                style: TextStyle(
                                  color: SmartChargeColors.blueBright,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // FLAG_SECURE toggle
                GlassCard(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: SmartChargeColors.warning.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.visibility_off_rounded, color: SmartChargeColors.warning, size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Screen Privacy Blocker',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                            ),
                            Text(
                              'Blocks screenshots & screen recording (FLAG_SECURE)',
                              style: TextStyle(color: SmartChargeColors.textMuted, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isScreenSecure,
                        activeColor: SmartChargeColors.warning,
                        onChanged: (val) async {
                          await _securityService.setScreenSecure(val);
                          if (mounted) setState(() => _isScreenSecure = val);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Active defense layers checklist
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Active Defense Layers',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
                          ),
                          if (_isScanning)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: SmartChargeColors.greenGlow),
                            )
                          else
                            InkWell(
                              onTap: _rescan,
                              child: const Row(
                                children: [
                                  Icon(Icons.refresh_rounded, size: 15, color: SmartChargeColors.blueBright),
                                  SizedBox(width: 4),
                                  Text(
                                    'RE-SCAN',
                                    style: TextStyle(
                                      color: SmartChargeColors.blueBright,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _SecurityRow(
                        icon: isRooted ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                        color: isRooted ? SmartChargeColors.dangerLight : SmartChargeColors.greenGlow,
                        title: isRooted ? 'Root / Magisk Warning' : 'Anti-Root Integrity',
                        subtitle: isRooted ? 'Root binaries found.' : 'Official unrooted OS integrity.',
                      ),
                      const Divider(color: Colors.white10, height: 18),
                      _SecurityRow(
                        icon: isDebugger ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                        color: isDebugger ? SmartChargeColors.warning : SmartChargeColors.greenGlow,
                        title: isDebugger ? 'Debugger Attached' : 'Anti-Debugging Defense',
                        subtitle: isDebugger ? 'Active debugger detected.' : 'No memory sniffers or hooks.',
                      ),
                      const Divider(color: Colors.white10, height: 18),
                      const _SecurityRow(
                        icon: Icons.check_circle_rounded,
                        color: SmartChargeColors.greenGlow,
                        title: 'Network Security Config',
                        subtitle: 'Cleartext HTTP blocked; HTTPS enforced.',
                      ),
                      const Divider(color: Colors.white10, height: 18),
                      const _SecurityRow(
                        icon: Icons.check_circle_rounded,
                        color: SmartChargeColors.greenGlow,
                        title: 'R8 / ProGuard Obfuscation',
                        subtitle: 'Release builds hardened against reverse engineering.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _SecurityRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
              Text(subtitle, style: const TextStyle(color: SmartChargeColors.textMuted, fontSize: 11)),
            ],
          ),
        ),
      ],
    );
  }
}
