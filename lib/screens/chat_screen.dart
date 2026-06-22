import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/data_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final DataService _dataService = DataService();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Insight suggestions to help users ask questions
  static const List<Map<String, dynamic>> _insights = [
    {
      'icon': '🕋',
      'title': 'Umrah Steps',
      'question': 'What are the steps of Umrah?',
      'color': Color(0xFF004A23),
    },
    {
      'icon': '🤲',
      'title': 'Important Duas',
      'question': 'What duas should I recite during Umrah?',
      'color': Color(0xFF6B3FA0),
    },
    {
      'icon': '🧕',
      'title': 'Ihram Rules',
      'question': 'What are the rules and restrictions of Ihram?',
      'color': Color(0xFF0277BD),
    },
    {
      'icon': '🕌',
      'title': 'How to Perform Tawaf',
      'question': 'How do I perform Tawaf correctly?',
      'color': Color(0xFFBF360C),
    },
    {
      'icon': '🏃',
      'title': "Sa'i Guide",
      'question': "What is Sa'i and how do I perform it?",
      'color': Color(0xFF2E7D32),
    },
    {
      'icon': '📿',
      'title': 'Dhikr & Tasbih',
      'question': 'What dhikr should I recite during pilgrimage?',
      'color': Color(0xFF4E342E),
    },
    {
      'icon': '🧳',
      'title': 'Packing List',
      'question': 'What should I pack for my Umrah trip?',
      'color': Color(0xFF00695C),
    },
    {
      'icon': '🚨',
      'title': 'Emergency Help',
      'question': 'What should I do in an emergency during Hajj?',
      'color': Color(0xFFC62828),
    },
    {
      'icon': '🗺️',
      'title': 'Sacred Places',
      'question': 'What are the important sacred places in Makkah?',
      'color': Color(0xFF1565C0),
    },
    {
      'icon': '💰',
      'title': 'Budget Tips',
      'question': 'How can I manage my budget during pilgrimage?',
      'color': Color(0xFFEF6C00),
    },
    {
      'icon': '🍽️',
      'title': 'Food & Health',
      'question': 'What food and health tips do you have for pilgrims?',
      'color': Color(0xFF558B2F),
    },
    {
      'icon': '👥',
      'title': 'Group Safety',
      'question': 'How can I stay safe and keep my group together?',
      'color': Color(0xFF5E35B1),
    },
  ];

  @override
  void initState() {
    super.initState();
    // Scroll to bottom on load
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _sendInsight(String question) {
    _messageController.text = question;
    _sendMessage();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _dataService.addChatMessage('user', text);
    });

    _messageController.clear();
    _scrollToBottom();

    // Trigger AI response rendering after a short delay
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {});
        _scrollToBottom();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF004A23);
    const Color primaryContainer = Color(0xFF006432);
    const Color onPrimaryContainer = Color(0xFF8ADE9F);
    const Color surfaceBg = Color(0xFFF9F9FC);
    const Color surfaceCard = Colors.white;
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color outlineVariant = Color(0xFFBFC9BD);

    final chatHistory = _dataService.getChatHistory();

    return Scaffold(
      backgroundColor: surfaceBg,
      appBar: AppBar(
        backgroundColor: surfaceCard,
        elevation: 0.5,
        title: Row(
          children: [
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
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rafiq Assistant',
                  style: GoogleFonts.lexend(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                    color: primaryGreen,
                  ),
                ),
                Text(
                  'AI Spiritual Guide • Online',
                  style: GoogleFonts.lexend(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF22C55E),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Message list area
          Expanded(
            child: chatHistory.isEmpty
                ? _buildWelcomeInsights()
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    itemCount: chatHistory.length,
                    itemBuilder: (context, index) {
                      final msg = chatHistory[index];
                      final isUser = msg['sender'] == 'user';
                      return _buildMessageBubble(msg['text'] ?? '', isUser, msg['time'] ?? '');
                    },
                  ),
          ),

          // Quick insight chips above composer (shown when chat has messages)
          if (chatHistory.isNotEmpty)
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: outlineVariant.withOpacity(0.15)),
                ),
              ),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _insights.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final insight = _insights[index];
                  return GestureDetector(
                    onTap: () => _sendInsight(insight['question'] as String),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: (insight['color'] as Color).withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: (insight['color'] as Color).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            insight['icon'] as String,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            insight['title'] as String,
                            style: GoogleFonts.lexend(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: insight['color'] as Color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          
          // Message composer
          Container(
            padding: const EdgeInsets.all(12.0),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: outlineVariant.withOpacity(0.3)),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: GoogleFonts.lexend(fontSize: 15),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: GoogleFonts.lexend(fontSize: 14, color: textVariant.withOpacity(0.5)),
                        filled: true,
                        fillColor: surfaceBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _sendMessage,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: primaryGreen,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeInsights() {
    const Color primaryGreen = Color(0xFF004A23);
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Welcome icon & header
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFE0F5E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.auto_awesome, color: primaryGreen, size: 36),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
              'Assalamu Alaikum!',
              style: GoogleFonts.lexend(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: primaryGreen,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'I\'m Rafiq, your AI spiritual companion.\nAsk me anything about your pilgrimage.',
              textAlign: TextAlign.center,
              style: GoogleFonts.lexend(
                fontSize: 14,
                color: textVariant,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Section label
          Text(
            'SUGGESTED TOPICS',
            style: GoogleFonts.lexend(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: textVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),

          // Insight grid - 2 columns
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.6,
            ),
            itemCount: _insights.length,
            itemBuilder: (context, index) {
              final insight = _insights[index];
              final color = insight['color'] as Color;
              return GestureDetector(
                onTap: () => _sendInsight(insight['question'] as String),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        insight['icon'] as String,
                        style: const TextStyle(fontSize: 22),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        insight['title'] as String,
                        style: GoogleFonts.lexend(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Tap to ask',
                        style: GoogleFonts.lexend(
                          fontSize: 10,
                          color: textVariant.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(String text, bool isUser, String time) {
    const Color primaryGreen = Color(0xFF004A23);
    const Color textDark = Color(0xFF1A1C1E);
    const Color textVariant = Color(0xFF3F4940);
    const Color surfaceContainerLow = Color(0xFFF3F3F6);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 11.0),
        decoration: BoxDecoration(
          color: isUser ? primaryGreen : surfaceContainerLow,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: isUser ? const Radius.circular(16) : Radius.zero,
            bottomRight: isUser ? Radius.zero : const Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: GoogleFonts.lexend(
                fontSize: 14.5,
                fontWeight: FontWeight.w400,
                color: isUser ? Colors.white : textDark,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time,
              style: GoogleFonts.lexend(
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: isUser ? Colors.white.withOpacity(0.6) : textVariant.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
