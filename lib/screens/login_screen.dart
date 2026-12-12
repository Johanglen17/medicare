import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Helper method to sync user data to Firestore users/{uid}
  Future<void> _ensureFirestoreUserDoc(User user) async {
    try {
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final doc = await userRef.get();

      if (!doc.exists) {
        await userRef.set({
          'uid': user.uid,
          'email': user.email,
          'role': 'caretaker',
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      // Log but don't block login - user doc can be created later
      debugPrint('Failed to create user doc: $e');
    }
  }

  // Login handler
  Future<void> _login() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final credential = await FirebaseAuth.instance
            .signInWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            );

        if (credential.user != null) {
          await _ensureFirestoreUserDoc(credential.user!);
        }

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message ?? 'Authentication failed'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  // Sign up handler (creates account + firestore doc)
  Future<void> _signUp() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: _emailController.text.trim(),
              password: _passwordController.text.trim(),
            );

        if (credential.user != null) {
          await _ensureFirestoreUserDoc(credential.user!);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Account created successfully! Redirecting...'),
            ),
          );
          Navigator.pushReplacementNamed(context, '/dashboard');
        }
      } on FirebaseAuthException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.message ?? 'Sign up failed'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  // Password reset email handler
  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your email first')),
      );
      return;
    }

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Password reset link sent to $email')),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message ?? 'Could not send reset email')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8FD),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: desktop
            ? Row(
                children: [
                  Expanded(flex: 11, child: _welcomePanel(context)),
                  Expanded(
                    flex: 11,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEFDFF),
                        borderRadius: BorderRadius.horizontal(
                          left: Radius.circular(88),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x1831125D),
                            blurRadius: 38,
                            offset: Offset(-10, 0),
                          ),
                        ],
                      ),
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            vertical: 26,
                            horizontal: 34,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 470),
                            child: _loginForm(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF3EAFE),
                      Color(0xFFFAF8FD),
                      Color(0xFFFFF7FC),
                    ],
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      24,
                      26,
                      24,
                      MediaQuery.viewInsetsOf(context).bottom + 24,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: _loginForm(),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _welcomePanel(BuildContext context) => Stack(
    clipBehavior: Clip.hardEdge,
    children: [
      const Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6D35D4), Color(0xFF9A60EF), Color(0xFFE995E0)],
            ),
          ),
        ),
      ),
      Positioned(
        right: -115,
        top: -165,
        child: Container(
          width: 390,
          height: 390,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .08),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Positioned(
        left: -105,
        bottom: 90,
        child: Container(
          width: 520,
          height: 520,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .07),
            shape: BoxShape.circle,
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(50, 36, 30, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _RibbonMark(size: 58),
                const SizedBox(width: 14),
                const Text(
                  'Caretaker\nPortal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    height: 1.08,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 58),
            const Text(
              'Training & Support\nfor Better Care',
              style: TextStyle(
                color: Colors.white,
                fontSize: 38,
                height: 1.18,
                fontWeight: FontWeight.w800,
                letterSpacing: -.7,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Access curated training materials and\nresources anytime, anywhere.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: .84),
                fontSize: 18,
                height: 1.5,
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: double.infinity,
                height: MediaQuery.sizeOf(context).height * .55,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      bottom: 0,
                      child: Container(
                        width: 460,
                        height: 260,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(180),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Transform.scale(
                        scale: 1.35,
                        alignment: Alignment.topCenter,
                        child: Image.asset(
                          'assets/doctor.png',
                          fit: BoxFit.contain,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 20,
                      top: 25,
                      child: _decorIcon(Icons.smart_display_rounded),
                    ),
                    Positioned(
                      right: 24,
                      top: 0,
                      child: _decorIcon(Icons.menu_book_rounded),
                    ),
                    Positioned(
                      right: 20,
                      top: 125,
                      child: _decorIcon(Icons.workspace_premium_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _decorIcon(IconData icon) => Container(
    width: 74,
    height: 74,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .94),
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(
          color: Color(0x223B176F),
          blurRadius: 16,
          offset: Offset(0, 7),
        ),
      ],
    ),
    child: Icon(icon, size: 38, color: const Color(0xFF7C3AED)),
  );

  Widget _loginForm() => TweenAnimationBuilder<double>(
    duration: const Duration(milliseconds: 650),
    curve: Curves.easeOut,
    tween: Tween(begin: 0, end: 1),
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, (1 - value) * 12),
        child: child,
      ),
    ),
    child: Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _RibbonMark(size: 88, color: Color(0xFF7C3AED)),
          const SizedBox(height: 8),
          const Text(
            'Caretaker Portal',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 31,
              height: 1.15,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
              color: Color(0xFF17132D),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Sign in to access training materials',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Color(0xFF777386)),
          ),
          const SizedBox(height: 32),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [],
            enableIMEPersonalizedLearning: false,
            contextMenuBuilder: (context, state) => const SizedBox.shrink(),
            decoration: _fieldDecoration('Email', Icons.email_outlined),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your email';
              }
              return null;
            },
          ),
          const SizedBox(height: 15),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [],
            enableIMEPersonalizedLearning: false,
            contextMenuBuilder: (context, state) => const SizedBox.shrink(),
            onFieldSubmitted: (_) => _login(),
            decoration: _fieldDecoration('Password', Icons.lock_outline_rounded)
                .copyWith(
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFF777386),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter your password';
              }
              return null;
            },
          ),
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _resetPassword,
              child: const Text(
                'Forgot Password?',
                style: TextStyle(
                  color: Color(0xFF7C3AED),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: _isLoading ? null : _login,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 5,
                shadowColor: const Color(0x557C3AED),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Sign In',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 12),
                        Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 25),
          const Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFE5DDEF))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  'or continue with',
                  style: TextStyle(color: Color(0xFF777386), fontSize: 14),
                ),
              ),
              Expanded(child: Divider(color: Color(0xFFE5DDEF))),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _SocialButton(
                  icon: Icons.g_mobiledata,
                  label: 'Google',
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _SocialButton(
                  icon: Icons.apple,
                  label: 'Apple',
                  onTap: () {},
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              const Text(
                "Don't have an account? ",
                style: TextStyle(color: Color(0xFF777386), fontSize: 14),
              ),
              GestureDetector(
                onTap: _isLoading ? null : _signUp,
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: Color(0xFF7C3AED),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  InputDecoration _fieldDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF51496B)),
        filled: true,
        fillColor: const Color(0xFFF1EDF8),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 19,
          horizontal: 18,
        ),
        labelStyle: const TextStyle(color: Color(0xFF777386)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF9B65EA), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      );
}

class _RibbonMark extends StatelessWidget {
  final double size;
  final Color color;
  const _RibbonMark({this.size = 60, this.color = const Color(0xFFFFFFFF)});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CustomPaint(painter: _RibbonPainter(color)),
  );
}

class _RibbonPainter extends CustomPainter {
  final Color color;
  const _RibbonPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .19
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    path.moveTo(size.width * .32, size.height * .1);
    path.cubicTo(
      size.width * .1,
      size.height * .18,
      size.width * .18,
      size.height * .46,
      size.width * .48,
      size.height * .68,
    );
    path.cubicTo(
      size.width * .71,
      size.height * .84,
      size.width * .8,
      size.height * .88,
      size.width * .89,
      size.height * .95,
    );
    canvas.drawPath(path, paint);
    final second = Path()
      ..moveTo(size.width * .68, size.height * .1)
      ..cubicTo(
        size.width * .9,
        size.height * .18,
        size.width * .82,
        size.height * .46,
        size.width * .52,
        size.height * .68,
      )
      ..lineTo(size.width * .18, size.height * .94);
    canvas.drawPath(second, paint);
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SocialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 58,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE9E2F1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 25,
                color: label == 'Google'
                    ? const Color(0xFF4285F4)
                    : const Color(0xFF17132D),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF17132D),
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
