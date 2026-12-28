import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/certificate_model.dart';

/// Widget sertifikat vektor yang mereplikasi desain Sertifikat Penghargaan ByteBase
/// dengan nama penerima otomatis dari profil pengguna dan deskripsi dinamis per modul & game level.
class ByteBaseCertificateCard extends StatelessWidget {
  final CertificateItem certificate;
  final String recipientName;
  final bool showBorderShadow;

  const ByteBaseCertificateCard({
    super.key,
    required this.certificate,
    required this.recipientName,
    this.showBorderShadow = true,
  });

  static const Color _creamBg = Color(0xFFF6EFDB);
  static const Color _titleBlue = Color(0xFF16538A);
  static const Color _inkBlack = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    final displayName =
        recipientName.trim().isNotEmpty ? recipientName.trim().toUpperCase() : 'LEARNER BYTEBASE';

    return AspectRatio(
      aspectRatio: 1.414,
      child: Container(
        decoration: BoxDecoration(
          color: _creamBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFD6C79C).withValues(alpha: 0.7),
            width: 1,
          ),
          boxShadow: showBorderShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.14),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final scale = w / 600.0;

            return Stack(
              fit: StackFit.expand,
              children: [
                // Background ornament waves (top-left, top-right, bottom-left, bottom-right)
                CustomPaint(
                  painter: _CertificateWavesPainter(),
                ),

                // Main certificate content
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: w * 0.13,
                    vertical: h * 0.085,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // SERTIFIKAT
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'S E R T I F I K A T',
                          style: GoogleFonts.cinzel(
                            fontSize: 33 * scale,
                            fontWeight: FontWeight.w500,
                            color: _titleBlue,
                            letterSpacing: 4.0 * scale,
                            height: 1.05,
                          ),
                        ),
                      ),
                      SizedBox(height: 3 * scale),

                      // PENGHARGAAN
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'P E N G H A R G A A N',
                          style: GoogleFonts.cinzel(
                            fontSize: 17 * scale,
                            fontWeight: FontWeight.w600,
                            color: _inkBlack,
                            letterSpacing: 3.5 * scale,
                            height: 1.1,
                          ),
                        ),
                      ),
                      SizedBox(height: 12 * scale),

                      // Gold rosette medal with ByteBase logo
                      _ByteBaseSealBadge(size: 86 * scale),
                      SizedBox(height: 12 * scale),

                      // DIBERIKAN KEPADA:
                      Text(
                        'DIBERIKAN KEPADA:',
                        style: GoogleFonts.cinzel(
                          fontSize: 9.5 * scale,
                          fontWeight: FontWeight.w600,
                          color: _inkBlack,
                          letterSpacing: 2.2 * scale,
                        ),
                      ),
                      SizedBox(height: 5 * scale),

                      // Recipient Name (from profile)
                      SizedBox(
                        width: double.infinity,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            displayName,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cinzel(
                              fontSize: 30 * scale,
                              fontWeight: FontWeight.w700,
                              color: _titleBlue,
                              letterSpacing: 1.6 * scale,
                              height: 1.1,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 7 * scale),

                      // Achievement description
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10 * scale),
                        child: Text(
                          certificate.achievementText,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.lora(
                            fontSize: 9.2 * scale,
                            fontWeight: FontWeight.w600,
                            color: _inkBlack.withValues(alpha: 0.9),
                            height: 1.38,
                          ),
                        ),
                      ),
                      SizedBox(height: 12 * scale),

                      // Signature stroke
                      SizedBox(
                        width: 68 * scale,
                        height: 26 * scale,
                        child: CustomPaint(
                          painter: _SignaturePainter(),
                        ),
                      ),
                      SizedBox(height: 2 * scale),

                      // BYTEBASE TEAM
                      Text(
                        'BYTEBASE TEAM',
                        style: GoogleFonts.cinzel(
                          fontSize: 9 * scale,
                          fontWeight: FontWeight.w700,
                          color: _titleBlue,
                          letterSpacing: 1.3 * scale,
                        ),
                      ),
                    ],
                  ),
                ),

                // Subtle certificate code in bottom corner
                Positioned(
                  left: 16 * scale,
                  bottom: 10 * scale,
                  child: Text(
                    'NO: BB-SQL-L${certificate.level.toString().padLeft(2, '0')}',
                    style: GoogleFonts.cinzel(
                      fontSize: 6.5 * scale,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF475569).withValues(alpha: 0.7),
                      letterSpacing: 0.8 * scale,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ByteBaseSealBadge extends StatelessWidget {
  final double size;

  const _ByteBaseSealBadge({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.12,
      child: CustomPaint(
        painter: _SealBadgePainter(),
        child: Align(
          alignment: const Alignment(0, -0.14),
          child: SizedBox(
            width: size * 0.62,
            height: size * 0.62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '<',
                      style: TextStyle(
                        fontSize: size * 0.12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1,
                      ),
                    ),
                    Icon(
                      Icons.storage_rounded,
                      color: Colors.white,
                      size: size * 0.27,
                    ),
                    Text(
                      '/>',
                      style: TextStyle(
                        fontSize: size * 0.1,
                        fontWeight: FontWeight.w800,
                        color: Colors.white.withValues(alpha: 0.9),
                        height: 1,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: size * 0.015),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'ByteBase',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: size * 0.125,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.2,
                      height: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SealBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.42;
    final outerR = size.width * 0.46;

    // Ribbon tails
    final ribbonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFC89B3C), Color(0xFFF3DE9B), Color(0xFFC9A043)],
      ).createShader(Rect.fromLTWH(0, cy, size.width, size.height - cy));

    final leftTail = Path()
      ..moveTo(cx - outerR * 0.48, cy + outerR * 0.55)
      ..lineTo(cx - outerR * 0.72, size.height)
      ..lineTo(cx - outerR * 0.32, size.height * 0.87)
      ..lineTo(cx - outerR * 0.05, size.height)
      ..lineTo(cx - outerR * 0.02, cy + outerR * 0.65)
      ..close();

    final rightTail = Path()
      ..moveTo(cx + outerR * 0.48, cy + outerR * 0.55)
      ..lineTo(cx + outerR * 0.72, size.height)
      ..lineTo(cx + outerR * 0.32, size.height * 0.87)
      ..lineTo(cx + outerR * 0.05, size.height)
      ..lineTo(cx + outerR * 0.02, cy + outerR * 0.65)
      ..close();

    canvas.drawPath(leftTail, ribbonPaint);
    canvas.drawPath(rightTail, ribbonPaint);

    // Subtle shadow behind rosette
    canvas.drawCircle(
      Offset(cx, cy + outerR * 0.08),
      outerR * 0.96,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.14)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // Gold scalloped rosette
    final rosettePath = Path();
    const teeth = 16;
    for (int i = 0; i <= teeth * 2; i++) {
      final angle = (i * math.pi) / teeth - math.pi / 2;
      final r = i.isEven ? outerR : outerR * 0.86;
      final x = cx + r * math.cos(angle);
      final y = cy + r * math.sin(angle);
      if (i == 0) {
        rosettePath.moveTo(x, y);
      } else {
        rosettePath.lineTo(x, y);
      }
    }
    rosettePath.close();

    final goldPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.4),
        radius: 1.1,
        colors: const [
          Color(0xFFFDF0BA),
          Color(0xFFD9AE54),
          Color(0xFF9F7122),
          Color(0xFFE5C46E),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: outerR));

    canvas.drawPath(rosettePath, goldPaint);

    // Inner blue metallic circle
    final innerR = outerR * 0.72;
    final bluePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.35),
        radius: 1.0,
        colors: const [
          Color(0xFF7FA6F7),
          Color(0xFF3E63B8),
          Color(0xFF284388),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: innerR));

    canvas.drawCircle(Offset(cx, cy), innerR, bluePaint);
    canvas.drawCircle(
      Offset(cx, cy),
      innerR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerR * 0.055
        ..color = const Color(0xFFF4DC93),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SignaturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = (w / 42).clamp(1.0, 2.2)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(w * 0.08, h * 0.85)
      ..cubicTo(w * 0.14, h * 0.25, w * 0.28, h * 0.15, w * 0.34, h * 0.45)
      ..cubicTo(w * 0.39, h * 0.65, w * 0.56, h * 0.12, w * 0.74, h * 0.10)
      ..cubicTo(w * 0.90, h * 0.08, w * 0.94, h * 0.48, w * 0.72, h * 0.58);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CertificateWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final goldStroke = Paint()
      ..color = const Color(0xFFE7B83C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.008;

    final blueDarkGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF424A9E), Color(0xFF6B77D1)],
    );

    final purpleSoftGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF8390E2), Color(0xFF53599A)],
    );

    final goldGrad = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFFF7E286), Color(0xFFD5A631)],
    );

    // Top-left wave ribbons
    final tlGold = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.16, 0)
      ..quadraticBezierTo(w * 0.09, h * 0.14, 0, h * 0.34)
      ..close();
    canvas.drawPath(
      tlGold,
      Paint()..shader = goldGrad.createShader(Rect.fromLTWH(0, 0, w * 0.2, h * 0.4)),
    );

    final tlBlue = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.125, 0)
      ..cubicTo(w * 0.11, h * 0.14, w * 0.04, h * 0.20, 0, h * 0.32)
      ..close();
    canvas.drawPath(
      tlBlue,
      Paint()..shader = blueDarkGrad.createShader(Rect.fromLTWH(0, 0, w * 0.15, h * 0.35)),
    );

    final tlSoft = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.085, 0)
      ..cubicTo(w * 0.07, h * 0.11, w * 0.03, h * 0.18, 0, h * 0.25)
      ..close();
    canvas.drawPath(
      tlSoft,
      Paint()..shader = purpleSoftGrad.createShader(Rect.fromLTWH(0, 0, w * 0.1, h * 0.3)),
    );

    // Top-right wave ribbons
    final trGold = Path()
      ..moveTo(w, 0)
      ..lineTo(w * 0.84, 0)
      ..quadraticBezierTo(w * 0.91, h * 0.14, w, h * 0.34)
      ..close();
    canvas.drawPath(
      trGold,
      Paint()..shader = goldGrad.createShader(Rect.fromLTWH(w * 0.8, 0, w * 0.2, h * 0.4)),
    );

    final trBlue = Path()
      ..moveTo(w, 0)
      ..lineTo(w * 0.875, 0)
      ..cubicTo(w * 0.89, h * 0.14, w * 0.96, h * 0.20, w, h * 0.32)
      ..close();
    canvas.drawPath(
      trBlue,
      Paint()..shader = blueDarkGrad.createShader(Rect.fromLTWH(w * 0.85, 0, w * 0.15, h * 0.35)),
    );

    // Bottom-left wave ribbons
    final blGold = Path()
      ..moveTo(0, h * 0.56)
      ..cubicTo(w * 0.08, h * 0.72, w * 0.13, h * 0.89, w * 0.28, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      blGold,
      Paint()..shader = goldGrad.createShader(Rect.fromLTWH(0, h * 0.55, w * 0.3, h * 0.45)),
    );

    final blBlue = Path()
      ..moveTo(0, h * 0.62)
      ..cubicTo(w * 0.06, h * 0.76, w * 0.11, h * 0.90, w * 0.24, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      blBlue,
      Paint()..shader = blueDarkGrad.createShader(Rect.fromLTWH(0, h * 0.6, w * 0.25, h * 0.4)),
    );

    // Bottom-right wave ribbons
    final brBlue = Path()
      ..moveTo(w, h * 0.64)
      ..cubicTo(w * 0.85, h * 0.72, w * 0.72, h * 0.88, w * 0.52, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
      brBlue,
      Paint()..shader = purpleSoftGrad.createShader(Rect.fromLTWH(w * 0.5, h * 0.6, w * 0.5, h * 0.4)),
    );

    // Sweeping bottom gold curves
    final bottomCurve1 = Path()
      ..moveTo(w * 0.14, h)
      ..cubicTo(w * 0.30, h * 0.89, w * 0.46, h * 0.98, w * 0.66, h * 0.84)
      ..cubicTo(w * 0.78, h * 0.75, w * 0.90, h * 0.73, w, h * 0.69);
    canvas.drawPath(bottomCurve1, goldStroke);

    final bottomCurve2 = Path()
      ..moveTo(w * 0.44, h)
      ..cubicTo(w * 0.58, h * 0.90, w * 0.72, h * 0.86, w * 0.88, h * 0.95)
      ..lineTo(w, h);
    canvas.drawPath(
      bottomCurve2,
      goldStroke..strokeWidth = w * 0.0055,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
