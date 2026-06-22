import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../main_dashboard.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _groupCodeCtrl = TextEditingController();

  bool _loading = false;
  bool _passwordVisible = false;
  bool _confirmVisible = false;
  String? _errorMessage;
  String _pilgrimage = 'Umrah';
  String _nationality = 'Pakistan';
  int _passwordStrength = 0;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  static const Color primaryGreen = Color(0xFF004A23);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color surfaceBg = Color(0xFFF9F9FC);
  static const Color textDark = Color(0xFF1A1C1E);
  static const Color textVariant = Color(0xFF3F4940);

  final List<String> _nationalities = [
    'Pakistan', 'Saudi Arabia', 'Egypt', 'Bangladesh', 'India',
    'Indonesia', 'Turkey', 'Malaysia', 'Nigeria', 'United Kingdom',
    'United States', 'United Arab Emirates', 'Morocco', 'Iran', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _passwordCtrl.addListener(_updatePasswordStrength);
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _groupCodeCtrl.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    final p = _passwordCtrl.text;
    int strength = 0;
    if (p.length >= 6) strength++;
    if (p.length >= 10) strength++;
    if (p.contains(RegExp(r'[A-Z]'))) strength++;
    if (p.contains(RegExp(r'[0-9]'))) strength++;
    if (p.contains(RegExp(r'[!@#\$&*~_]'))) strength++;
    setState(() => _passwordStrength = strength);
  }

  Future<void> _onSignUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _errorMessage = null; });

    final result = await AuthService().signUp(
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
      displayName: _nameCtrl.text.trim(),
      pilgrimage: _pilgrimage,
      nationality: _nationality,
      groupCode: _groupCodeCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result.success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainDashboard()),
        (route) => false,
      );
    } else {
      setState(() => _errorMessage = result.errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: surfaceBg,
      body: Stack(
        children: [
          Positioned(top: -60, left: -60, child: _circle(160, primaryGreen.withOpacity(0.06))),
          Positioned(bottom: -80, right: -80, child: _circle(220, goldAccent.withOpacity(0.06))),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]),
                        child: const Icon(Icons.arrow_back, color: primaryGreen, size: 20),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Header
                    Text('Create Account', style: GoogleFonts.lexend(fontSize: 28, fontWeight: FontWeight.w800, color: textDark)),
                    const SizedBox(height: 6),
                    Text('Join thousands of pilgrims on their sacred journey', style: GoogleFonts.lexend(fontSize: 14, color: textVariant, height: 1.4)),

                    const SizedBox(height: 28),

                    Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Full Name
                          TextFormField(
                            controller: _nameCtrl,
                            textCapitalization: TextCapitalization.words,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Full Name', Icons.person_outline),
                            validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                          ),
                          const SizedBox(height: 14),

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
                          const SizedBox(height: 14),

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
                              if (v.length < 6) return 'Password must be at least 6 characters';
                              return null;
                            },
                          ),

                          // Password strength bar
                          if (_passwordCtrl.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            _buildPasswordStrengthBar(),
                          ],
                          const SizedBox(height: 14),

                          // Confirm Password
                          TextFormField(
                            controller: _confirmCtrl,
                            obscureText: !_confirmVisible,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Confirm Password', Icons.lock_outline).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(_confirmVisible ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: textVariant),
                                onPressed: () => setState(() => _confirmVisible = !_confirmVisible),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Please confirm your password';
                              if (v != _passwordCtrl.text) return 'Passwords do not match';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Pilgrimage type
                          Text('Pilgrimage Type', style: GoogleFonts.lexend(fontSize: 13, fontWeight: FontWeight.w600, color: textVariant)),
                          const SizedBox(height: 8),
                          Row(
                            children: ['Umrah', 'Hajj'].map((type) {
                              final selected = _pilgrimage == type;
                              return GestureDetector(
                                onTap: () => setState(() => _pilgrimage = type),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  margin: const EdgeInsets.only(right: 12),
                                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: selected ? primaryGreen : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(color: selected ? primaryGreen : Colors.grey.shade300, width: 1.5),
                                    boxShadow: selected ? [BoxShadow(color: primaryGreen.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 3))] : [],
                                  ),
                                  child: Text(type, style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? Colors.white : textVariant)),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),

                          // Nationality
                          DropdownButtonFormField<String>(
                            value: _nationality,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Nationality', Icons.flag_outlined),
                            items: _nationalities.map((n) => DropdownMenuItem(value: n, child: Text(n, style: GoogleFonts.lexend(fontSize: 15)))).toList(),
                            onChanged: (v) { if (v != null) setState(() => _nationality = v); },
                          ),
                          const SizedBox(height: 14),

                          // Group code
                          TextFormField(
                            controller: _groupCodeCtrl,
                            textCapitalization: TextCapitalization.characters,
                            style: GoogleFonts.lexend(fontSize: 15, color: textDark),
                            decoration: _inputDecoration('Group Code (optional)', Icons.group_outlined),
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

                          // Create Account button
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _onSignUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                elevation: 4,
                                shadowColor: primaryGreen.withOpacity(0.35),
                              ),
                              child: _loading
                                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                                  : Text('Create Account', style: GoogleFonts.lexend(fontSize: 17, fontWeight: FontWeight.w700)),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('Already have an account? ', style: GoogleFonts.lexend(fontSize: 14, color: textVariant)),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Text('Sign In', style: GoogleFonts.lexend(fontSize: 14, fontWeight: FontWeight.w700, color: primaryGreen)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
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

  Widget _buildPasswordStrengthBar() {
    final labels = ['Weak', 'Fair', 'Good', 'Strong', 'Excellent'];
    final colors = [Colors.red, Colors.orange, Colors.yellow.shade700, Colors.lightGreen.shade600, Colors.green.shade700];
    final strength = _passwordStrength.clamp(0, 4);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (i) => Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: i < 4 ? 4 : 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i <= strength ? colors[strength] : Colors.grey.shade200,
              ),
            ),
          )),
        ),
        const SizedBox(height: 4),
        Text(labels[strength], style: GoogleFonts.lexend(fontSize: 11, fontWeight: FontWeight.w600, color: colors[strength])),
      ],
    );
  }

  Widget _circle(double size, Color color) =>
      Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));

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
