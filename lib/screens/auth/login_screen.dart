import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import 'signup_screen.dart';
import '../main_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _loading = false;
  bool _passwordVisible = false;
  String? _errorMessage;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  static const Color primaryGreen = Color(0xFF004A23);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color surfaceBg = Color(0xFFF9F9FC);
  static const Color textDark = Color(0xFF1A1C1E);
  static const Color textVariant = Color(0xFF3F4940);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _errorMessage = null; });

    final result = await AuthService().signIn(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainDashboard()),
      );
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  Future<void> _onForgotPassword() async {
    final emailCtrl = TextEditingController(text: _emailCtrl.text);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset Password', style: GoogleFonts.lexend(fontWeight: FontWeight.w700, color: primaryGreen)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter your email and we\'ll send a reset link.', style: GoogleFonts.lexend(fontSize: 14, color: textVariant)),
            const SizedBox(height: 16),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.lexend(fontSize: 15),
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('Cancel', style: GoogleFonts.lexend(color: textVariant))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryGreen, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () async {
              final result = await AuthService().sendPasswordReset(emailCtrl.text.trim());
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(result.success ? 'Reset link sent! Check your inbox.' : (result.errorMessage ?? 'Error'), style: GoogleFonts.lexend()),
                backgroundColor: result.success ? primaryGreen : Colors.red.shade700,
              ));
            },
            child: Text('Send Link', style: GoogleFonts.lexend()),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceBg,
      body: Stack(
        children: [
          // Decorative background circles
          Positioned(top: -80, right: -80, child: _circle(200, primaryGreen.withOpacity(0.07))),
          Positioned(bottom: -60, left: -60, child: _circle(180, goldAccent.withOpacity(0.07))),
          Positioned(top: 160, left: -40, child: _circle(100, primaryGreen.withOpacity(0.04))),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 30),

                    // Logo mark
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 72, height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primaryGreen,
                              boxShadow: [BoxShadow(color: primaryGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
                            ),
                            child: const Icon(Icons.mosque, color: Colors.white, size: 36),
                          ),
                          const SizedBox(height: 14),
                          Text('Rafiq', style: GoogleFonts.lexend(fontSize: 28, fontWeight: FontWeight.w800, color: primaryGreen)),
                          Container(height: 3, width: 40, margin: const EdgeInsets.only(top: 6), decoration: BoxDecoration(color: goldAccent, borderRadius: BorderRadius.circular(4))),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    Text('Welcome Back', style: GoogleFonts.lexend(fontSize: 26, fontWeight: FontWeight.w700, color: textDark)),
                    const SizedBox(height: 4),
                    Text('Sign in to continue your journey', style: GoogleFonts.lexend(fontSize: 15, color: textVariant)),

                    const SizedBox(height: 32),

                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Email
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Email address', Icons.email_outlined),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) return 'Email is required';
                              if (!v.contains('@')) return 'Enter a valid email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Password
                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: !_passwordVisible,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Password', Icons.lock_outline).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_passwordVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: textVariant),
                                onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Password is required';
                              return null;
                            },
                          ),

                          const SizedBox(height: 10),

                          // Forgot password
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: _onForgotPassword,
                              child: Text('Forgot password?', style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w600, color: primaryGreen)),
                            ),
                          ),

                          // Error banner
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.red.shade200)),
                              child: Row(children: [
                                Icon(Icons.error_outline, color: Colors.red.shade700, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_errorMessage!, style: GoogleFonts.lexend(fontSize: 13, color: Colors.red.shade700))),
                              ]),
                            ),
                          ],

                          const SizedBox(height: 28),

                          // Sign In button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _onSignIn,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 4,
                                shadowColor: primaryGreen.withOpacity(0.35),
                              ),
                              child: _loading
                                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : Text('Sign In', style: GoogleFonts.lexend(fontSize: 17, fontWeight: FontWeight.w700)),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Divider
                          Row(children: [
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                            Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: GoogleFonts.lexend(color: textVariant, fontSize: 13))),
                            Expanded(child: Divider(color: Colors.grey.shade300)),
                          ]),

                          const SizedBox(height: 20),

                          // Sign up link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account? ", style: GoogleFonts.lexend(fontSize: 14, color: textVariant)),
                              GestureDetector(
                                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SignUpScreen())),
                                child: Text('Create one', style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w700, color: primaryGreen)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.lexend(fontSize: 14, color: textVariant),
      prefixIcon: Icon(icon, color: textVariant, size: 20),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: primaryGreen, width: 1.8)),
      errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.red.shade400)),
      focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.red.shade400, width: 1.8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
