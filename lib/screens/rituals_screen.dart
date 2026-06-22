import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/data_service.dart';
import '../models/data_models.dart';
import 'main_dashboard.dart';

class RitualsScreen extends StatefulWidget {
  const RitualsScreen({super.key});

  @override
  State<RitualsScreen> createState() => _RitualsScreenState();
}

class _RitualsScreenState extends State<RitualsScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _chatInputController = TextEditingController();

  @override
  void dispose() {
    _chatInputController.dispose();
    super.dispose();
  }

  void _onCompleteStep() {
    setState(() {
      _dataService.completeActiveStep();
    });
    
    // Quick snackbar feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Step completed! Progress updated.',
          style: GoogleFonts.lexend(fontWeight: FontWeight.w500),
        ),
        backgroundColor: const Color(0xFF006432),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onSendQuickChat() {
    final text = _chatInputController.text.trim();
    if (text.isEmpty) return;

    _dataService.addChatMessage('user', text);
    _chatInputController.clear();

    // Navigate to Chat screen tab (index 3 in MainDashboard)
    final dashboardState = context.findAncestorStateOfType<MainDashboardState>();
    if (dashboardState != null) {
      dashboardState.changeTab(3);
    } else {
      // Fallback if not inside the custom shell (e.g. testing)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Message sent: "$text"',
            style: GoogleFonts.lexend(fontWeight: FontWeight.w500),
          ),
          backgroundColor: const Color(0xFF004A23),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Styling Colors
    const Color primaryGreen = Color(0xFF004A23);
    const Color primaryContainer = Color(0xFF006432);
    const Color onPrimaryContainer = Color(0xFF8ADE9F);
    const Color secondaryContainer = Color(0xFFFED65B);
    const Color onSecondaryContainer = Color(0xFF745C00);
    const Color surfaceBg = Color(0xFFF9F9FC);
    const Color surfaceCard = Colors.white;
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);
    const Color surfaceContainerLow = Color(0xFFF3F3F6);
    const Color surfaceContainerHighest = Color(0xFFE2E2E5);

    final List<RitualStep> steps = _dataService.getRituals();
    final double progress = _dataService.getRitualProgress();
    final int activeIdx = _dataService.getActiveStepIndex();
    final RitualStep? activeStep = activeIdx != -1 ? steps[activeIdx] : null;

    return Scaffold(
      backgroundColor: surfaceBg,
      // Top App Bar
      appBar: AppBar(
        backgroundColor: surfaceCard,
        elevation: 0.5,
        titleSpacing: 16.0,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: surfaceContainerLow,
                border: Border.all(color: outlineVariant.withOpacity(0.3), width: 1),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAVkZB5xhlEPVo4fni868fUBRd_9VgmICcYmCPPD2abeT1XGrv5RlosfZVe0t15C6P6VNIVOMMiOmo95PIgsSUfrc1HiV8GiyyXJnFjqYF3eopeurHWWyQaMqZvYUznbY648h8Bg_wWuPqP8CkMJfhPdI7DBk-qNhOFBDpkoj8Nr1Hup8xIdd2V0TUokaflqcpbJajaeQPjyflusBQhOoNeD8LW1P6dTs1DznNRGo8sj-JTbdOqzlN3TdVlhmlCnTbdbwIt3YxsBZ0',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.person, color: primaryGreen),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Rafiq',
              style: GoogleFonts.lexend(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: primaryGreen,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications, color: primaryGreen),
            splashRadius: 20,
          ),
          const SizedBox(width: 8),
        ],
      ),
      // Body Content
      body: Stack(
        children: [
          // Scrollable Checklist
          Positioned.fill(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 96.0), // Extra bottom padding for floating chat
              children: [
                // Progress Header Card
                Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: outlineVariant.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Performing Umrah',
                                style: GoogleFonts.lexend(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: textDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                activeStep != null
                                    ? 'Step ${activeStep.stepNumber} of ${steps.length}: ${activeStep.title}'
                                    : 'All Steps Completed',
                                style: GoogleFonts.lexend(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: textVariant,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: activeStep != null ? secondaryContainer : primaryContainer.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              activeStep != null ? 'In Progress' : 'Completed',
                              style: GoogleFonts.lexend(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: activeStep != null ? onSecondaryContainer : primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: surfaceContainerLow,
                          valueColor: const AlwaysStoppedAnimation<Color>(primaryGreen),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Start',
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              color: textVariant.withOpacity(0.7),
                            ),
                          ),
                          Text(
                            'Finish',
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              color: textVariant.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Section Title
                Padding(
                  padding: const EdgeInsets.only(left: 4.0, bottom: 12.0),
                  child: Text(
                    'Ritual Steps',
                    style: GoogleFonts.lexend(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: textDark,
                    ),
                  ),
                ),

                // Checklist Items
                ...steps.map((step) => _buildChecklistItem(step)),
              ],
            ),
          ),

          // AI Floating Chat Input Box
          Positioned(
            bottom: 12,
            left: 16,
            right: 16,
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: surfaceCard,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: primaryGreen.withOpacity(0.1), width: 1.5),
              ),
              child: Row(
                children: [
                  // Psychology Icon Circle
                  Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFFE0F5E8),
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.psychology,
                      color: primaryGreen,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Input field
                  Expanded(
                    child: TextField(
                      controller: _chatInputController,
                      style: GoogleFonts.lexend(fontSize: 14, color: textDark),
                      decoration: InputDecoration(
                        hintText: 'Ask Rafiq about this ritual...',
                        hintStyle: GoogleFonts.lexend(fontSize: 14, color: textVariant.withOpacity(0.5)),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (_) => _onSendQuickChat(),
                    ),
                  ),
                  // Send Button
                  IconButton(
                    onPressed: _onSendQuickChat,
                    icon: const Icon(Icons.send, color: primaryGreen),
                    splashRadius: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(RitualStep step) {
    // Styling Colors
    const Color primaryGreen = Color(0xFF004A23);
    const Color primaryContainer = Color(0xFF006432);
    const Color secondaryContainer = Color(0xFFFED65B);
    const Color onSecondaryContainer = Color(0xFF745C00);
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);
    const Color surfaceContainerLow = Color(0xFFF3F3F6);
    const Color surfaceContainerHighest = Color(0xFFE2E2E5);

    if (step.isCompleted) {
      // Completed Step Styling
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surfaceContainerLow.withOpacity(0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outlineVariant.withOpacity(0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle,
              color: primaryGreen,
              size: 26,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${step.stepNumber}. ${step.title}',
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textDark.withOpacity(0.6),
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: GoogleFonts.lexend(
                      fontSize: 14,
                      color: textVariant.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else if (step.isActive) {
      // Active Step Styling (Premium styling with borders, dua card, button)
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: primaryGreen, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: primaryGreen.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: primaryContainer, width: 6),
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: secondaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.directions_walk,
                        color: onSecondaryContainer,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${step.stepNumber}. ${step.title}',
                            style: GoogleFonts.lexend(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: primaryGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            step.description,
                            style: GoogleFonts.lexend(
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                              color: textDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                // Dua Section if active step has recommended dua
                if (step.arabicDua != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: surfaceContainerHighest.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.menu_book, color: primaryGreen, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              'RECOMMENDED DUA',
                              style: GoogleFonts.lexend(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: primaryContainer,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Arabic Text
                        Text(
                          step.arabicDua!,
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.amiri(
                            fontSize: 26,
                            fontWeight: FontWeight.w500,
                            color: textDark,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // English translation
                        Text(
                          step.englishTranslation!,
                          style: GoogleFonts.lexend(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            fontStyle: FontStyle.italic,
                            color: textVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                
                // Complete Step Action Button
                ElevatedButton(
                  onPressed: _onCompleteStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 2,
                  ),
                  child: Text(
                    'Complete Step',
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      // Upcoming Step Styling
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outlineVariant.withOpacity(0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: outlineVariant.withOpacity(0.2),
              ),
              alignment: Alignment.center,
              child: Text(
                '${step.stepNumber}',
                style: GoogleFonts.lexend(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: textVariant.withOpacity(0.7),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: GoogleFonts.lexend(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: textVariant.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    step.description,
                    style: GoogleFonts.lexend(
                      fontSize: 14,
                      color: textVariant.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}
