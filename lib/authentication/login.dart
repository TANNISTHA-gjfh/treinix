import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../views/train.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  String? _emailError;
  String? _passwordError;

  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  bool _validateEmail(String value) {
    if (value.isEmpty) {
      setState(() => _emailError = 'EMAIL ADDRESS IS REQUIRED');
      return false;
    }
    if (!_emailRegex.hasMatch(value)) {
      setState(() => _emailError = 'ENTER A VALID EMAIL (e.g. user@example.com)');
      return false;
    }
    setState(() => _emailError = null);
    return true;
  }

  bool _validatePassword(String value) {
    if (value.isEmpty) {
      setState(() => _passwordError = 'PASSWORD IS REQUIRED');
      return false;
    }
    if (value.length != 7) {
      setState(() => _passwordError = 'PASSWORD MUST BE EXACTLY 7 CHARACTERS');
      return false;
    }
    final hasLetter = value.contains(RegExp(r'[a-zA-Z]'));
    final hasDigit = value.contains(RegExp(r'[0-9]'));
    if (!hasLetter || !hasDigit) {
      setState(() => _passwordError = 'PASSWORD MUST MIX LETTERS & NUMBERS (e.g. abc1234)');
      return false;
    }
    setState(() => _passwordError = null);
    return true;
  }

  void _login() async {
    final email = _usernameController.text.trim();
    final password = _passwordController.text;

    final emailOk = _validateEmail(email);
    final passwordOk = _validatePassword(password);

    if (!emailOk || !passwordOk) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('sessionToken', 'dummy_session_token_xyz');
    await prefs.setInt('loginTimestampMs', DateTime.now().millisecondsSinceEpoch);

    String displayName = email.split('@')[0].toUpperCase();
    await prefs.setString('userName', displayName);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const TrainScreen()),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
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
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF150000),
                  Color(0xFF050505),
                  Colors.black,
                ],
                stops: [0.0, 0.28, 1.0],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CustomPaint(
              size: Size(w, 80),
              painter: _BottomRedPainter(),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: (w * 0.08).clamp(24.0, 48.0)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(height: h * 0.06),
                    Text(
                      "TREINIX",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFFF1010),
                        fontSize: (w * 0.1).clamp(32.0, 48.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 9,
                        height: 1,
                      ),
                    ),
                    SizedBox(height: h * 0.07),
                    Text(
                      "WELCOME BACK,",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: (w * 0.1).clamp(32.0, 42.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "ATHLETE",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFFF1010),
                        fontSize: (w * 0.1).clamp(32.0, 42.0),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "PRECISION TRAINING STARTS HERE",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFF777783),
                        fontSize: (w * 0.035).clamp(12.0, 16.0),
                        fontWeight: FontWeight.w800,
                        letterSpacing: 3.2,
                      ),
                    ),
                    SizedBox(height: h * 0.06),
                    _InputLabel(text: "EMAIL ADDRESS"),
                    const SizedBox(height: 8),
                    _TreinixTextField(
                      controller: _usernameController,
                      hintText: "ENTER YOUR EMAIL",
                      icon: Icons.mail_outline,
                      obscureText: false,
                      keyboardType: TextInputType.emailAddress,
                      hasError: _emailError != null,
                    ),
                    if (_emailError != null) _FieldError(message: _emailError!),
                    SizedBox(height: _emailError != null ? 12 : 20),
                    _InputLabel(text: "PASSWORD"),
                    const SizedBox(height: 8),
                    _TreinixTextField(
                      controller: _passwordController,
                      hintText: "••••••••",
                      icon: Icons.lock_outline,
                      obscureText: true,
                      hasError: _passwordError != null,
                    ),
                    if (_passwordError != null) _FieldError(message: _passwordError!),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {},
                        child: const Text(
                          "FORGOT PASSWORD?",
                          style: TextStyle(
                            color: Color(0xFFFF1010),
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.04),
                    SizedBox(
                      width: double.infinity,
                      height: (h * 0.09).clamp(64.0, 88.0),
                      child: ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: const Color(0xFFFF1010),
                          foregroundColor: Colors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "LOGIN",
                              style: TextStyle(
                                fontSize: (w * 0.06).clamp(18.0, 24.0),
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(width: 14),
                            const Icon(
                              Icons.arrow_forward,
                              size: 28,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: h * 0.05),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFF24242A),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: const Text(
                              "OR CONTINUE WITH",
                              style: TextStyle(
                                color: Color(0xFF5F5F6A),
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.6,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFF24242A),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: h * 0.04),
                    Row(
                      children: [
                        Expanded(
                          child: _SocialButton(
                            iconText: "G",
                            text: "GOOGLE",
                            onTap: () {},
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: _SocialButton(
                            iconText: "iOS",
                            text: "APPLE",
                            onTap: () {},
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: h * 0.05),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        const Text(
                          "Don't have an account?",
                          style: TextStyle(
                            color: Color(0xFF8A8A94),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {},
                          child: const Text(
                            "Sign Up",
                            style: TextStyle(
                              color: Color(0xFFFF1010),
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: h * 0.1),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InputLabel extends StatelessWidget {
  final String text;
  const _InputLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFFA0A0AA),
          fontSize: 13,
          fontWeight: FontWeight.w900,
          letterSpacing: 2.1,
        ),
      ),
    );
  }
}

class _FieldError extends StatelessWidget {
  final String message;
  const _FieldError({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Color(0xFFFF1010),
            size: 14,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFFF1010),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TreinixTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool hasError;

  const _TreinixTextField({
    required this.controller,
    required this.hintText,
    required this.icon,
    required this.obscureText,
    this.keyboardType,
    this.hasError = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      height: (size.height * 0.09).clamp(64.0, 80.0),
      decoration: BoxDecoration(
        color: hasError ? const Color(0xFF2A0A0A) : const Color(0xFF1C1C1C),
        border: Border(
          bottom: BorderSide(
            color: hasError ? const Color(0xFFFF1010) : const Color(0xFF2E2E32),
            width: 2,
          ),
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        cursorColor: const Color(0xFFFF1010),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 2,
        ),
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 18, right: 10),
            child: Icon(
              icon,
              color: hasError ? const Color(0xFFFF1010) : const Color(0xFF5E5E68),
              size: 26,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 60,
          ),
          hintText: hintText,
          hintStyle: const TextStyle(
            color: Color(0xFF555562),
            fontSize: 18,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.2,
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final String iconText;
  final String text;
  final VoidCallback onTap;

  const _SocialButton({
    required this.iconText,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Container(
        height: (size.height * 0.1).clamp(64.0, 88.0),
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border.all(
            color: const Color(0xFF303036),
            width: 1.4,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              iconText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(width: 14),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomRedPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final darkPaint = Paint()
      ..color = const Color(0xFF120000)
      ..strokeWidth = 14;

    final redPaint = Paint()
      ..color = const Color(0xFFFF1010)
      ..strokeWidth = 14;

    final glowPaint = Paint()
      ..color = const Color(0xFFFF1010).withOpacity(0.25)
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(0, size.height - 8),
      Offset(size.width, size.height - 8),
      darkPaint,
    );

    canvas.drawLine(
      Offset(0, size.height - 8),
      Offset(size.width * 0.33, size.height - 8),
      redPaint,
    );

    canvas.drawLine(
      Offset(size.width * 0.5, 0),
      Offset(size.width * 0.5, size.height * 0.8),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}