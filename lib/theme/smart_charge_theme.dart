import 'package:flutter/material.dart';

class SmartChargeColors {
  SmartChargeColors._();

  static const Color bgBase = Color(0xFF050911);
  static const Color bgMid = Color(0xFF070F1C);
  static const Color bgBottomRight = Color(0xFF061E19);

  static const Color ambientBlue = Color(0xFF1557C0);
  static const Color ambientGreen = Color(0xFF0A6E4A);

  static const Color cardFill = Color(0xFF101929);
  static const Color cardFillStrong = Color(0xFF131F33);
  static const Color cardBlueFill = Color(0xFF0D1D38);
  static const Color cardGreenFill = Color(0xFF0B241E);

  static const Color bluePrimary = Color(0xFF2B86FF);
  static const Color blueGlow = Color(0xFF4CA8FF);
  static const Color blueBright = Color(0xFF7EC7FF);
  static const Color blueLabel = Color(0xFF69A8FF);

  static const Color greenPrimary = Color(0xFF17DC7B);
  static const Color greenGlow = Color(0xFF36F297);
  static const Color greenBright = Color(0xFF81F9BE);
  static const Color greenLabel = Color(0xFF35E892);

  static const Color danger = Color(0xFFFF3355);
  static const Color dangerLight = Color(0xFFFF6178);
  static const Color warning = Color(0xFFFFB020);
  static const Color cyan = Color(0xFF00E5FF);

  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA7B8CE);
  static const Color textMuted = Color(0xFF6E829D);

  static const Color borderSubtle = Color(0x28A7C2E5);
  static const Color borderDivider = Color(0x24FFFFFF);
}

/// Atmospheric dark midnight-navy canvas with subtle blue (left) and emerald (bottom-right) glows.
class SmartChargeBackground extends StatelessWidget {
  final Widget child;

  const SmartChargeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            SmartChargeColors.bgBase,
            SmartChargeColors.bgMid,
            SmartChargeColors.bgBottomRight,
          ],
          stops: [0.0, 0.56, 1.0],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Soft ambient blue glow on middle-left behind dial & Local Time card
          const Positioned(
            top: 90,
            left: -130,
            child: IgnorePointer(
              child: _AmbientOrb(
                size: 380,
                color: SmartChargeColors.ambientBlue,
                opacity: 0.24,
              ),
            ),
          ),
          // Subtle blue wash top-center
          const Positioned(
            top: -120,
            left: 30,
            child: IgnorePointer(
              child: _AmbientOrb(
                size: 320,
                color: Color(0xFF0D2E6B),
                opacity: 0.28,
              ),
            ),
          ),
          // Soft ambient emerald glow on right / lower-right behind Set Alarm & dial
          const Positioned(
            bottom: -70,
            right: -100,
            child: IgnorePointer(
              child: _AmbientOrb(
                size: 380,
                color: SmartChargeColors.ambientGreen,
                opacity: 0.28,
              ),
            ),
          ),
          // Subtle emerald hint mid-right
          const Positioned(
            top: 230,
            right: -140,
            child: IgnorePointer(
              child: _AmbientOrb(
                size: 260,
                color: SmartChargeColors.greenPrimary,
                opacity: 0.08,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _AmbientOrb extends StatelessWidget {
  final double size;
  final Color color;
  final double opacity;

  const _AmbientOrb({
    required this.size,
    required this.color,
    required this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(opacity),
            color.withOpacity(opacity * 0.35),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
    );
  }
}

/// Crisp translucent dark-glass container matching the Smart Charge Alarm dashboard cards.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? fillColor;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 18,
    this.fillColor,
    this.borderColor,
    this.borderWidth = 1.1,
    this.boxShadow,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveFill = fillColor ?? SmartChargeColors.cardFill.withOpacity(0.72);
    final effectiveBorder = borderColor ?? SmartChargeColors.borderSubtle;

    final container = Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(effectiveFill, Colors.white, 0.04) ?? effectiveFill,
            effectiveFill,
          ],
        ),
        border: Border.all(
          color: effectiveBorder,
          width: borderWidth,
        ),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: onTap != null
            ? InkWell(
                borderRadius: BorderRadius.circular(borderRadius),
                splashColor: SmartChargeColors.bluePrimary.withOpacity(0.14),
                highlightColor: Colors.white.withOpacity(0.04),
                onTap: onTap,
                child: Padding(
                  padding: padding ?? const EdgeInsets.all(16),
                  child: child,
                ),
              )
            : Padding(
                padding: padding ?? const EdgeInsets.all(16),
                child: child,
              ),
      ),
    );

    return container;
  }
}

/// Shared compact top bar used on secondary sidebar pages so the left sidebar is always one tap away.
class SmartPageTopBar extends StatelessWidget {
  final String title;
  final String? subtitle;
  final VoidCallback onMenuTap;
  final List<Widget> actions;

  const SmartPageTopBar({
    super.key,
    required this.title,
    this.subtitle,
    required this.onMenuTap,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          GlassCard(
            onTap: onMenuTap,
            borderRadius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            fillColor: SmartChargeColors.cardFillStrong.withOpacity(0.76),
            borderColor: SmartChargeColors.borderSubtle,
            child: const Icon(
              Icons.menu_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SmartChargeColors.textMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty) ...[
            const SizedBox(width: 8),
            Row(mainAxisSize: MainAxisSize.min, children: actions),
          ],
        ],
      ),
    );
  }
}

/// Small luminous dot indicator used in legend banners, cards, and drawer status items.
class GlowingDot extends StatelessWidget {
  final Color color;
  final double size;

  const GlowingDot({
    super.key,
    required this.color,
    this.size = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.75),
            blurRadius: size * 0.9,
            spreadRadius: size * 0.15,
          ),
        ],
      ),
    );
  }
}
