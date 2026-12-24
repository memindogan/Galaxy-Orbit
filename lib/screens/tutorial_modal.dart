/// First-time user onboarding & interactive tutorial modal for Galaxy Orbit.
library;

import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../l10n/app_strings.dart';
import '../providers/settings_provider.dart';
import '../services/haptic_service.dart';

/// Displays the 4-step Galaxy Orbit tutorial modal and marks it as seen
/// once completed or skipped.
Future<void> showTutorialModal(BuildContext context) async {
  final settings = context.read<SettingsProvider>();
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: settings.strings.tutorialSemantic,
    barrierColor: const Color(0xCC040812),
    transitionDuration: const Duration(milliseconds: 280),
    pageBuilder: (dialogContext, _, _) => const TutorialModal(),
    transitionBuilder: (dialogContext, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
  settings.hasSeenTutorial = true;
}

class TutorialModal extends StatefulWidget {
  const TutorialModal({super.key});

  @override
  State<TutorialModal> createState() => _TutorialModalState();
}

class _TutorialModalState extends State<TutorialModal>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  late final AnimationController _animController;
  int _currentPage = 0;

  static const int _totalPages = 4;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _completeOrSkip(SettingsProvider settings) {
    if (settings.vibrationEnabled) {
      HapticService.selectionClick();
    }
    settings.hasSeenTutorial = true;
    Navigator.of(context).pop();
  }

  void _goToPage(int page, SettingsProvider settings) {
    if (settings.vibrationEnabled) {
      HapticService.selectionClick();
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final strings = settings.strings;
    final isLowQuality = settings.graphicsQuality == GraphicsQuality.low;
    final reducedMotion = settings.reducedMotion;

    if (reducedMotion && _animController.isAnimating) {
      _animController.stop();
    } else if (!reducedMotion && !_animController.isAnimating) {
      _animController.repeat();
    }

    final steps = _buildSteps(strings);

    final cardContent = Container(
      key: const Key('tutorial_modal'),
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
      decoration: BoxDecoration(
        color: const Color(0xFF0C1626).withValues(alpha: isLowQuality ? 0.98 : 0.94),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFF233B5E),
          width: 1.2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x3300E5FF),
            blurRadius: 32,
            spreadRadius: -4,
          ),
          BoxShadow(
            color: Color(0xB3000000),
            blurRadius: 28,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Top Bar: Badge & Skip ───────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFF13243B),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    color: const Color(0x408CEFFF),
                    width: 0.9,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF8CEFFF),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${strings.tutorialBadge} · ${_currentPage + 1}/$_totalPages',
                      style: GoogleFonts.orbitron(
                        color: const Color(0xFF8CEFFF),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('tutorial_skip_button'),
                onPressed: () => _completeOrSkip(settings),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF9BACCA),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  strings.tutorialSkip,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ── Step Content PageView ───────────────────────────────────────
          SizedBox(
            height: 318,
            child: PageView.builder(
              controller: _pageController,
              itemCount: steps.length,
              onPageChanged: (index) {
                setState(() => _currentPage = index);
              },
              itemBuilder: (context, index) {
                final step = steps[index];
                return Column(
                  children: [
                    // Animated Vector Illustration
                    Container(
                      height: 158,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF070F1C),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFF172943),
                          width: 1.0,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(17),
                        child: AnimatedBuilder(
                          animation: _animController,
                          builder: (context, _) {
                            return CustomPaint(
                              painter: _TutorialIllustrationPainter(
                                stepIndex: index,
                                progress: reducedMotion ? 0.25 : _animController.value,
                                accentColor: step.accent,
                              ),
                              size: Size.infinite,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Accent Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: step.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(
                          color: step.accent.withValues(alpha: 0.38),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        step.pill,
                        style: GoogleFonts.inter(
                          color: step.accent,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Title
                    Text(
                      step.title,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.orbitron(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Body Description
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Text(
                          step.body,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            color: const Color(0xFFAAB8D0),
                            fontSize: 13,
                            height: 1.48,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          const SizedBox(height: 12),

          // ── Page Indicator Dots ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_totalPages, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: isActive ? 22 : 6,
                decoration: BoxDecoration(
                  color: isActive
                      ? const Color(0xFF8CEFFF)
                      : const Color(0xFF233856),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: isActive
                      ? const [
                          BoxShadow(
                            color: Color(0x668CEFFF),
                            blurRadius: 8,
                          ),
                        ]
                      : null,
                ),
              );
            }),
          ),
          const SizedBox(height: 18),

          // ── Navigation Buttons ──────────────────────────────────────────
          Row(
            children: [
              if (_currentPage > 0) ...[
                Expanded(
                  flex: 2,
                  child: OutlinedButton(
                    key: const Key('tutorial_back_button'),
                    onPressed: () => _goToPage(_currentPage - 1, settings),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFAAB8D0),
                      side: const BorderSide(color: Color(0xFF233B5E)),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      strings.tutorialBack,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 3,
                child: ElevatedButton(
                  key: Key(
                    _currentPage == _totalPages - 1
                        ? 'tutorial_start_button'
                        : 'tutorial_next_button',
                  ),
                  onPressed: () {
                    if (_currentPage < _totalPages - 1) {
                      _goToPage(_currentPage + 1, settings);
                    } else {
                      _completeOrSkip(settings);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E5FF),
                    foregroundColor: const Color(0xFF050B16),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    _currentPage == _totalPages - 1
                        ? strings.tutorialStart
                        : strings.tutorialNext,
                    style: GoogleFonts.orbitron(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Material(
            color: Colors.transparent,
            child: isLowQuality
                ? cardContent
                : ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: cardContent,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  List<_TutorialStepData> _buildSteps(AppStrings strings) {
    return [
      _TutorialStepData(
        pill: strings.tutorialStep1Pill,
        title: strings.tutorialStep1Title,
        body: strings.tutorialStep1Body,
        accent: const Color(0xFF00E5FF),
      ),
      _TutorialStepData(
        pill: strings.tutorialStep2Pill,
        title: strings.tutorialStep2Title,
        body: strings.tutorialStep2Body,
        accent: const Color(0xFFFFD600),
      ),
      _TutorialStepData(
        pill: strings.tutorialStep3Pill,
        title: strings.tutorialStep3Title,
        body: strings.tutorialStep3Body,
        accent: const Color(0xFFB388FF),
      ),
      _TutorialStepData(
        pill: strings.tutorialStep4Pill,
        title: strings.tutorialStep4Title,
        body: strings.tutorialStep4Body,
        accent: const Color(0xFF00E676),
      ),
    ];
  }
}

class _TutorialStepData {
  final String pill;
  final String title;
  final String body;
  final Color accent;

  const _TutorialStepData({
    required this.pill,
    required this.title,
    required this.body,
    required this.accent,
  });
}

/// Custom vector painter that draws clean animated space diagrams
/// for each of the 4 tutorial steps.
class _TutorialIllustrationPainter extends CustomPainter {
  final int stepIndex;
  final double progress;
  final Color accentColor;

  const _TutorialIllustrationPainter({
    required this.stepIndex,
    required this.progress,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    _drawStarfield(canvas, size);
    switch (stepIndex) {
      case 0:
        _paintOrbitAndLaunch(canvas, size);
      case 1:
        _paintComboLeap(canvas, size);
      case 2:
        _paintPowerUpsAndHazard(canvas, size);
      case 3:
        _paintModesAndHangar(canvas, size);
    }
  }

  void _drawStarfield(Canvas canvas, Size size) {
    final starPaint = Paint()..color = const Color(0x4DFFFFFF);
    const stars = [
      Offset(0.12, 0.22),
      Offset(0.28, 0.78),
      Offset(0.48, 0.16),
      Offset(0.72, 0.28),
      Offset(0.86, 0.74),
      Offset(0.92, 0.20),
      Offset(0.18, 0.55),
      Offset(0.62, 0.84),
    ];
    for (int i = 0; i < stars.length; i++) {
      final pos = Offset(stars[i].dx * size.width, stars[i].dy * size.height);
      final r = (i % 2 == 0) ? 1.3 : 0.9;
      canvas.drawCircle(pos, r, starPaint);
    }
  }

  void _paintOrbitAndLaunch(Canvas canvas, Size size) {
    final p1 = Offset(size.width * 0.28, size.height * 0.62);
    final p2 = Offset(size.width * 0.74, size.height * 0.34);
    const r1 = 28.0;
    const r2 = 22.0;

    // Target planet
    _drawPlanet(canvas, p2, 14, const Color(0xFFB388FF));
    canvas.drawCircle(
      p2,
      r2,
      Paint()
        ..color = const Color(0x4DB388FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Current planet & orbit ring
    _drawPlanet(canvas, p1, 17, const Color(0xFF00E5FF));
    canvas.drawCircle(
      p1,
      r1,
      Paint()
        ..color = const Color(0x8000E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Dashed launch trajectory tangent
    final dashPaint = Paint()
      ..color = const Color(0x998CEFFF)
      ..strokeWidth = 1.8
      ..style = PaintingStyle.stroke;
    final launchStart = Offset(p1.dx + r1 * 0.55, p1.dy - r1 * 0.82);
    _drawDashedLine(canvas, launchStart, p2, dashPaint);

    // Animated orbiting satellite
    final angle = progress * 2 * pi;
    final satPos = Offset(p1.dx + cos(angle) * r1, p1.dy + sin(angle) * r1);
    _drawSatellite(canvas, satPos, const Color(0xFF8CEFFF));
  }

  void _paintComboLeap(Canvas canvas, Size size) {
    final p1 = Offset(size.width * 0.20, size.height * 0.68);
    final pSkip = Offset(size.width * 0.50, size.height * 0.52);
    final pTarget = Offset(size.width * 0.80, size.height * 0.32);

    _drawPlanet(canvas, p1, 13, const Color(0xFF00E5FF));
    _drawPlanet(canvas, pSkip, 11, const Color(0xFF4C6282));
    _drawPlanet(canvas, pTarget, 15, const Color(0xFFFFD600));

    // Curved leap arc over middle planet
    final path = Path()
      ..moveTo(p1.dx, p1.dy - 16)
      ..quadraticBezierTo(size.width * 0.42, size.height * 0.14, pTarget.dx - 10, pTarget.dy - 6);

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xCCFFD600)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    // Moving satellite along bezier approximation
    final t = (progress * 1.4) % 1.0;
    final omt = 1.0 - t;
    final ctrl = Offset(size.width * 0.42, size.height * 0.14);
    final start = Offset(p1.dx, p1.dy - 16);
    final end = Offset(pTarget.dx - 10, pTarget.dy - 6);
    final pos = Offset(
      omt * omt * start.dx + 2 * omt * t * ctrl.dx + t * t * end.dx,
      omt * omt * start.dy + 2 * omt * t * ctrl.dy + t * t * end.dy,
    );
    _drawSatellite(canvas, pos, const Color(0xFFFFD600));
  }

  void _paintPowerUpsAndHazard(Canvas canvas, Size size) {
    final pLeft = Offset(size.width * 0.32, size.height * 0.52);
    final pRight = Offset(size.width * 0.68, size.height * 0.52);

    // Left: Power-up orbit
    _drawPlanet(canvas, pLeft, 15, const Color(0xFF00E5FF));
    canvas.drawCircle(
      pLeft,
      29,
      Paint()
        ..color = const Color(0x6600E5FF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final orbAngle = progress * 2 * pi;
    final orbPos = Offset(pLeft.dx + cos(orbAngle) * 29, pLeft.dy + sin(orbAngle) * 29);
    canvas.drawCircle(orbPos, 5.5, Paint()..color = const Color(0xFF00E676));
    canvas.drawCircle(
      orbPos,
      9,
      Paint()
        ..color = const Color(0x4D00E676)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Right: Hazard arc
    _drawPlanet(canvas, pRight, 15, const Color(0xFFB388FF));
    final hazardStart = -pi / 2 + progress * 2 * pi;
    canvas.drawArc(
      Rect.fromCircle(center: pRight, radius: 29),
      hazardStart,
      1.85,
      false,
      Paint()
        ..color = const Color(0xFFFF4D6D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintModesAndHangar(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    _drawPlanet(canvas, center, 22, const Color(0xFF00E676));

    // Tilted neon ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.35);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 88, height: 30),
      Paint()
        ..color = const Color(0x998CEFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    final moonAngle = progress * 2 * pi;
    final moonPos = Offset(cos(moonAngle) * 44, sin(moonAngle) * 15);
    _drawSatellite(canvas, moonPos, const Color(0xFF8CEFFF));
    canvas.restore();
  }

  void _drawPlanet(Canvas canvas, Offset center, double radius, Color color) {
    canvas.drawCircle(
      center,
      radius * 1.45,
      Paint()
        ..color = color.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.35),
          colors: [
            Colors.white.withValues(alpha: 0.9),
            color,
            color.withValues(alpha: 0.45),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  void _drawSatellite(Canvas canvas, Offset pos, Color color) {
    canvas.drawCircle(
      pos,
      9,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(pos, 4.5, Paint()..color = Colors.white);
    canvas.drawCircle(
      pos,
      5.5,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashLen = 6.0;
    const gapLen = 5.0;
    final total = (end - start).distance;
    final dir = (end - start) / total;
    double d = 0;
    while (d < total) {
      final s = start + dir * d;
      final e = start + dir * min(d + dashLen, total);
      canvas.drawLine(s, e, paint);
      d += dashLen + gapLen;
    }
  }

  @override
  bool shouldRepaint(covariant _TutorialIllustrationPainter oldDelegate) {
    return oldDelegate.stepIndex != stepIndex ||
        oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}
