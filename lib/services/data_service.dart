import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/data_models.dart';

class DataService extends ChangeNotifier {
  // Singleton Pattern
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  bool _isFirebaseAvailable = false;
  FirebaseFirestore? _firestore;

  // Local state fallbacks
  List<RitualStep> _rituals = [];
  List<GroupMember> _groupMembers = [];
  MeetingPoint _meetingPoint = MeetingPoint(
    title: 'Meeting Point',
    time: 'Gate 79 at 4:30 PM',
    timeDetail: 'Gate 79',
    arrivalDetail: 'Arrive in 15 minutes',
  );
  List<Expense> _expenses = [];
  List<Map<String, dynamic>> _chatHistory = [];

  // --- Group Code System ---
  String _groupCode = '';
  String get groupCode => _groupCode;
  bool get isInGroup => _groupCode.isNotEmpty;

  // --- Notifications ---
  List<GroupNotification> _notifications = [];
  List<GroupNotification> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // --- Currency Support ---
  String _selectedCurrency = 'USD';
  String get selectedCurrency => _selectedCurrency;
  String get currencySymbol => _currencies[_selectedCurrency] ?? '\$';

  static const Map<String, String> _currencies = {
    'USD': '\$', 'EUR': '\u20AC', 'GBP': '\u00A3', 'SAR': 'SR',
    'AED': 'AED', 'PKR': 'Rs', 'INR': '\u20B9', 'BDT': '\u09F3',
    'TRY': '\u20BA', 'MYR': 'RM', 'IDR': 'Rp', 'EGP': 'E\u00A3',
    'KWD': 'KD', 'QAR': 'QR', 'BHD': 'BD', 'OMR': 'OMR',
    'JOD': 'JD', 'CNY': '\u00A5', 'JPY': '\u00A5', 'KRW': '\u20A9',
    'AUD': 'A\$', 'CAD': 'C\$', 'SGD': 'S\$', 'NGN': '\u20A6',
    'ZAR': 'R', 'BRL': 'R\$', 'MXN': 'Mex\$', 'THB': '\u0E3F',
    'PHP': '\u20B1', 'VND': '\u20AB', 'RUB': '\u20BD', 'MAD': 'MAD',
    'TND': 'TND', 'DZD': 'DZD', 'LBP': 'LBP', 'IQD': 'IQD',
    'AFN': '\u060B', 'TZS': 'TSh', 'KES': 'KSh', 'GHS': 'GH\u20B5',
  };

  static const Map<String, String> currencyNames = {
    'USD': 'US Dollar', 'EUR': 'Euro', 'GBP': 'British Pound', 'SAR': 'Saudi Riyal',
    'AED': 'UAE Dirham', 'PKR': 'Pakistani Rupee', 'INR': 'Indian Rupee', 'BDT': 'Bangladeshi Taka',
    'TRY': 'Turkish Lira', 'MYR': 'Malaysian Ringgit', 'IDR': 'Indonesian Rupiah', 'EGP': 'Egyptian Pound',
    'KWD': 'Kuwaiti Dinar', 'QAR': 'Qatari Riyal', 'BHD': 'Bahraini Dinar', 'OMR': 'Omani Rial',
    'JOD': 'Jordanian Dinar', 'CNY': 'Chinese Yuan', 'JPY': 'Japanese Yen', 'KRW': 'South Korean Won',
    'AUD': 'Australian Dollar', 'CAD': 'Canadian Dollar', 'SGD': 'Singapore Dollar', 'NGN': 'Nigerian Naira',
    'ZAR': 'South African Rand', 'BRL': 'Brazilian Real', 'MXN': 'Mexican Peso', 'THB': 'Thai Baht',
    'PHP': 'Philippine Peso', 'VND': 'Vietnamese Dong', 'RUB': 'Russian Ruble', 'MAD': 'Moroccan Dirham',
    'TND': 'Tunisian Dinar', 'DZD': 'Algerian Dinar', 'LBP': 'Lebanese Pound', 'IQD': 'Iraqi Dinar',
    'AFN': 'Afghan Afghani', 'TZS': 'Tanzanian Shilling', 'KES': 'Kenyan Shilling', 'GHS': 'Ghanaian Cedi',
  };

  static Map<String, String> get supportedCurrencies => _currencies;

  // --- Exchange Rates (relative to 1 USD) ---
  static const Map<String, double> _exchangeRates = {
    'USD': 1.0, 'EUR': 0.92, 'GBP': 0.79, 'SAR': 3.75,
    'AED': 3.67, 'PKR': 278.5, 'INR': 83.5, 'BDT': 110.0,
    'TRY': 32.5, 'MYR': 4.72, 'IDR': 15800, 'EGP': 48.5,
    'KWD': 0.31, 'QAR': 3.64, 'BHD': 0.38, 'OMR': 0.38,
    'JOD': 0.71, 'CNY': 7.25, 'JPY': 157.0, 'KRW': 1380,
    'AUD': 1.54, 'CAD': 1.38, 'SGD': 1.35, 'NGN': 1580,
    'ZAR': 18.5, 'BRL': 5.10, 'MXN': 17.5, 'THB': 36.0,
    'PHP': 57.0, 'VND': 25200, 'RUB': 93.0, 'MAD': 10.0,
    'TND': 3.12, 'DZD': 135.0, 'LBP': 89500, 'IQD': 1310,
    'AFN': 71.0, 'TZS': 2650, 'KES': 153.0, 'GHS': 14.5,
  };

  /// Convert [amount] from [fromCurrency] to [toCurrency]
  double convertAmount(double amount, String fromCurrency, String toCurrency) {
    final fromRate = _exchangeRates[fromCurrency] ?? 1.0;
    final toRate = _exchangeRates[toCurrency] ?? 1.0;
    // Convert to USD first, then to target currency
    final inUsd = amount / fromRate;
    return inUsd * toRate;
  }

  /// Returns total expenses converted to all supported currencies
  Map<String, double> getTotalExpensesInAllCurrencies() {
    final total = getTotalExpenses();
    final result = <String, double>{};
    for (final code in _currencies.keys) {
      result[code] = convertAmount(total, _selectedCurrency, code);
    }
    return result;
  }

  // Initialize service
  Future<void> init() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _firestore = FirebaseFirestore.instance;
        _isFirebaseAvailable = true;
        print("DataService: Firebase Firestore is active and ready.");
      } else {
        print("DataService: Firebase is not initialized. Using local mock data mode.");
      }
    } catch (e) {
      print("DataService Init Exception: $e. Operating in offline mock data mode.");
      _isFirebaseAvailable = false;
    }

    _loadMockData();

    // Restore persisted expenses from local storage
    await _loadExpensesLocally();

    // If Firebase is available, load expenses from Firestore (takes priority)
    if (_isFirebaseAvailable) {
      await _loadExpensesFromFirestore();
    }
  }

  bool get isFirebaseAvailable => _isFirebaseAvailable;

  void _loadMockData() {
    // 1. Ritual Steps — fresh start from Step 1 for Umrah
    _rituals = [
      RitualStep(
        id: 1,
        stepNumber: 1,
        title: 'Entering Ihram',
        description: 'State of consecration and intention at Meeqat.',
        isCompleted: false,
        isActive: true,
      ),
      RitualStep(
        id: 2,
        stepNumber: 2,
        title: 'Tawaf',
        description: 'Circumambulating the Kaaba seven times.',
        isCompleted: false,
        isActive: false,
      ),
      RitualStep(
        id: 3,
        stepNumber: 3,
        title: 'Sa\'i',
        description: 'Walking seven times between the hills of Safa and Marwa.',
        isCompleted: false,
        isActive: false,
        arabicDua: 'إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ',
        englishTranslation: '"Indeed, Safa and Marwa are among the symbols of Allah..."',
      ),
      RitualStep(
        id: 4,
        stepNumber: 4,
        title: 'Halq or Taqsir',
        description: 'Shaving or cutting of the hair to exit Ihram.',
        isCompleted: false,
        isActive: false,
      ),
    ];

    // 2. Group starts empty — users join via code
    _groupMembers = [];
    _groupCode = '';
    _notifications = [];

  // 3. Expenses start empty — new users begin with zero balance
    _expenses = [];
    _selectedCurrency = 'USD';

    // 4. Load Chat History
    _chatHistory = [
      {
        'sender': 'assistant',
        'text': 'Assalamu Alaikum! I am Rafiq, your AI companion. How can I assist you with your rituals today?',
        'time': '4:15 PM'
      },
    ];
  }

  // --- API for Rituals ---
  List<RitualStep> getRituals() => _rituals;

  double getRitualProgress() {
    if (_rituals.isEmpty) return 0.0;
    int completedCount = _rituals.where((step) => step.isCompleted).length;
    return completedCount / _rituals.length;
  }

  int getActiveStepIndex() {
    return _rituals.indexWhere((step) => step.isActive);
  }

  void completeActiveStep() {
    int activeIdx = getActiveStepIndex();
    if (activeIdx != -1 && activeIdx < _rituals.length) {
      _rituals[activeIdx].isActive = false;
      _rituals[activeIdx].isCompleted = true;

      // Set the next step as active if available
      if (activeIdx + 1 < _rituals.length) {
        _rituals[activeIdx + 1].isActive = true;
      }

      notifyListeners();

      // Sync to Firebase if available
      if (_isFirebaseAvailable) {
        _syncRitualsToFirestore();
      }
    }
  }

  // --- API for Group Map ---
  List<GroupMember> getGroupMembers() => _groupMembers;
  MeetingPoint getMeetingPoint() => _meetingPoint;

  // --- Group Code System ---
  String generateGroupCode() {
    final random = DateTime.now().millisecondsSinceEpoch;
    _groupCode = 'RFQ-${(random % 9000 + 1000)}';
    notifyListeners();
    _addNotification('Group Created', 'Your group code is $_groupCode. Share it with your travel companions.', 'join');
    return _groupCode;
  }

  bool joinGroupWithCode(String code) {
    final trimmed = code.trim().toUpperCase();
    if (trimmed.length < 4) return false;

    _groupCode = trimmed;

    // Simulate adding simulated group members at nearby Makkah locations
    _groupMembers = [
      GroupMember(
        name: 'Abdullah',
        initials: 'AA',
        isOnline: true,
        latitude: 21.4230,
        longitude: 39.8250,
      ),
      GroupMember(
        name: 'Sara',
        initials: 'SA',
        isOnline: true,
        latitude: 21.4218,
        longitude: 39.8275,
      ),
      GroupMember(
        name: 'Omar',
        initials: 'OM',
        isOnline: false,
        latitude: 21.4240,
        longitude: 39.8240,
      ),
    ];

    _addNotification('Group Joined', 'You joined group $trimmed with ${_groupMembers.length} members.', 'join');
    notifyListeners();
    return true;
  }

  void leaveGroup() {
    _groupCode = '';
    _groupMembers = [];
    _addNotification('Left Group', 'You have left the group.', 'leave');
    notifyListeners();
  }

  // --- Notifications ---
  void _addNotification(String title, String message, String type) {
    _notifications.insert(0, GroupNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
    ));
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (var n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  void navigateToMember(GroupMember member) {
    _addNotification('Navigation Started', 'Navigating to ${member.name}\'s location.', 'location');
  }

  // --- API for Expenses ---
  List<Expense> getExpenses() => _expenses;
  double getTotalExpenses() {
    return _expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  void addExpense(String title, double amount, String category) {
    final now = DateTime.now();
    final dateStr = '${_monthNames[now.month]} ${now.day}';
    final expense = Expense(
      title: title,
      amount: amount,
      category: category,
      date: dateStr,
    );
    _expenses.insert(0, expense);
    _saveExpensesLocally();
    notifyListeners();

    if (_isFirebaseAvailable) {
      _syncExpenseToFirestore(expense);
    }
  }

  void deleteExpense(int index) {
    if (index >= 0 && index < _expenses.length) {
      _expenses.removeAt(index);
      _saveExpensesLocally();
      notifyListeners();

      if (_isFirebaseAvailable) {
        _syncDeleteExpenseToFirestore(index);
      }
    }
  }

  static const List<String> _monthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  void setCurrency(String code) {
    if (_currencies.containsKey(code)) {
      _selectedCurrency = code;
      _saveCurrencyLocally();
      notifyListeners();
    }
  }

  // --- API for AI Chat ---
  List<Map<String, dynamic>> getChatHistory() => _chatHistory;

  void addChatMessage(String sender, String text) {
    _chatHistory.add({
      'sender': sender,
      'text': text,
      'time': 'Just now',
    });
    notifyListeners();

    if (sender == 'user') {
      // Simulate automatic AI reply with relevant religious/practical guidelines
      _simulateAIReply(text);
    }
  }

  void _simulateAIReply(String userText) {
    String reply = "I am looking into that for you. For rituals like Sa'i, walk with serenity between Safa and Marwa. Let me know if you need specific Duas or support.";
    final query = userText.toLowerCase();

    if (query.contains('step') && query.contains('umrah')) {
      reply = "The 4 steps of Umrah are:\n\n1. 🧕 Entering Ihram — Make Niyyah at Meeqat, wear the sacred garments, and recite Talbiyah.\n2. 🕋 Tawaf — Circumambulate the Kaaba 7 times counter-clockwise, starting from the Black Stone.\n3. 🏃 Sa'i — Walk 7 times between Mount Safa and Mount Marwa.\n4. ✂️ Halq or Taqsir — Shave or trim your hair to exit the state of Ihram.\n\nMay Allah accept your Umrah! 🤲";
    } else if (query.contains('sai') || query.contains('sa\'i')) {
      reply = "Sa'i consists of walking 7 times between Mount Safa and Mount Marwa, commemorating Hajar's search for water for her son Ismail.\n\n📌 Tips:\n• Start from Safa and end at Marwa\n• Walk at a normal pace; running is only sunnah for men between the two green markers\n• Make dua at each hilltop\n• Recite: 'إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ'\n\nWalking with serenity and reflection is key.";
    } else if (query.contains('ihram')) {
      reply = "Entering Ihram requires:\n\n🧕 Preparation:\n• Perform ghusl (ritual bath)\n• Wear two white unstitched sheets (for men) or modest Islamic clothing (for women)\n• Pray 2 rak'ahs of Sunnah\n• Make your Niyyah (intention) for Umrah or Hajj\n\n⛔ Restrictions while in Ihram:\n• No cutting hair or nails\n• No using perfume or scented products\n• No hunting or killing animals\n• No marital relations\n• Men must not cover their head; women must not cover their face\n\nRecite Talbiyah frequently: 'لَبَّيْكَ اللَّهُمَّ لَبَّيْك'";
    } else if (query.contains('tawaf')) {
      reply = "Tawaf consists of circumambulating the Holy Kaaba 7 times counter-clockwise.\n\n🕋 How to perform:\n1. Start at the Black Stone (Hajar al-Aswad) and say 'Allahu Akbar'\n2. Walk counter-clockwise around the Kaaba\n3. Complete 7 full circuits\n4. Pray 2 rak'ahs behind Maqam Ibrahim\n5. Drink Zamzam water\n\n📌 Tips:\n• Keep the Kaaba on your left at all times\n• Ramal (quick walking) is sunnah for men in the first 3 rounds\n• Make personal duas during each circuit\n• Istilam (touching/kissing) the Black Stone is sunnah but not required";
    } else if (query.contains('dua') || query.contains('recite')) {
      reply = "Here are essential duas for your pilgrimage:\n\n🤲 During Tawaf:\n'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً'\n\n🤲 At Safa & Marwa:\n'إِنَّ الصَّفَا وَالْمَرْوَةَ مِنْ شَعَائِرِ اللَّهِ'\n\n🤲 Talbiyah:\n'لَبَّيْكَ اللَّهُمَّ لَبَّيْك، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْك'\n\n🤲 For forgiveness:\n'رَبِّ اغْفِرْ وَارْحَمْ إِنَّكَ أَنتَ الْأَعَزُّ الْأَكْرَم'\n\n🤲 General dua:\n'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَة'\n\nMake dua abundantly — this is a time of acceptance! 🤲";
    } else if (query.contains('dhikr') || query.contains('tasbih')) {
      reply = "Recommended Dhikr during pilgrimage:\n\n📿 SubhanAllah (سبحان الله) — Glory be to Allah\n📿 Alhamdulillah (الحمد لله) — Praise be to Allah\n📿 Allahu Akbar (الله أكبر) — Allah is the Greatest\n📿 La ilaha illallah (لا إله إلا الله) — There is no god but Allah\n📿 Astaghfirullah (أستغفر الله) — I seek forgiveness from Allah\n\n💡 Tips:\n• Use misbaha (prayer beads) to keep count\n• Recite after each prayer\n• Dhikr while walking between rituals\n• The best dhikr is Talbiyah during Ihram\n\nKeep your tongue moist with the remembrance of Allah! 🤲";
    } else if (query.contains('pack') || query.contains('packing')) {
      reply = "🧳 Essential Umrah Packing List:\n\n📋 Documents:\n• Passport & visa copies\n• Flight tickets & hotel bookings\n• Travel insurance documents\n\n👕 Clothing:\n• Ihram garments (2 white sheets for men)\n• Ihram belt to secure sheets\n• Comfortable walking shoes/sandals\n• Light jacket (AC can be cold)\n\n🧴 Personal Care:\n• Unscented soap & toiletries (Ihram rule!)\n• Sunscreen (unscented)\n• Lip balm & moisturizer\n• Small first-aid kit\n\n📿 Spiritual:\n• Pocket Quran or dua book\n• Prayer beads (misbaha)\n• Prayer mat (travel size)\n\n📱 Practical:\n• Portable charger\n• Small backpack for daily use\n• Reusable water bottle\n\nPack light — you'll be walking a lot! 👣";
    } else if (query.contains('emergency') || query.contains('sos')) {
      reply = "🚨 Emergency Guide for Pilgrims:\n\n📞 Important Numbers:\n• Saudi Emergency: 997\n• Police: 999\n• Civil Defense: 998\n• Ambulance: 997\n\n⚠️ What to do:\n1. Stay calm and move to a safe area\n2. Use the SOS button in the Rafiq app to share your GPS location with your group\n3. Contact your group leader immediately\n4. Look for the nearest security officer or medical station\n\n🏥 Medical Stations:\n• Multiple medical tents are set up around Masjid al-Haram\n• Free medical services are available for all pilgrims\n\n💡 Prevention:\n• Stay hydrated — drink Zamzam water frequently\n• Avoid overcrowded areas during peak hours\n• Keep your group code shared with all companions\n\nMay Allah protect you on your journey! 🤲";
    } else if (query.contains('sacred') || query.contains('places') || query.contains('makkah')) {
      reply = "🗺️ Important Sacred Places in Makkah:\n\n🕋 Masjid al-Haram — The Grand Mosque housing the Holy Kaaba\n🪨 Hajar al-Aswad — The Black Stone, set in the eastern corner of the Kaaba\n⛰️ Mount Safa & Marwa — The two hills for Sa'i\n🏔️ Mount Arafat — The pinnacle of Hajj (Day of Arafah)\n🏕️ Mina — The tent city where pilgrims stay during Hajj\n🌙 Muzdalifah — Where pilgrims spend the night after Arafat\n🕌 Masjid al-Khaif — Historic mosque in Mina\n💧 Well of Zamzam — The sacred well near the Kaaba\n\n📌 Tip: Visit these places with reflection and knowledge of their historical significance.";
    } else if (query.contains('budget') || query.contains('money') || query.contains('cost')) {
      reply = "💰 Budget Tips for Pilgrimage:\n\n📊 Estimated Costs:\n• Visa: \$50-100\n• Flights: Varies by country\n• Hotel: \$50-200/night near Haram\n• Food: \$10-30/day\n• Transport: \$5-20/day\n\n💡 Money-Saving Tips:\n• Book flights 2-3 months early\n• Stay in hotels slightly outside Haram (shuttle available)\n• Eat at local restaurants, not hotel restaurants\n• Use public transport or walk\n• Buy Ihram supplies before arriving\n\n📱 Use the Expenses tab in Rafiq to track all your spending!\n\n⚠️ Hidden Costs:\n• Laundry services\n• International roaming charges\n• Tips and gratuities\n• Souvenirs and gifts\n\nPlan wisely and travel light! 🧳";
    } else if (query.contains('food') || query.contains('health')) {
      reply = "🍽️ Food & Health Tips for Pilgrims:\n\n🥗 Nutrition:\n• Eat light, balanced meals\n• Drink plenty of Zamzam water (it's blessed and hydrating!)\n• Avoid heavy, oily food before rituals\n• Carry energy bars or dates for quick energy\n\n💪 Health:\n• Wear comfortable walking shoes — you'll walk 10-15 km daily\n• Apply sunscreen even when it's cloudy\n• Rest during the hottest hours (12-3 PM)\n• Take vitamin C supplements to boost immunity\n\n⚠️ Common Issues:\n• Heat exhaustion: Seek shade, drink water, cool down\n• Foot blisters: Carry band-aids and change socks often\n• Crowd fatigue: Take breaks between rituals\n• Stomach issues: Stick to clean, well-cooked food\n\n🏥 Free medical services are available around Masjid al-Haram.\n\nTake care of your body — it's an amanah! 🤲";
    } else if (query.contains('group') || query.contains('safe') || query.contains('together')) {
      reply = "👥 Group Safety Tips:\n\n📍 Stay Connected:\n• Create a group in Rafiq using a group code\n• Share your code with all companions\n• Enable location sharing so everyone can see each other on the map\n• Set a meeting point in case anyone gets separated\n\n🚨 If Someone Gets Lost:\n1. Stay at your last known location\n2. Use the Navigation feature in Rafiq to find each other\n3. Contact your group leader\n4. Ask security officers for help — they're very helpful\n\n💡 Pro Tips:\n• Wear distinctive clothing or accessories for easy spotting\n• Take a photo of your group each morning\n• Memorize your hotel name and address in Arabic\n• Keep a charged phone at all times\n\n📌 Meeting Points:\n• Gate 79 (near Safa) is a popular meeting point\n• King Fahd Gate entrance is easy to find\n\nStay together, stay safe! 🤲";
    }

    _chatHistory.add({
      'sender': 'assistant',
      'text': reply,
      'time': 'Just now',
    });
    notifyListeners();
  }

  // --- Firebase Sync Helpers ---
  void _syncRitualsToFirestore() async {
    try {
      await _firestore?.collection('trips').doc('ahmed_family').collection('rituals').doc('status').set({
        'progress': getRitualProgress(),
        'active_step': getActiveStepIndex(),
        'last_updated': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Firestore Sync Error (Rituals): $e");
    }
  }

  void _syncExpenseToFirestore(Expense expense) async {
    try {
      await _firestore?.collection('trips').doc('ahmed_family').collection('expenses').add({
        'title': expense.title,
        'amount': expense.amount,
        'category': expense.category,
        'date': expense.date,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Firestore Sync Error (Expenses): $e");
    }
  }

  void _syncDeleteExpenseToFirestore(int index) async {
    // Re-sync the entire expense list to Firestore
    try {
      final ref = _firestore?.collection('trips').doc('ahmed_family').collection('expenses');
      if (ref != null) {
        // Delete all and re-add current list
        final snapshot = await ref.get();
        for (final doc in snapshot.docs) {
          await doc.reference.delete();
        }
        for (final expense in _expenses) {
          await ref.add({
            'title': expense.title,
            'amount': expense.amount,
            'category': expense.category,
            'date': expense.date,
            'timestamp': FieldValue.serverTimestamp(),
          });
        }
      }
    } catch (e) {
      print("Firestore Sync Error (Delete Expense): $e");
    }
  }

  /// Load expenses from Firestore on startup
  Future<void> _loadExpensesFromFirestore() async {
    try {
      final ref = _firestore?.collection('trips').doc('ahmed_family').collection('expenses');
      if (ref != null) {
        final snapshot = await ref.orderBy('timestamp', descending: true).get();
        if (snapshot.docs.isNotEmpty) {
          _expenses = snapshot.docs.map((doc) {
            final data = doc.data();
            return Expense(
              title: data['title'] ?? '',
              amount: (data['amount'] ?? 0).toDouble(),
              category: data['category'] ?? 'Other',
              date: data['date'] ?? '',
            );
          }).toList();
          _saveExpensesLocally(); // cache locally
          notifyListeners();
          print("DataService: Loaded ${_expenses.length} expenses from Firestore.");
        }
      }
    } catch (e) {
      print("Firestore Load Error (Expenses): $e");
    }
  }

  // --- Local Persistence (SharedPreferences) ---
  Future<void> _saveExpensesLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _expenses.map((e) => e.toMap()).toList();
      await prefs.setString('saved_expenses', jsonEncode(jsonList));
    } catch (_) {}
  }

  Future<void> _loadExpensesLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final json = prefs.getString('saved_expenses');
      if (json != null && json.isNotEmpty) {
        final List<dynamic> list = jsonDecode(json);
        _expenses = list.map((item) => Expense.fromMap(Map<String, dynamic>.from(item))).toList();
        print("DataService: Loaded ${_expenses.length} expenses from local storage.");
      }
      // Also restore currency
      final savedCurrency = prefs.getString('saved_currency');
      if (savedCurrency != null && _currencies.containsKey(savedCurrency)) {
        _selectedCurrency = savedCurrency;
      }
    } catch (_) {}
  }

  Future<void> _saveCurrencyLocally() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('saved_currency', _selectedCurrency);
    } catch (_) {}
  }
}
