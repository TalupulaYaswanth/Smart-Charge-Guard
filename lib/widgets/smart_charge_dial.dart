import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import '../models/scheduled_alarm.dart';
import '../theme/smart_charge_theme.dart';

/// Dual-layer glowing Smart Charge Alarm dial flanked by the LOCAL TIME (blue)
/// and SET ALARM (green) callout cards with dashed connector lines anchored to each ring.
class SmartChargeDialSection extends StatefulWidget {
  final DateTime now;
  final ScheduledAlarm alarm;
  final bool use24HourFormat;
  final VoidCallback onInspectLocalTime;
  final VoidCallback onConfigureAlarm;

  const SmartChargeDialSection({
    super.key,
    required this.now,
    required this.alarm,
    required this.use24HourFormat,
    required this.onInspectLocalTime,
    required this.onConfigureAlarm,
  });

  @override
  State<SmartChargeDialSection> createState() => _SmartChargeDialSectionState();
}

class _SmartChargeDialSectionState extends State<SmartChargeDialSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  (String, String, String) _formatClockParts(DateTime dt, bool use24h) {
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    if (use24h) {
      final h = dt.hour.toString().padLeft(2, '0');
      return ('$h:$m:$s', '$h:$m', '24H');
    }
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final hStr = h12.toString().padLeft(2, '0');
    return ('$hStr:$m:$s', '$hStr:$m $period', period);
  }

  @override
  Widget build(BuildContext context) {
    final clockParts = _formatClockParts(widget.now, widget.use24HourFormat);
    final hmsText = clockParts.$1;
    final shortLocalTime = clockParts.$2;
    final periodText = clockParts.$3;

    final alarmFormatted = widget.alarm.formattedTime(use24Hour: widget.use24HourFormat);
    final repeatText = widget.alarm.formattedRepeatDays;

    // Live local time arc progress (minute + second over 60m dial)
    final timeFraction = ((widget.now.minute + (widget.now.second / 60.0)) / 60.0)
        .clamp(0.06, 0.94);

    // Alarm target arc progress on a 12-hour analog clock (07:00 => 7/12 => 7 o'clock)
    final alarmFraction = widget.alarm.dialFraction12h.clamp(0.06, 0.96);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cardW = (width * 0.37).clamp(116.0, 154.0);
        const cardH = 92.0;
        final dialSize = (width * 0.88).clamp(264.0, 344.0);
        final dialLeft = (width - dialSize) / 2.0;
        const dialTop = cardH - 30.0;
        final totalHeight = dialTop + dialSize;

        final dialCenter = Offset(width / 2.0, dialTop + dialSize / 2.0);
        final rOuter = dialSize * 0.482;
        final rBlue = dialSize * 0.398;
        final rGreen = dialSize * 0.312;

        // Blue connector line leaves bottom-left edge of LOCAL TIME card (outside outer rim)
        final outerLeftEdge = dialCenter.dx - rOuter;
        final desiredBlueLineX = cardW * 0.14;
        final blueLineX = math.min(desiredBlueLineX, math.max(8.0, outerLeftEdge - 10.0));
        final blueAnchorStart = Offset(blueLineX, cardH - 2.0);
        final blueRingDot = Offset(dialCenter.dx - rBlue, dialCenter.dy);

        // Green connector line leaves bottom-center of SET ALARM card and angles to ~1:55 o'clock
        const greenAngle = -0.56;
        final greenLineX = width - cardW * 0.47;
        final greenAnchorStart = Offset(greenLineX, cardH - 2.0);
        final greenRingDot = Offset(
          dialCenter.dx + rGreen * math.cos(greenAngle),
          dialCenter.dy + rGreen * math.sin(greenAngle),
        );

        final innerClearDiameter = (rGreen - dialSize * 0.048) * 2.0;

        return SizedBox(
          width: width,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Dual-ring glowing circular dial
              Positioned(
                left: dialLeft,
                top: dialTop,
                width: dialSize,
                height: dialSize,
                child: AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, _) {
                    return CustomPaint(
                      size: Size(dialSize, dialSize),
                      painter: _DualRingDialPainter(
                        timeFraction: timeFraction,
                        alarmFraction: alarmFraction,
                        alarmEnabled: widget.alarm.enabled,
                        pulse: Curves.easeInOut.transform(_pulseController.value),
                      ),
                    );
                  },
                ),
              ),

              // 2. Dashed connector lines & glowing ring anchor dots
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _ConnectorLinesPainter(
                          blueStart: blueAnchorStart,
                          blueEnd: blueRingDot,
                          greenStart: greenAnchorStart,
                          greenEnd: greenRingDot,
                          alarmEnabled: widget.alarm.enabled,
                          pulse: Curves.easeInOut.transform(_pulseController.value),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // 3. Center live clock & alarm readout inside the inner green ring
              Positioned(
                left: dialCenter.dx - innerClearDiameter / 2.0,
                top: dialCenter.dy - innerClearDiameter / 2.0,
                width: innerClearDiameter,
                height: innerClearDiameter,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: SizedBox(
                      width: math.max(innerClearDiameter * 0.96, 178.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'LOCAL TIME',
                            style: TextStyle(
                              color: SmartChargeColors.blueLabel,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.9,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            hmsText,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 38,
                              height: 1.02,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            periodText,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: 72,
                            height: 1,
                            color: SmartChargeColors.borderDivider,
                          ),
                          const SizedBox(height: 11),
                          Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: widget.onConfigureAlarm,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(20),
                                  color: widget.alarm.enabled
                                      ? SmartChargeColors.greenPrimary.withOpacity(0.16)
                                      : Colors.white.withOpacity(0.06),
                                  border: Border.all(
                                    color: widget.alarm.enabled
                                        ? SmartChargeColors.greenPrimary.withOpacity(0.6)
                                        : Colors.white.withOpacity(0.18),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.alarm.enabled
                                          ? Icons.alarm_rounded
                                          : Icons.alarm_off_rounded,
                                      size: 14,
                                      color: widget.alarm.enabled
                                          ? SmartChargeColors.greenGlow
                                          : SmartChargeColors.textMuted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      widget.alarm.enabled
                                          ? 'Alarm $alarmFormatted'
                                          : 'Off · $alarmFormatted',
                                      style: TextStyle(
                                        color: widget.alarm.enabled
                                            ? SmartChargeColors.greenBright
                                            : SmartChargeColors.textMuted,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: widget.onConfigureAlarm,
                            child: Text(
                              repeatText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: SmartChargeColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Left callout card: LOCAL TIME (Blue glow)
              Positioned(
                left: 0,
                top: 0,
                width: cardW,
                height: cardH,
                child: _CalloutCard(
                  label: 'LOCAL TIME',
                  value: shortLocalTime,
                  actionText: 'Tap to inspect →',
                  accentColor: SmartChargeColors.bluePrimary,
                  labelColor: SmartChargeColors.blueLabel,
                  fillColor: SmartChargeColors.cardBlueFill.withOpacity(0.84),
                  onTap: widget.onInspectLocalTime,
                ),
              ),

              // 5. Right callout card: SET ALARM (Green glow)
              Positioned(
                right: 0,
                top: 0,
                width: cardW,
                height: cardH,
                child: _CalloutCard(
                  label: 'SET ALARM',
                  value: alarmFormatted,
                  actionText: 'Tap to configure →',
                  accentColor: SmartChargeColors.greenPrimary,
                  labelColor: SmartChargeColors.greenLabel,
                  fillColor: SmartChargeColors.cardGreenFill.withOpacity(0.84),
                  muted: !widget.alarm.enabled,
                  onTap: widget.onConfigureAlarm,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CalloutCard extends StatelessWidget {
  final String label;
  final String value;
  final String actionText;
  final Color accentColor;
  final Color labelColor;
  final Color fillColor;
  final bool muted;
  final VoidCallback onTap;

  const _CalloutCard({
    required this.label,
    required this.value,
    required this.actionText,
    required this.accentColor,
    required this.labelColor,
    required this.fillColor,
    this.muted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = muted ? SmartChargeColors.textMuted : accentColor;

    return GlassCard(
      onTap: onTap,
      borderRadius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      fillColor: fillColor,
      borderColor: effectiveAccent.withOpacity(muted ? 0.45 : 0.92),
      borderWidth: 1.35,
      boxShadow: [
        BoxShadow(
          color: effectiveAccent.withOpacity(muted ? 0.08 : 0.28),
          blurRadius: 18,
          spreadRadius: 0.5,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(0.35),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: muted ? SmartChargeColors.textMuted : labelColor,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              GlowingDot(
                color: effectiveAccent,
                size: 8.5,
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: TextStyle(
                color: muted ? SmartChargeColors.textSecondary : Colors.white,
                fontSize: 18.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              actionText,
              maxLines: 1,
              style: TextStyle(
                color: Colors.white.withOpacity(0.72),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DualRingDialPainter extends CustomPainter {
  final double timeFraction;
  final double alarmFraction;
  final bool alarmEnabled;
  final double pulse;

  _DualRingDialPainter({
    required this.timeFraction,
    required this.alarmFraction,
    required this.alarmEnabled,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rOuter = size.width * 0.482;
    final rBlue = size.width * 0.398;
    final rGreen = size.width * 0.312;

    final blueStroke = size.width * 0.036;
    final greenStroke = size.width * 0.033;

    // 1. Dark glass circular bezel backdrop
    final discPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0A1422).withOpacity(0.92),
          const Color(0xFF0D1B2D).withOpacity(0.84),
          const Color(0xFF102032).withOpacity(0.68),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: rOuter));
    canvas.drawCircle(center, rOuter, discPaint);

    // Soft outer rim ambient shadow & crisp bezel stroke
    final bezelGlow = Paint()
      ..color = SmartChargeColors.bluePrimary.withOpacity(0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, rOuter, bezelGlow);

    final bezelBorder = Paint()
      ..color = const Color(0xFF9AC2EC).withOpacity(0.26)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25;
    canvas.drawCircle(center, rOuter, bezelBorder);

    // Subtle dark tracks behind rings
    final blueTrackPaint = Paint()
      ..color = const Color(0xFF102A4F).withOpacity(0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = blueStroke * 1.35;
    canvas.drawCircle(center, rBlue, blueTrackPaint);

    final greenHaloBand = Paint()
      ..color = const Color(0xFF0B3F2B).withOpacity(alarmEnabled ? 0.45 : 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = greenStroke * 2.5;
    canvas.drawCircle(center, rGreen, greenHaloBand);

    // Inner recessed core disc border for depth
    final innerEdgePaint = Paint()
      ..color = Colors.white.withOpacity(0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, rGreen - greenStroke * 1.25, innerEdgePaint);

    const startAngle = -math.pi / 2;

    // 2. Outer Blue Layer Arc (Live Local Time)
    final blueSweep = 2 * math.pi * timeFraction;
    final blueRect = Rect.fromCircle(center: center, radius: rBlue);

    _drawNeonArc(
      canvas: canvas,
      rect: blueRect,
      startAngle: startAngle,
      sweepAngle: blueSweep,
      strokeWidth: blueStroke,
      glowColor: SmartChargeColors.bluePrimary,
      coreColors: const [
        Color(0xFF1A6EFF),
        Color(0xFF3E9DFF),
        Color(0xFF7BC8FF),
        Color(0xFF2882FF),
      ],
      specularColor: const Color(0xFFD5EEFF),
      intensity: 0.90 + (pulse * 0.10),
    );

    // 3. Inner Green Layer Arc (Set Alarm Time)
    final greenSweep = 2 * math.pi * alarmFraction;
    final greenRect = Rect.fromCircle(center: center, radius: rGreen);

    _drawNeonArc(
      canvas: canvas,
      rect: greenRect,
      startAngle: startAngle,
      sweepAngle: greenSweep,
      strokeWidth: greenStroke,
      glowColor: SmartChargeColors.greenPrimary,
      coreColors: const [
        Color(0xFF0BB866),
        Color(0xFF20EB87),
        Color(0xFF74FAB7),
        Color(0xFF14CC73),
      ],
      specularColor: const Color(0xFFD8FFEB),
      intensity: alarmEnabled ? (0.88 + (pulse * 0.12)) : 0.28,
    );
  }

  void _drawNeonArc({
    required Canvas canvas,
    required Rect rect,
    required double startAngle,
    required double sweepAngle,
    required double strokeWidth,
    required Color glowColor,
    required List<Color> coreColors,
    required Color specularColor,
    required double intensity,
  }) {
    // Wide soft outer bloom
    final outerGlow = Paint()
      ..color = glowColor.withOpacity(0.28 * intensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 2.15
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawArc(rect, startAngle, sweepAngle, false, outerGlow);

    // Tight intense bloom
    final innerGlow = Paint()
      ..color = glowColor.withOpacity(0.54 * intensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 1.38
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5);
    canvas.drawArc(rect, startAngle, sweepAngle, false, innerGlow);

    // Main neon gradient tube
    final gradientPaint = Paint()
      ..shader = SweepGradient(
        startAngle: 0,
        endAngle: 2 * math.pi,
        colors: coreColors
            .map((c) => c.withOpacity(intensity.clamp(0.25, 1.0)))
            .toList(),
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, gradientPaint);

    // Specular bright inner core
    final highlightPaint = Paint()
      ..color = specularColor.withOpacity(0.68 * intensity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.24
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _DualRingDialPainter oldDelegate) {
    return oldDelegate.timeFraction != timeFraction ||
        oldDelegate.alarmFraction != alarmFraction ||
        oldDelegate.alarmEnabled != alarmEnabled ||
        oldDelegate.pulse != pulse;
  }
}

class _ConnectorLinesPainter extends CustomPainter {
  final Offset blueStart;
  final Offset blueEnd;
  final Offset greenStart;
  final Offset greenEnd;
  final bool alarmEnabled;
  final double pulse;

  _ConnectorLinesPainter({
    required this.blueStart,
    required this.blueEnd,
    required this.greenStart,
    required this.greenEnd,
    required this.alarmEnabled,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Blue dashed path: vertical down from card bottom, rounded elbow, horizontal to blue ring
    const cornerR = 10.0;
    final bluePath = Path()
      ..moveTo(blueStart.dx, blueStart.dy)
      ..lineTo(blueStart.dx, math.max(blueStart.dy, blueEnd.dy - cornerR))
      ..quadraticBezierTo(
        blueStart.dx,
        blueEnd.dy,
        math.min(blueStart.dx + cornerR, blueEnd.dx),
        blueEnd.dy,
      )
      ..lineTo(blueEnd.dx, blueEnd.dy);

    _drawDashedPath(
      canvas,
      bluePath,
      SmartChargeColors.blueGlow.withOpacity(0.85),
    );
    _drawAnchorDot(
      canvas,
      blueEnd,
      SmartChargeColors.blueBright,
      SmartChargeColors.bluePrimary,
      0.85 + pulse * 0.15,
    );

    // Green dashed path: vertical down from card bottom, then diagonal to green ring (~1:55)
    final greenElbowY = math.min(
      greenEnd.dy - 14.0,
      math.max(greenStart.dy + 12.0, greenStart.dy + (greenEnd.dy - greenStart.dy) * 0.56),
    );
    final greenPath = Path()
      ..moveTo(greenStart.dx, greenStart.dy)
      ..lineTo(greenStart.dx, greenElbowY)
      ..lineTo(greenEnd.dx, greenEnd.dy);

    final greenColor = alarmEnabled
        ? SmartChargeColors.greenGlow.withOpacity(0.85)
        : SmartChargeColors.textMuted.withOpacity(0.5);
    _drawDashedPath(canvas, greenPath, greenColor);
    _drawAnchorDot(
      canvas,
      greenEnd,
      alarmEnabled ? SmartChargeColors.greenBright : SmartChargeColors.textMuted,
      alarmEnabled ? SmartChargeColors.greenPrimary : SmartChargeColors.textMuted,
      alarmEnabled ? (0.85 + pulse * 0.15) : 0.4,
    );
  }

  void _drawDashedPath(Canvas canvas, Path path, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const dashLength = 4.6;
    const gapLength = 4.4;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dashLength, metric.length);
        final segment = metric.extractPath(distance, next);
        canvas.drawPath(segment, paint);
        distance += dashLength + gapLength;
      }
    }
  }

  void _drawAnchorDot(
    Canvas canvas,
    Offset center,
    Color coreColor,
    Color glowColor,
    double intensity,
  ) {
    final haloPaint = Paint()
      ..color = glowColor.withOpacity(0.45 * intensity)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawCircle(center, 8.5, haloPaint);

    final outerRingPaint = Paint()
      ..color = glowColor.withOpacity(0.75 * intensity);
    canvas.drawCircle(center, 4.6, outerRingPaint);

    final innerCorePaint = Paint()
      ..color = coreColor.withOpacity(intensity);
    canvas.drawCircle(center, 2.6, innerCorePaint);
  }

  @override
  bool shouldRepaint(covariant _ConnectorLinesPainter oldDelegate) {
    return oldDelegate.blueStart != blueStart ||
        oldDelegate.blueEnd != blueEnd ||
        oldDelegate.greenStart != greenStart ||
        oldDelegate.greenEnd != greenEnd ||
        oldDelegate.alarmEnabled != alarmEnabled ||
        oldDelegate.pulse != pulse;
  }
}
