import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'authentication/login.dart';
import 'views/train.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 0.34).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();

    Timer(const Duration(seconds: 2), () async {
      final prefs = await SharedPreferences.getInstance();
      final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

      if (!mounted) return;
      if (isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TrainScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final w = size.width;
    final h = size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -0.15),
                radius: 0.9,
                colors: [
                  Color(0xFF1A1A1A),
                  Color(0xFF070707),
                  Colors.black,
                ],
              ),
            ),
          ),
          CustomPaint(
            size: size,
            painter: _TreinixBackgroundPainter(),
          ),
          Positioned(
            top: h * 0.46,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  "TREINIX",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFFFF5146),
                    fontSize: (w * 0.16).clamp(42.0, 72.0),
                    fontWeight: FontWeight.w900,
                    fontStyle: FontStyle.italic,
                    letterSpacing: 1.5,
                    height: 0.9,
                    shadows: const [
                      Shadow(
                        color: Colors.black,
                        offset: Offset(6, 6),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: h * 0.028),
                Container(
                  width: (w * 0.12).clamp(40.0, 60.0),
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5146),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: h * 0.155,
            left: w * 0.09,
            right: w * 0.09,
            child: Column(
              children: [
                AnimatedBuilder(
                  animation: _progressAnimation,
                  builder: (context, child) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(0),
                      child: Stack(
                        children: [
                          Container(
                            height: 5,
                            width: double.infinity,
                            color: const Color(0xFF383838),
                          ),
                          FractionallySizedBox(
                            widthFactor: _progressAnimation.value,
                            child: Container(
                              height: 5,
                              color: const Color(0xFFFF5146),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                SizedBox(height: h * 0.045),
                Text(
                  "P U S H  Y O U R  L I M I T S",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: (w * 0.038).clamp(12.0, 16.0),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 5,
                  ),
                ),
                SizedBox(height: h * 0.04),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.flash_on,
                      color: Color(0xFFFF5146),
                      size: 18,
                    ),
                    const SizedBox(width: 14),
                    Text(
                      "SYNCING PERFORMANCE DATA",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: (w * 0.035).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TreinixBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.10)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.035)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    final softPaint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final floorPaint = Paint()
      ..color = Colors.white.withOpacity(0.025)
      ..strokeWidth = 1;

    final redPaint = Paint()
      ..color = const Color(0xFFFF5146).withOpacity(0.18)
      ..strokeWidth = 1;

    final w = size.width;
    final h = size.height;

    final borderRect = Rect.fromLTWH(
      w * 0.052,
      h * 0.024,
      w * 0.896,
      h * 0.952,
    );
    canvas.drawRect(borderRect, borderPaint);

    final corner = w * 0.04;
    final bgPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 3;

    canvas.drawLine(Offset(w * 0.052, h * 0.024),
        Offset(w * 0.052 + corner, h * 0.024), bgPaint);
    canvas.drawLine(Offset(w * 0.948 - corner, h * 0.024),
        Offset(w * 0.948, h * 0.024), bgPaint);

    final path = Path();
    path.moveTo(w * 0.10, h * 0.15);
    path.lineTo(w * 0.18, h * 0.115);
    path.lineTo(w * 0.82, h * 0.115);
    path.lineTo(w * 0.90, h * 0.15);

    path.moveTo(w * 0.12, h * 0.17);
    path.lineTo(w * 0.22, h * 0.30);
    path.lineTo(w * 0.78, h * 0.30);
    path.lineTo(w * 0.88, h * 0.17);

    path.moveTo(w * 0.18, h * 0.32);
    path.lineTo(w * 0.25, h * 0.43);
    path.lineTo(w * 0.75, h * 0.43);
    path.lineTo(w * 0.82, h * 0.32);

    canvas.drawPath(path, linePaint);

    canvas.drawLine(
      Offset(w * 0.10, h * 0.16),
      Offset(w * 0.18, h * 0.55),
      softPaint,
    );
    canvas.drawLine(
      Offset(w * 0.90, h * 0.16),
      Offset(w * 0.82, h * 0.55),
      softPaint,
    );

    for (double y = h * 0.20; y < h * 0.48; y += h * 0.045) {
      canvas.drawLine(
        Offset(w * 0.18, y),
        Offset(w * 0.82, y),
        linePaint,
      );
    }

    final centerX = w / 2;
    final startY = h * 0.62;
    final endY = h * 0.92;

    for (int i = -7; i <= 7; i++) {
      final x = centerX + i * w * 0.035;
      canvas.drawLine(
        Offset(centerX, startY),
        Offset(x, endY),
        floorPaint,
      );
    }

    for (double y = startY; y <= endY; y += h * 0.022) {
      canvas.drawLine(
        Offset(w * 0.25, y),
        Offset(w * 0.75, y),
        floorPaint,
      );
    }

    canvas.drawLine(
      Offset(0, 1),
      Offset(w, 1),
      redPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}