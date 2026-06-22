import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../models/data_models.dart';
import 'auth/login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  final DataService _dataService = DataService();

  bool _isEditing = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _groupCodeCtrl;
  late String _pilgrimage;
  late String _nationality;

  static const Color primaryGreen = Color(0xFF004A23);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color surfaceBg = Color(0xFFF9F9FC);
  static const Color cardColor = Colors.white;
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
    final user = _authService.currentUser;
    _nameCtrl = TextEditingController(text: user?.displayName ?? 'Pilgrim');
    _groupCodeCtrl = TextEditingController(text: user?.groupCode ?? '');
    _pilgrimage = user?.pilgrimage ?? 'Umrah';
    _nationality = _nationalities.contains(user?.nationality) ? user!.nationality : 'Pakistan';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _groupCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final currentUser = _authService.currentUser;
    if (currentUser == null) return;

    if (_nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Name cannot be empty')),
      );
      return;
    }

    final updatedProfile = UserProfile(
      uid: currentUser.uid,
      displayName: _nameCtrl.text.trim(),
      email: currentUser.email,
      pilgrimage: _pilgrimage,
      nationality: _nationality,
      groupCode: _groupCodeCtrl.text.trim(),
      photoUrl: currentUser.photoUrl,
      joinedAt: currentUser.joinedAt,
    );

    setState(() => _isEditing = false);

    await _authService.updateProfile(updatedProfile);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully!'),
          backgroundColor: primaryGreen,
        ),
      );
    }
  }

  Future<void> _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sign Out', style: GoogleFonts.lexend(fontWeight: FontWeight.w700, color: primaryGreen)),
        content: Text('Are you sure you want to sign out?', style: GoogleFonts.lexend(color: textVariant)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: GoogleFonts.lexend(color: textVariant)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Sign Out', style: GoogleFonts.lexend()),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authService.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Listen to DataService changes so expenses update live
    context.watch<DataService>();

    final user = _authService.currentUser;
    final initials = user != null && user.displayName.isNotEmpty
        ? user.displayName.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join().toUpperCase()
        : 'P';

    // Mock/Real stats for the pilgrim
    final completedRituals = _dataService.getRituals().where((r) => r.isCompleted).length;
    final totalRituals = _dataService.getRituals().length;
    final totalExpenses = _dataService.getExpenses().fold<double>(0, (sum, item) => sum + item.amount);
    final activeRitual = _dataService.getRituals().firstWhere((r) => !r.isCompleted, orElse: () => _dataService.getRituals().last).title;

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        title: Text(
          'Pilgrim Profile',
          style: GoogleFonts.lexend(fontWeight: FontWeight.w700, color: primaryGreen),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save_rounded : Icons.edit_rounded, color: primaryGreen),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Card with Avatar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              decoration: const BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: goldAccent,
                    child: CircleAvatar(
                      radius: 47,
                      backgroundColor: Colors.white,
                      child: Text(
                        initials,
                        style: GoogleFonts.lexend(
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: primaryGreen,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (!_isEditing) ...[
                    Text(
                      user?.displayName ?? 'Pilgrim',
                      style: GoogleFonts.lexend(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user?.email ?? '',
                      style: GoogleFonts.lexend(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ] else ...[
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _nameCtrl,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.lexend(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          hintText: 'Enter name',
                          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                          enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white54)),
                          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.white, width: 2)),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$_pilgrimage Pilgrim',
                      style: GoogleFonts.lexend(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick stats
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'Rituals',
                          '$completedRituals/$totalRituals',
                          Icons.checklist_rtl,
                          primaryGreen,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildStatCard(
                          'Expenses',
                          '${_dataService.currencySymbol}${totalExpenses.toStringAsFixed(0)}',
                          Icons.account_balance_wallet,
                          goldAccent,
                          subtitle: _dataService.selectedCurrency,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Multi-Currency Expense Breakdown
                  if (totalExpenses > 0) ...[
                    Text(
                      'EXPENSES IN ALL CURRENCIES',
                      style: GoogleFonts.lexend(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: textVariant,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildMultiCurrencyCard(totalExpenses),
                  ],
                  const SizedBox(height: 24),

                  // Profile Details Form
                  Text(
                    'PERSONAL INFORMATION',
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: textVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildDetailCard(
                    children: [
                      // Pilgrimage Picker
                      _buildDetailRow(
                        'Pilgrimage',
                        _isEditing
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: ['Umrah', 'Hajj'].map((type) {
                                  final isSelected = _pilgrimage == type;
                                  return GestureDetector(
                                    onTap: () => setState(() => _pilgrimage = type),
                                    child: Container(
                                      margin: const EdgeInsets.only(left: 8),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isSelected ? primaryGreen : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(
                                          color: isSelected ? primaryGreen : Colors.grey.shade300,
                                        ),
                                      ),
                                      child: Text(
                                        type,
                                        style: GoogleFonts.lexend(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: isSelected ? Colors.white : textDark,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              )
                            : Text(_pilgrimage, style: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w600, color: textDark)),
                        Icons.airplane_ticket_outlined,
                      ),
                      const Divider(height: 1),

                      // Nationality Picker
                      _buildDetailRow(
                        'Nationality',
                        _isEditing
                            ? SizedBox(
                                width: 150,
                                child: DropdownButton<String>(
                                  value: _nationality,
                                  isExpanded: true,
                                  underline: const SizedBox(),
                                  style: GoogleFonts.lexend(fontSize: 14, color: textDark),
                                  items: _nationalities.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                                  onChanged: (v) {
                                    if (v != null) setState(() => _nationality = v);
                                  },
                                ),
                              )
                            : Text(_nationality, style: GoogleFonts.lexend(fontSize: 15, fontWeight: FontWeight.w600, color: textDark)),
                        Icons.flag_outlined,
                      ),
                      const Divider(height: 1),

                      // Group Code Textfield
                      _buildDetailRow(
                        'Group Code',
                        _isEditing
                            ? SizedBox(
                                width: 120,
                                child: TextField(
                                  controller: _groupCodeCtrl,
                                  textCapitalization: TextCapitalization.characters,
                                  textAlign: TextAlign.end,
                                  style: GoogleFonts.lexend(fontSize: 14),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter code',
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              )
                            : Text(
                                user?.groupCode != null && user!.groupCode.isNotEmpty ? user.groupCode : 'None Assigned',
                                style: GoogleFonts.lexend(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: user?.groupCode != null && user!.groupCode.isNotEmpty ? textDark : Colors.grey,
                                ),
                              ),
                        Icons.group_outlined,
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Journey Status Card
                  Text(
                    'CURRENT RITUAL STATUS',
                    style: GoogleFonts.lexend(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: textVariant,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildDetailCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: primaryGreen.withOpacity(0.08),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.menu_book, color: primaryGreen, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Active Ritual Task',
                                    style: GoogleFonts.lexend(
                                      fontSize: 13,
                                      color: textVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    activeRitual,
                                    style: GoogleFonts.lexend(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Logout button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: _handleSignOut,
                      icon: const Icon(Icons.logout_rounded, size: 20),
                      label: Text(
                        'Sign Out Account',
                        style: GoogleFonts.lexend(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(color: Colors.red.shade200, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, {String? subtitle}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.lexend(
                  fontSize: 13,
                  color: textVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.lexend(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.lexend(
                fontSize: 11,
                color: textVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMultiCurrencyCard(double totalExpenses) {
    final conversions = _dataService.getTotalExpensesInAllCurrencies();
    final selectedCode = _dataService.selectedCurrency;

    // Show all currencies, with the selected one first
    final orderedCodes = <String>[selectedCode, ...conversions.keys.where((k) => k != selectedCode)];

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: primaryGreen.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.currency_exchange, color: primaryGreen, size: 20),
                const SizedBox(width: 10),
                Text(
                  'Currency Conversion',
                  style: GoogleFonts.lexend(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: primaryGreen,
                  ),
                ),
                const Spacer(),
                Text(
                  'Approximate rates',
                  style: GoogleFonts.lexend(
                    fontSize: 10,
                    color: textVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          // Currency list
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 400),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: orderedCodes.length,
              separatorBuilder: (_, __) => Divider(
                height: 1,
                indent: 56,
                color: Colors.grey.shade100,
              ),
              itemBuilder: (context, index) {
                final code = orderedCodes[index];
                final symbol = DataService.supportedCurrencies[code] ?? code;
                final name = DataService.currencyNames[code] ?? code;
                final amount = conversions[code] ?? 0.0;
                final isSelected = code == selectedCode;

                // Format amount: no decimals for large values, 2 decimals for small
                final formatted = amount >= 1
                    ? amount.toStringAsFixed(amount >= 100 ? 0 : 2)
                    : amount.toStringAsFixed(4);

                return Container(
                  color: isSelected ? primaryGreen.withOpacity(0.06) : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Currency code badge
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryGreen
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          code,
                          style: GoogleFonts.lexend(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isSelected ? Colors.white : textVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Name
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: GoogleFonts.lexend(
                                fontSize: 13,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? primaryGreen : textDark,
                              ),
                            ),
                            Text(
                              '1 $code = ${_dataService.convertAmount(1, selectedCode, code).toStringAsFixed(
                                _dataService.convertAmount(1, selectedCode, code) >= 100 ? 0 : 4,
                              )} $code',
                              style: GoogleFonts.lexend(
                                fontSize: 10,
                                color: textVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Amount
                      Text(
                        '$symbol$formatted',
                        style: GoogleFonts.lexend(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                          color: isSelected ? primaryGreen : textDark,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDetailRow(String label, Widget valueWidget, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: textVariant, size: 20),
          const SizedBox(width: 14),
          Text(
            label,
            style: GoogleFonts.lexend(
              fontSize: 14,
              color: textVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const Spacer(),
          valueWidget,
        ],
      ),
    );
  }
}
