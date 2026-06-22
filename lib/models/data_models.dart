class UserProfile {
  final String uid;
  String displayName;
  final String email;
  String pilgrimage;
  String nationality;
  String groupCode;
  String photoUrl;
  final DateTime joinedAt;

  UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.pilgrimage = 'Umrah',
    this.nationality = '',
    this.groupCode = '',
    this.photoUrl = '',
    DateTime? joinedAt,
  }) : joinedAt = joinedAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'displayName': displayName,
    'email': email,
    'pilgrimage': pilgrimage,
    'nationality': nationality,
    'groupCode': groupCode,
    'photoUrl': photoUrl,
    'joinedAt': joinedAt.toIso8601String(),
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
    uid: map['uid'] ?? '',
    displayName: map['displayName'] ?? '',
    email: map['email'] ?? '',
    pilgrimage: map['pilgrimage'] ?? 'Umrah',
    nationality: map['nationality'] ?? '',
    groupCode: map['groupCode'] ?? '',
    photoUrl: map['photoUrl'] ?? '',
    joinedAt: map['joinedAt'] != null ? DateTime.tryParse(map['joinedAt']) : null,
  );
}

class RitualStep {
  final int id;
  final int stepNumber;
  final String title;
  final String description;
  bool isCompleted;
  bool isActive;
  final String? arabicDua;
  final String? englishTranslation;

  RitualStep({
    required this.id,
    required this.stepNumber,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.isActive = false,
    this.arabicDua,
    this.englishTranslation,
  });
}

class GroupMember {
  final String name;
  final String initials;
  final String avatarUrl;
  bool isOnline;
  double latitude;
  double longitude;
  DateTime lastSeen;

  GroupMember({
    required this.name,
    required this.initials,
    this.avatarUrl = '',
    this.isOnline = true,
    this.latitude = 0.0,
    this.longitude = 0.0,
    DateTime? lastSeen,
  }) : lastSeen = lastSeen ?? DateTime.now();
}

class MeetingPoint {
  final String title;
  final String time;
  final String timeDetail;
  final String arrivalDetail;

  MeetingPoint({
    required this.title,
    required this.time,
    required this.timeDetail,
    required this.arrivalDetail,
  });
}

class Expense {
  final String title;
  final double amount;
  final String category;
  final String date;

  Expense({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'amount': amount,
    'category': category,
    'date': date,
  };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
    title: map['title'] ?? '',
    amount: (map['amount'] ?? 0).toDouble(),
    category: map['category'] ?? 'Other',
    date: map['date'] ?? '',
  );
}

class GroupNotification {
  final String id;
  final String title;
  final String message;
  final String type; // 'join', 'leave', 'sos', 'location'
  final DateTime timestamp;
  bool isRead;

  GroupNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    DateTime? timestamp,
    this.isRead = false,
  }) : timestamp = timestamp ?? DateTime.now();
}
