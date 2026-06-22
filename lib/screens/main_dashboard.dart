import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'rituals_screen.dart';
import 'map_screen.dart';
import 'expenses_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => MainDashboardState();
}

class MainDashboardState extends State<MainDashboard> {
  int _currentIndex = 2; // Default to Rituals tab

  void changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // Screens built here (not as const) so they can hold real state
  late final List<Widget> _screens = [
    const MapScreen(),
    const ExpensesScreen(),
    const RitualsScreen(),
    const ChatScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryContainer = Color(0xFF006432);
    const Color onPrimaryContainer = Color(0xFF8ADE9F);
    const Color surfaceContainer = Color(0xFFEEEEF0);
    const Color textVariant = Color(0xFF3F4940);

    return Scaffold(
      body: Stack(
        children: [
          // Screen content area — padding clears the custom nav bar
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80.0),
              child: IndexedStack(
                index: _currentIndex,
                children: _screens,
              ),
            ),
          ),

          // Custom Floating Bottom Navigation Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: 80,
              decoration: const BoxDecoration(
                color: surfaceContainer,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 12,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavItem(0, Icons.map_outlined, Icons.map, 'Map', primaryContainer, onPrimaryContainer, textVariant),
                    _buildNavItem(1, Icons.account_balance_wallet_outlined, Icons.account_balance_wallet, 'Expenses', primaryContainer, onPrimaryContainer, textVariant),
                    _buildNavItem(2, Icons.checklist_rtl_outlined, Icons.checklist_rtl, 'Rituals', primaryContainer, onPrimaryContainer, textVariant),
                    _buildNavItem(3, Icons.forum_outlined, Icons.forum, 'Chat', primaryContainer, onPrimaryContainer, textVariant),
                    _buildNavItem(4, Icons.person_outline, Icons.person, 'Profile', primaryContainer, onPrimaryContainer, textVariant),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData inactiveIcon,
    IconData activeIcon,
    String label,
    Color activeBg,
    Color activeFg,
    Color inactiveFg,
  ) {
    final bool isActive = _currentIndex == index;

    return GestureDetector(
      onTap: () => changeTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isActive ? activeIcon : inactiveIcon,
                key: ValueKey<bool>(isActive),
                color: isActive ? activeFg : inactiveFg,
                size: 24,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: GoogleFonts.lexend(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? activeFg : inactiveFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

