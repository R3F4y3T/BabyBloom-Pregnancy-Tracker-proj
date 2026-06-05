import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/firebase_service.dart';

class QuestionForDoctor {
  final String id;
  String question;
  bool isAsked;
  final DateTime createdAt;

  QuestionForDoctor({
    required this.id,
    required this.question,
    this.isAsked = false,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'isAsked': isAsked,
        'createdAt': createdAt.toIso8601String(),
      };

  factory QuestionForDoctor.fromJson(Map<String, dynamic> json) =>
      QuestionForDoctor(
        id: json['id'],
        question: json['question'],
        isAsked: json['isAsked'] ?? false,
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class HealthSolution {
  final String title;
  final String description;
  final String icon;
  final String category;
  final List<String> steps;

  HealthSolution({
    required this.title,
    required this.description,
    required this.icon,
    required this.category,
    required this.steps,
  });
}

class Symptom {
  final String name;
  final String emoji;
  final String category;
  bool isSelected;
  DateTime? loggedAt;
  int severity;

  Symptom({
    required this.name,
    required this.emoji,
    required this.category,
    this.isSelected = false,
    this.loggedAt,
    this.severity = 3,
  });

  void toggleSelection() {
    isSelected = !isSelected;
    loggedAt = isSelected ? DateTime.now() : null;
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'emoji': emoji,
        'category': category,
        'isSelected': isSelected,
        'loggedAt': loggedAt?.toIso8601String(),
        'severity': severity,
      };
}

class Milestone {
  final int weekStart;
  final int weekEnd;
  final String title;
  final String description;
  final String emoji;
  bool isAchieved;

  Milestone({
    required this.weekStart,
    required this.weekEnd,
    required this.title,
    required this.description,
    required this.emoji,
    this.isAchieved = false,
  });
}

class BabyDevelopment {
  final int week;
  final String emoji;
  final String size;
  final String weight;
  final String description;
  final List<String> features;

  const BabyDevelopment({
    required this.week,
    required this.emoji,
    required this.size,
    required this.weight,
    required this.description,
    required this.features,
  });
}

class HealthMetric {
  final String name;
  final String unit;
  final double value;
  final DateTime recordedAt;
  final bool isNormal;

  HealthMetric({
    required this.name,
    required this.unit,
    required this.value,
    required this.recordedAt,
    required this.isNormal,
  });
}

class DailyLog {
  final DateTime date;
  final List<Symptom> symptoms;
  final String? notes;
  final int? mood;
  final List<String> activities;

  DailyLog({
    required this.date,
    required this.symptoms,
    this.notes,
    this.mood,
    this.activities = const [],
  });
}

class MoodEntry {
  final DateTime date;
  final int mood;
  final String label;
  final String emoji;

  MoodEntry({
    required this.date,
    required this.mood,
    required this.label,
    required this.emoji,
  });
}

class DischargeEntry {
  final DateTime date;
  final String type;
  final int amount;

  DischargeEntry({
    required this.date,
    required this.type,
    required this.amount,
  });
}

class PregnancyProvider extends ChangeNotifier {
  bool _hasAttemptedLoad = false;
  bool _isLoadingData = false;
  String? _lastLoadedUserId;

  bool get hasAttemptedLoad => _hasAttemptedLoad;
  bool get isLoadingData => _isLoadingData;

  String _userName = "Expecting Mother";
  bool _isSetupComplete = false;
  String _emotionalState = "Excited";
  double _height = 160.0;
  double _weight = 65.0;
  bool _useMetricUnits = true;
  bool _isDarkMode = false;

  final int _totalWeeks = 40;
  DateTime _dueDate = DateTime.now().add(const Duration(days: 140));
  DateTime _conceptionDate = DateTime.now().subtract(const Duration(days: 140));
  DateTime _pregnancyStartDate =
      DateTime.now().subtract(const Duration(days: 140));

  final List<Symptom> _symptoms = [
    Symptom(name: "Nausea", emoji: "🤢", category: "digestive"),
    Symptom(name: "Fatigue", emoji: "😴", category: "physical"),
    Symptom(name: "Cramps", emoji: "😖", category: "physical"),
    Symptom(name: "Backache", emoji: "🤕", category: "physical"),
    Symptom(name: "Headache", emoji: "🧠", category: "physical"),
    Symptom(name: "Heartburn", emoji: "🔥", category: "digestive"),
    Symptom(name: "Swelling", emoji: "💧", category: "physical"),
    Symptom(name: "Mood Swing", emoji: "😭", category: "emotional"),
    Symptom(name: "Anxiety", emoji: "😰", category: "emotional"),
    Symptom(name: "Constipation", emoji: "🚽", category: "digestive"),
  ];

  late Map<int, BabyDevelopment> _babyDevelopmentData;

  final List<DailyLog> _dailyLogs = [];
  final List<HealthMetric> _healthMetrics = [];
  final List<MoodEntry> _moodEntries = [];
  final List<DischargeEntry> _dischargeEntries = [];
  List<QuestionForDoctor> _doctorQuestions = [];

  late List<Milestone> _milestones;

  String get userName => _userName;
  bool get isSetupComplete => _isSetupComplete;

  int get currentWeek {
    final daysSinceLMP = DateTime.now().difference(_pregnancyStartDate).inDays;
    return (daysSinceLMP ~/ 7).clamp(1, _totalWeeks);
  }

  int get totalWeeks => _totalWeeks;
  double get progressPercentage => (currentWeek / _totalWeeks) * 100;
  int get remainingDays => _dueDate.difference(DateTime.now()).inDays;
  int get remainingWeeks => remainingDays ~/ 7;
  DateTime get dueDate => _dueDate;
  DateTime get conceptionDate => _conceptionDate;
  DateTime get pregnancyStartDate => _pregnancyStartDate;

  String get greetingText {
    final hour = DateTime.now().hour;
    final name = userName.isEmpty ? "Mama" : userName.split(' ').first;
    if (hour < 12) return "Good morning, $name! 🌅";
    if (hour < 17) return "Good afternoon, $name! 🌤️";
    if (hour < 21) return "Good evening, $name! 🌆";
    return "Sweet dreams, $name! 🌙";
  }

  String get pregnancyStatusText {
    if (!_isSetupComplete) return "Let's start your pregnancy journey!";
    return "Week $currentWeek of $_totalWeeks • $remainingWeeks weeks to go! 👶";
  }

  String get emotionalState => _emotionalState;
  double get height => _height;
  double get weight => _weight;
  bool get useMetricUnits => _useMetricUnits;
  bool get isDarkMode => _isDarkMode;
  List<QuestionForDoctor> get doctorQuestions => _doctorQuestions;

  String get heightDisplay => _useMetricUnits
      ? "${_height.toStringAsFixed(0)} cm"
      : "${(_height / 2.54).toStringAsFixed(1)} ft";
  String get weightDisplay => _useMetricUnits
      ? "${_weight.toStringAsFixed(1)} kg"
      : "${(_weight * 2.205).toStringAsFixed(1)} lbs";

  List<MoodEntry> get moodEntries => _moodEntries;
  List<DischargeEntry> get dischargeEntries => _dischargeEntries;

  MoodEntry? getTodayMood() {
    final today = DateTime.now();
    try {
      return _moodEntries.firstWhere((m) =>
          m.date.year == today.year &&
          m.date.month == today.month &&
          m.date.day == today.day);
    } catch (_) {
      return null;
    }
  }

  DischargeEntry? getTodayDischarge() {
    final today = DateTime.now();
    try {
      return _dischargeEntries.firstWhere((d) =>
          d.date.year == today.year &&
          d.date.month == today.month &&
          d.date.day == today.day);
    } catch (_) {
      return null;
    }
  }

  List<Symptom> get symptoms => _symptoms;
  List<Symptom> get selectedSymptoms =>
      _symptoms.where((s) => s.isSelected).toList();
  List<Symptom> get physicalSymptoms =>
      _symptoms.where((s) => s.category == 'physical').toList();
  List<Symptom> get emotionalSymptoms =>
      _symptoms.where((s) => s.category == 'emotional').toList();
  List<Symptom> get digestiveSymptoms =>
      _symptoms.where((s) => s.category == 'digestive').toList();

  List<DailyLog> get dailyLogs => _dailyLogs;
  List<HealthMetric> get healthMetrics => _healthMetrics;
  List<Milestone> get milestones => _milestones;

  String get currentBabyEmoji =>
      _babyDevelopmentData[currentWeek]?.emoji ?? "👶";
  String get currentBabySize =>
      _babyDevelopmentData[currentWeek]?.size ?? "Baby";
  String get currentBabyWeight =>
      _babyDevelopmentData[currentWeek]?.weight ?? "—";
  String get babyDescription =>
      _babyDevelopmentData[currentWeek]?.description ?? "Growing beautifully!";
  List<String> get babyFeatures =>
      _babyDevelopmentData[currentWeek]?.features ?? [];

  double get bmi {
    if (_height <= 0 || _weight <= 0) return 0;
    final h = _height / 100;
    return _weight / (h * h);
  }

  String get bmiCategory {
    final v = bmi;
    if (v < 18.5) return "Underweight";
    if (v < 25) return "Normal";
    if (v < 30) return "Overweight";
    return "Obese";
  }

  String get bmiStatus {
    final v = bmi;
    if (v == 0) return "Set your health info";
    if (v < 18.5) return "BMI: ${v.toStringAsFixed(1)} (Underweight)";
    if (v < 25) return "BMI: ${v.toStringAsFixed(1)} (Normal)";
    if (v < 30) return "BMI: ${v.toStringAsFixed(1)} (Overweight)";
    return "BMI: ${v.toStringAsFixed(1)} (Obese)";
  }

  String getPregnancyStage() {
    if (currentWeek < 13) return "First Trimester";
    if (currentWeek < 28) return "Second Trimester";
    return "Third Trimester";
  }

  String get pregnancyStageName {
    final s = getPregnancyStage();
    if (s == "First Trimester") return "First Trimester 🌱";
    if (s == "Second Trimester") return "Second Trimester 🌿";
    return "Third Trimester 🌳";
  }

  String get stageTip {
    if (currentWeek < 13) {
      return "You're in the critical first trimester. Focus on rest, nutrition, and your daily prenatal vitamins.";
    } else if (currentWeek < 28) {
      return "You're glowing! The second trimester is usually the most comfortable — enjoy the energy and feel baby move!";
    } else {
      return "You're in the final stretch! Prioritise rest, monitor baby's movements, and prepare for the big day.";
    }
  }

  PregnancyProvider() {
    _initializeBabyDevelopment();
    _initializeMilestones();
  }

  void _initializeBabyDevelopment() {
    _babyDevelopmentData = {
      1: const BabyDevelopment(
        week: 1,
        emoji: "🌱",
        size: "Poppy seed",
        weight: "< 1 g",
        description: "Pregnancy begins! Fertilisation and early cell division.",
        features: ["Conception", "Cell division begins"],
      ),
      2: const BabyDevelopment(
        week: 2,
        emoji: "🌱",
        size: "Poppy seed",
        weight: "< 1 g",
        description: "Embryo implanting in the uterine wall.",
        features: ["Implantation", "Cells multiplying"],
      ),
      3: const BabyDevelopment(
        week: 3,
        emoji: "🌱",
        size: "Sesame seed",
        weight: "< 1 g",
        description: "Germ layers forming — brain, spine, and organs begin.",
        features: ["Germ layers forming", "Neural plate developing"],
      ),
      4: const BabyDevelopment(
        week: 4,
        emoji: "🌱",
        size: "Poppy seed",
        weight: "< 1 g",
        description: "Embryo now detectable. Heart may begin to form.",
        features: ["Heart formation starts", "Brain beginning"],
      ),
      5: const BabyDevelopment(
        week: 5,
        emoji: "🫐",
        size: "Blueberry",
        weight: "< 1 g",
        description: "Heartbeat visible on ultrasound. Brain developing fast.",
        features: ["Heartbeat visible", "Brain develops"],
      ),
      6: const BabyDevelopment(
        week: 6,
        emoji: "🫐",
        size: "Blueberry",
        weight: "1 g",
        description: "Heart beating steadily. Neural tube closes.",
        features: ["Heart beating", "Neural tube forming"],
      ),
      7: const BabyDevelopment(
        week: 7,
        emoji: "🫐",
        size: "Blueberry",
        weight: "1 g",
        description: "Eyes and ears starting to form. Arm and leg buds appear.",
        features: ["Eyes developing", "Limb buds forming"],
      ),
      8: const BabyDevelopment(
        week: 8,
        emoji: "🍇",
        size: "Grape",
        weight: "1 g",
        description: "End of embryonic period — now a fetus! Fingers forming.",
        features: ["Fingers forming", "Brain waves detectable"],
      ),
      9: const BabyDevelopment(
        week: 9,
        emoji: "🍇",
        size: "Grape",
        weight: "2 g",
        description: "Fetal period begins. Distinct facial features appear.",
        features: ["Fingers separating", "Facial features forming"],
      ),
      10: const BabyDevelopment(
        week: 10,
        emoji: "🍓",
        size: "Strawberry",
        weight: "4 g",
        description: "Toes forming. Ears becoming visible.",
        features: ["Toes forming", "Ears visible"],
      ),
      11: const BabyDevelopment(
        week: 11,
        emoji: "🍑",
        size: "Fig",
        weight: "7 g",
        description: "Teeth buds forming. Bones beginning to harden.",
        features: ["Teeth forming", "Bones hardening"],
      ),
      12: const BabyDevelopment(
        week: 12,
        emoji: "🍑",
        size: "Plum",
        weight: "14 g",
        description: "End of first trimester! Fingers and toes fully distinct.",
        features: ["Fingers & toes distinct", "Nuchal scan window"],
      ),
      13: const BabyDevelopment(
        week: 13,
        emoji: "🍋",
        size: "Lime",
        weight: "23 g",
        description: "Second trimester begins. Fingerprints forming.",
        features: ["Fingerprints forming", "Vocal cords developing"],
      ),
      14: const BabyDevelopment(
        week: 14,
        emoji: "🍋",
        size: "Lemon",
        weight: "43 g",
        description: "Taste buds proliferating. Hair follicles forming.",
        features: ["Taste buds", "Hair follicles"],
      ),
      15: const BabyDevelopment(
        week: 15,
        emoji: "🍎",
        size: "Apple",
        weight: "70 g",
        description: "Eyebrows forming. Lanugo (fine hair) covers the body.",
        features: ["Eyebrows forming", "Lanugo develops"],
      ),
      16: const BabyDevelopment(
        week: 16,
        emoji: "🍎",
        size: "Apple",
        weight: "100 g",
        description: "Rapid growth. Skeletal system strengthening.",
        features: ["Nails forming", "Skeletal system"],
      ),
      17: const BabyDevelopment(
        week: 17,
        emoji: "🥑",
        size: "Avocado",
        weight: "140 g",
        description: "Ears well-formed. Baby is actively moving.",
        features: ["Ears well-formed", "Active movements"],
      ),
      18: const BabyDevelopment(
        week: 18,
        emoji: "🥑",
        size: "Avocado",
        weight: "190 g",
        description: "You may feel first flutters! Vernix covering skin.",
        features: ["Vernix develops", "First movements felt"],
      ),
      19: const BabyDevelopment(
        week: 19,
        emoji: "🍌",
        size: "Banana",
        weight: "240 g",
        description: "Baby actively swallowing. Hearing developing.",
        features: ["Fetal hearing", "Swallowing"],
      ),
      20: const BabyDevelopment(
        week: 20,
        emoji: "🍌",
        size: "Banana",
        weight: "300 g",
        description: "HALFWAY! Movements easily felt. Anatomy scan week.",
        features: ["Sleep/wake cycles", "Thumb sucking"],
      ),
      21: const BabyDevelopment(
        week: 21,
        emoji: "🍌",
        size: "Banana",
        weight: "360 g",
        description: "Movements growing stronger. Eyebrows visible.",
        features: ["Eyebrows visible", "Baby hiccups"],
      ),
      22: const BabyDevelopment(
        week: 22,
        emoji: "🌽",
        size: "Corn",
        weight: "430 g",
        description:
            "Baby can sense light through the skin. Taste buds active.",
        features: ["Eyes developing", "Taste buds active"],
      ),
      23: const BabyDevelopment(
        week: 23,
        emoji: "🌽",
        size: "Corn",
        weight: "501 g",
        description: "Can hear your voice clearly. Lungs forming rapidly.",
        features: ["Lungs forming", "Hearing improves"],
      ),
      24: const BabyDevelopment(
        week: 24,
        emoji: "🥕",
        size: "Carrot",
        weight: "600 g",
        description:
            "VIABILITY milestone! Baby could survive outside the womb.",
        features: ["Lungs viable", "Reflexes develop"],
      ),
      25: const BabyDevelopment(
        week: 25,
        emoji: "🥕",
        size: "Carrot",
        weight: "660 g",
        description: "Survival rate improving daily. Responding to sounds.",
        features: ["Taste receptors active", "Responding to sounds"],
      ),
      26: const BabyDevelopment(
        week: 26,
        emoji: "🍊",
        size: "Grapefruit",
        weight: "760 g",
        description: "Eyes can now open! Footprints are unique.",
        features: ["Eyes opening", "Voice box working"],
      ),
      27: const BabyDevelopment(
        week: 27,
        emoji: "🍊",
        size: "Grapefruit",
        weight: "875 g",
        description: "Brain developing rapidly. Eyes open and close.",
        features: ["Eyes open", "Brain waves active"],
      ),
      28: const BabyDevelopment(
        week: 28,
        emoji: "🍆",
        size: "Eggplant",
        weight: "1,000 g",
        description: "THIRD TRIMESTER! Weight gain accelerates rapidly.",
        features: ["Eyes fully open", "Sleep cycles established"],
      ),
      29: const BabyDevelopment(
        week: 29,
        emoji: "🍆",
        size: "Eggplant",
        weight: "1,153 g",
        description: "Baby getting heavier. Bones hardening with calcium.",
        features: ["Hair grows longer", "Bones hardening"],
      ),
      30: const BabyDevelopment(
        week: 30,
        emoji: "🥬",
        size: "Cabbage",
        weight: "1,319 g",
        description: "Brain developing fast. Baby practicing breathing.",
        features: ["Brain developing", "Hair grows"],
      ),
      31: const BabyDevelopment(
        week: 31,
        emoji: "🥬",
        size: "Cabbage",
        weight: "1,502 g",
        description: "Baby practicing breathing movements. Head settling.",
        features: ["Breathing practice", "Head positioning"],
      ),
      32: const BabyDevelopment(
        week: 32,
        emoji: "🍍",
        size: "Pineapple",
        weight: "1,700 g",
        description:
            "Rapid weight gain. Baby often moves to head-down position.",
        features: ["Bones hardening", "Head-down position"],
      ),
      33: const BabyDevelopment(
        week: 33,
        emoji: "🍍",
        size: "Pineapple",
        weight: "1,918 g",
        description: "Layers of fat building. Skin becoming smoother.",
        features: ["Fat layers forming", "Skin smoothing"],
      ),
      34: const BabyDevelopment(
        week: 34,
        emoji: "🍈",
        size: "Honeydew melon",
        weight: "2,146 g",
        description: "Nearly full size! Fingernails hardening.",
        features: ["Fingernails hardening", "Eyes respond to light"],
      ),
      35: const BabyDevelopment(
        week: 35,
        emoji: "🍈",
        size: "Honeydew melon",
        weight: "2,383 g",
        description: "Most organs are mature. Immune system strengthening.",
        features: ["Organs mostly mature", "Immune system building"],
      ),
      36: const BabyDevelopment(
        week: 36,
        emoji: "🎃",
        size: "Pumpkin",
        weight: "2,622 g",
        description: "Nearly full term! Positioned for birth.",
        features: ["Positioned for birth", "Final growth spurt"],
      ),
      37: const BabyDevelopment(
        week: 37,
        emoji: "🎃",
        size: "Pumpkin",
        weight: "2,859 g",
        description: "FULL TERM! All systems mature. Birth can occur any time.",
        features: ["All systems mature", "Birth ready"],
      ),
      38: const BabyDevelopment(
        week: 38,
        emoji: "👶",
        size: "Ready for arrival",
        weight: "3,083 g",
        description: "Fully developed. Waiting for labour to begin.",
        features: ["Fully developed", "Waiting for labour"],
      ),
      39: const BabyDevelopment(
        week: 39,
        emoji: "👶",
        size: "Labour could start soon",
        weight: "3,288 g",
        description: "Labour could begin at any moment!",
        features: ["Fully ready", "Coming very soon!"],
      ),
      40: const BabyDevelopment(
        week: 40,
        emoji: "👶",
        size: "Due date!",
        weight: "3,462 g",
        description: "Due date reached! Baby on the way!",
        features: ["Fully developed", "Ready to meet the world!"],
      ),
    };
  }

  void _initializeMilestones() {
    _milestones = [
      Milestone(
        weekStart: 1,
        weekEnd: 4,
        title: "Conception",
        description: "Pregnancy begins as sperm fertilises the egg.",
        emoji: "🌱",
        isAchieved: currentWeek >= 4,
      ),
      Milestone(
        weekStart: 5,
        weekEnd: 8,
        title: "Embryonic Development",
        description: "Heart starts beating and organs begin forming.",
        emoji: "❤️",
        isAchieved: currentWeek >= 8,
      ),
      Milestone(
        weekStart: 9,
        weekEnd: 12,
        title: "First Trimester End",
        description: "Baby's features become more defined.",
        emoji: "🎉",
        isAchieved: currentWeek >= 12,
      ),
      Milestone(
        weekStart: 13,
        weekEnd: 20,
        title: "Quick Growth Phase",
        description: "Baby is rapidly growing in size and weight.",
        emoji: "📈",
        isAchieved: currentWeek >= 20,
      ),
      Milestone(
        weekStart: 21,
        weekEnd: 27,
        title: "Viability Milestone",
        description: "Baby can survive outside the womb.",
        emoji: "💪",
        isAchieved: currentWeek >= 27,
      ),
      Milestone(
        weekStart: 28,
        weekEnd: 40,
        title: "Third Trimester",
        description: "Final preparations for birth.",
        emoji: "🍼",
        isAchieved: currentWeek >= 40,
      ),
    ];
  }

  Future<void> _syncWeekIfChanged() async {
    try {
      final stored = await FirebaseService.getPregnancyData();
      final storedWeek = stored?['weekNumber'] as int?;
      if (storedWeek != null && storedWeek != currentWeek) {
        debugPrint(
            "📅 Week advanced from $storedWeek → $currentWeek. Syncing to Firestore...");
        await FirebaseService.updatePregnancyWeek(currentWeek);
      }
    } catch (e) {
      debugPrint("❌ Week sync error: $e");
    }
  }

  Future<void> loadUserData() async {
    final currentUserId = FirebaseService.userId;
    if (currentUserId == null) return;

    if (_hasAttemptedLoad && _lastLoadedUserId == currentUserId) return;

    _isLoadingData = true;
    _lastLoadedUserId = currentUserId;
    Future.microtask(() => notifyListeners());

    try {
      debugPrint("🔄 Fetching ALL data for user: $currentUserId");

      final profile = await FirebaseService.getUserProfile();
      if (profile != null && profile['name'] != null) {
        _userName = profile['name'] ?? 'Expecting Mother';
        _height = (profile['height'] ?? 160.0).toDouble();
        _weight = (profile['weight'] ?? 65.0).toDouble();
        _isSetupComplete = true;
      }

      final pregnancyData = await FirebaseService.getPregnancyData();
      if (pregnancyData != null) {
        final lmp = pregnancyData['lastMenstrualPeriod'];
        if (lmp != null) {
          _pregnancyStartDate = DateTime.parse(lmp);
          _dueDate = _pregnancyStartDate.add(const Duration(days: 280));
          _conceptionDate = _pregnancyStartDate.add(const Duration(days: 14));
          _isSetupComplete = true;
          _updateMilestones();
        }
      }

      await _syncWeekIfChanged();

      // ADDED TIMEOUTS TO PREVENT INFINITE HANGING ON WEB
      final dischargeSnap = await FirebaseService.firestore
          .collection('users')
          .doc(currentUserId)
          .collection('discharges')
          .get()
          .timeout(const Duration(seconds: 5));

      _dischargeEntries.clear();
      for (var doc in dischargeSnap.docs) {
        final data = doc.data();
        if (data['date'] != null) {
          _dischargeEntries.add(DischargeEntry(
            date: (data['date'] as Timestamp).toDate(),
            type: data['type']?.toString() ?? '',
            amount: int.tryParse(data['amount'].toString()) ?? 2,
          ));
        }
      }

      final moodsSnap = await FirebaseService.firestore
          .collection('users')
          .doc(currentUserId)
          .collection('moods')
          .get()
          .timeout(const Duration(seconds: 5));

      _moodEntries.clear();
      for (var doc in moodsSnap.docs) {
        final data = doc.data();
        if (data['date'] != null) {
          _moodEntries.add(MoodEntry(
            date: (data['date'] as Timestamp).toDate(),
            mood: data['mood'] ?? 1,
            label: data['label'] ?? 'Happy',
            emoji: data['emoji'] ?? '😊',
          ));
        }
      }

      final todayStr = DateTime.now().toIso8601String().split('T')[0];

      for (var s in _symptoms) {
        s.isSelected = false;
      }

      final symptomsSnap = await FirebaseService.firestore
          .collection('users')
          .doc(currentUserId)
          .collection('symptoms')
          .where('date', isEqualTo: Timestamp.fromDate(DateTime.now()))
          .get()
          .timeout(const Duration(seconds: 5));

      for (var doc in symptomsSnap.docs) {
        final sympDate = (doc['date'] as Timestamp).toDate();
        final sympDateStr = sympDate.toIso8601String().split('T')[0];

        if (sympDateStr == todayStr) {
          final sympName = doc['symptom'];
          final index = _symptoms.indexWhere((s) => s.name == sympName);
          if (index >= 0) {
            _symptoms[index].isSelected = true;
          }
        }
      }
    } catch (e) {
      // NOW, IF IT FAILS, IT WILL CATCH THE ERROR IN 5 SECONDS AND LET YOU INTO THE APP!
      debugPrint("❌ Load user data error: $e");
    } finally {
      _hasAttemptedLoad = true;
      _isLoadingData = false;
      notifyListeners();
    }
  }

  void setupPregnancy({
    required String name,
    required int weekNumber,
    required DateTime lastMenstrualPeriod,
  }) {
    _userName = name;
    _dueDate = lastMenstrualPeriod.add(const Duration(days: 280));
    _pregnancyStartDate = lastMenstrualPeriod;
    _conceptionDate = lastMenstrualPeriod.add(const Duration(days: 14));
    _isSetupComplete = true;
    _updateMilestones();

    FirebaseService.savePregnancyData(pregnancyData: {
      'lastMenstrualPeriod': lastMenstrualPeriod.toIso8601String(),
      'dueDate': _dueDate.toIso8601String(),
      'weekNumber': currentWeek,
    });

    notifyListeners();
  }

  void updateUserName(String name) {
    _userName = name;
    notifyListeners();
  }

  void updateDueDate(DateTime newDueDate) {
    _dueDate = newDueDate;
    _pregnancyStartDate = newDueDate.subtract(const Duration(days: 280));
    _conceptionDate = _pregnancyStartDate.add(const Duration(days: 14));
    _updateMilestones();
    notifyListeners();
  }

  void completeSetup() {
    _isSetupComplete = true;
    notifyListeners();
  }

  void setupUserProfile({
    required String name,
    required double height,
    required double weight,
  }) {
    _userName = name;
    _height = height;
    _weight = weight;
    notifyListeners();
  }

  void updateUserProfile(String name, double height, double weight) {
    _userName = name;
    _height = height;
    _weight = weight;
    notifyListeners();
  }

  void updateHeight(double height, {bool isMetric = true}) {
    _height = isMetric ? height : height * 2.54;
    notifyListeners();
  }

  void updateWeight(double weight, {bool isMetric = true}) {
    _weight = isMetric ? weight : weight / 2.205;
    notifyListeners();
  }

  void updateEmotionalState(String state) {
    _emotionalState = state;
    notifyListeners();
  }

  void toggleMetricUnits() {
    _useMetricUnits = !_useMetricUnits;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void resetSetupState() {
    _hasAttemptedLoad = false;
    _isLoadingData = false;
    _lastLoadedUserId = null;
    _isSetupComplete = false;
    _userName = '';
    _height = 160;
    _weight = 60;
    _emotionalState = 'happy';
    _pregnancyStartDate = DateTime.now();
    _dueDate = DateTime.now().add(const Duration(days: 280));
    _conceptionDate = DateTime.now().subtract(const Duration(days: 14));
    _moodEntries.clear();
    _dischargeEntries.clear();
    _dailyLogs.clear();
    _healthMetrics.clear();
    notifyListeners();
  }

  void logMood(int moodValue, String label, String emoji) {
    final today = DateTime.now();
    _moodEntries.removeWhere((m) =>
        m.date.year == today.year &&
        m.date.month == today.month &&
        m.date.day == today.day);
    _moodEntries.add(
        MoodEntry(date: today, mood: moodValue, label: label, emoji: emoji));
    notifyListeners();
  }

  void logDischarge(String type, int amount) {
    final today = DateTime.now();
    _dischargeEntries.removeWhere((d) =>
        d.date.year == today.year &&
        d.date.month == today.month &&
        d.date.day == today.day);
    _dischargeEntries
        .add(DischargeEntry(date: today, type: type, amount: amount));
    notifyListeners();
  }

  void _updateMilestones() {
    for (var m in _milestones) {
      m.isAchieved = currentWeek >= m.weekEnd;
    }
  }

  void toggleSymptom(int index) {
    if (index >= 0 && index < _symptoms.length) {
      _symptoms[index].toggleSelection();
      notifyListeners();
    }
  }

  void setSeverity(int index, int severity) {
    if (index >= 0 && index < _symptoms.length) {
      _symptoms[index].severity = severity.clamp(0, 5);
      notifyListeners();
    }
  }

  int getSelectedSymptomCount() => _symptoms.where((s) => s.isSelected).length;

  void clearSymptoms() {
    for (var s in _symptoms) {
      s.isSelected = false;
    }
    notifyListeners();
  }

  void addHealthMetric(HealthMetric metric) {
    _healthMetrics.add(metric);
    notifyListeners();
  }

  List<HealthMetric> getMetricsForToday() {
    final today = DateTime.now();
    return _healthMetrics
        .where((m) =>
            m.recordedAt.year == today.year &&
            m.recordedAt.month == today.month &&
            m.recordedAt.day == today.day)
        .toList();
  }

  void addDailyLog(DailyLog log) {
    _dailyLogs.add(log);
    notifyListeners();
  }

  DailyLog? getTodayLog() {
    final today = DateTime.now();
    try {
      return _dailyLogs.firstWhere((log) =>
          log.date.year == today.year &&
          log.date.month == today.month &&
          log.date.day == today.day);
    } catch (_) {
      return null;
    }
  }

  int getSymptomFrequency(String symptomName) {
    return _dailyLogs
        .where((log) =>
            log.symptoms.any((s) => s.name == symptomName && s.isSelected))
        .length;
  }

  double getAverageMood() {
    if (_dailyLogs.isEmpty) return 0;
    return _dailyLogs.fold(0, (sum, log) => sum + (log.mood ?? 0)) /
        _dailyLogs.length;
  }

  int getWeeksUntilDue() => remainingWeeks;

  // --- DOCTOR QUESTIONS METHODS ---
  void addDoctorQuestion(String question) {
    final newQ = QuestionForDoctor(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Simple unique ID
      question: question,
      createdAt: DateTime.now(),
    );
    _doctorQuestions.add(newQ);
    FirebaseService.saveDoctorQuestion(newQ); // We will create this next
    notifyListeners();
  }

  void toggleQuestionAsked(String id) {
    final index = _doctorQuestions.indexWhere((q) => q.id == id);
    if (index != -1) {
      _doctorQuestions[index].isAsked = !_doctorQuestions[index].isAsked;
      FirebaseService.saveDoctorQuestion(_doctorQuestions[index]);
      notifyListeners();
    }
  }

  void deleteDoctorQuestion(String id) {
    _doctorQuestions.removeWhere((q) => q.id == id);
    FirebaseService.deleteDoctorQuestion(id);
    notifyListeners();
  }

  void loadQuestions(List<QuestionForDoctor> loadedQuestions) {
    _doctorQuestions = loadedQuestions;
    notifyListeners();
  }

  List<HealthSolution> getHealthSolutionsForSymptoms() {
    final selectedNames = selectedSymptoms.map((s) => s.name).toSet();
    final List<HealthSolution> solutions = [];

    final Map<String, HealthSolution> map = {
      "Nausea": HealthSolution(
        title: "Managing Nausea",
        description:
            "Eat small, frequent meals throughout the day to settle your stomach.",
        icon: "🤢",
        category: "nutrition",
        steps: [
          "Eat small meals every 2–3 hours",
          "Avoid greasy and spicy foods",
          "Stay hydrated with small, frequent sips",
          "Try ginger tea or ginger candies",
          "Get fresh air and rest when you need it",
        ],
      ),
      "Fatigue": HealthSolution(
        title: "Combating Fatigue",
        description: "Rest is essential — listen to your body's needs.",
        icon: "😴",
        category: "lifestyle",
        steps: [
          "Get 8–10 hours of sleep nightly",
          "Take short naps (20–30 mins) when needed",
          "Eat iron-rich foods: spinach, lentils, beans",
          "Stay hydrated throughout the day",
          "Do gentle exercise like a short daily walk",
        ],
      ),
      "Cramps": HealthSolution(
        title: "Easing Cramps",
        description: "Gentle stretching and warmth can relieve cramping.",
        icon: "😖",
        category: "exercise",
        steps: [
          "Apply a warm (not hot) compress to the area",
          "Do gentle prenatal stretching exercises",
          "Stay well hydrated — dehydration worsens cramps",
          "Rest in a comfortable position",
          "Contact your doctor if cramps are severe or persistent",
        ],
      ),
      "Backache": HealthSolution(
        title: "Relieving Back Pain",
        description: "Maintain proper posture and try supportive exercises.",
        icon: "🤕",
        category: "exercise",
        steps: [
          "Maintain good posture when sitting and standing",
          "Use a pregnancy pillow for lumbar support",
          "Do prenatal yoga or gentle stretching daily",
          "Apply a warm compress to sore areas",
          "Wear supportive, flat-soled shoes",
        ],
      ),
      "Headache": HealthSolution(
        title: "Managing Headaches",
        description: "Stay hydrated and manage stress levels.",
        icon: "🧠",
        category: "lifestyle",
        steps: [
          "Drink water consistently — dehydration is a top cause",
          "Get adequate rest and sleep",
          "Use a cold or warm compress on your temples",
          "Practice relaxation techniques: deep breathing, meditation",
          "Consult your doctor before taking any pain relief",
        ],
      ),
      "Heartburn": HealthSolution(
        title: "Easing Heartburn",
        description:
            "Small meals and avoiding trigger foods make a big difference.",
        icon: "🔥",
        category: "nutrition",
        steps: [
          "Eat 5–6 small meals instead of 3 large ones",
          "Avoid spicy, fatty, and acidic foods",
          "Do not eat within 2–3 hours of bedtime",
          "Stay upright for at least 30 minutes after eating",
          "Warm milk or plain yoghurt can soothe symptoms",
        ],
      ),
      "Swelling": HealthSolution(
        title: "Reducing Swelling",
        description: "Elevate your legs and watch your sodium intake.",
        icon: "💧",
        category: "lifestyle",
        steps: [
          "Elevate your legs above heart level when resting",
          "Reduce salt and processed foods in your diet",
          "Stay active with light exercise like walking or swimming",
          "Wear comfortable compression socks",
          "Avoid standing for long periods without a break",
        ],
      ),
      "Mood Swing": HealthSolution(
        title: "Handling Mood Swings",
        description: "Be kind to yourself and reach out for support.",
        icon: "😭",
        category: "lifestyle",
        steps: [
          "Allow yourself to feel your emotions without judgement",
          "Talk openly to a trusted friend, partner, or family member",
          "Get regular gentle exercise — it boosts endorphins",
          "Keep a regular sleep schedule",
          "Consider prenatal counselling if mood swings are severe",
        ],
      ),
      "Anxiety": HealthSolution(
        title: "Managing Anxiety",
        description:
            "Breathing exercises and connection can significantly help.",
        icon: "😰",
        category: "lifestyle",
        steps: [
          "Practice slow, deep belly breathing for 5 minutes daily",
          "Try prenatal yoga or guided meditation",
          "Talk openly with your healthcare provider",
          "Limit caffeine and screen time before bed",
          "Connect with other pregnant women — you are not alone",
        ],
      ),
      "Constipation": HealthSolution(
        title: "Treating Constipation",
        description: "Increase fibre and water intake naturally.",
        icon: "🚽",
        category: "nutrition",
        steps: [
          "Drink 8–10 glasses of water daily",
          "Eat high-fibre foods: fruits, vegetables, whole grains",
          "Take regular gentle walks to stimulate digestion",
          "Eat prunes, figs, or dried apricots as a natural remedy",
          "Consult your doctor before using any laxative",
        ],
      ),
    };

    for (final name in selectedNames) {
      if (map.containsKey(name)) {
        solutions.add(map[name]!);
      }
    }

    return solutions;
  }

  String getHealthTipsForSymptoms() {
    if (selectedSymptoms.isEmpty) {
      return "No symptoms logged today. You're doing great! 💚";
    }
    final names = selectedSymptoms.map((s) => s.name).join(", ");
    return "Recommendations based on: $names";
  }

  Map<String, dynamic> getDischargeGuidance(String type) {
    final guidance = <String, Map<String, dynamic>>{
      "Egg White": {
        "status": "Normal during pregnancy ✅",
        "description":
            "Clear, stretchy discharge — healthy and indicates good cervical function.",
        "tips": [
          "Stay hydrated and maintain good hygiene",
          "Wear breathable cotton underwear",
          "No action needed unless accompanied by odour or itching",
        ],
        "contact_doctor": false,
        "emoji": "🥚",
      },
      "Creamy": {
        "status": "Common and healthy ✅",
        "description":
            "White/milky discharge (leukorrhea) — very common throughout pregnancy.",
        "tips": [
          "Wear breathable cotton underwear",
          "Keep the area clean and dry",
          "Use a panty liner if the amount is heavy",
          "Avoid douching or scented products entirely",
        ],
        "contact_doctor": false,
        "emoji": "🥛",
      },
      "Watery": {
        "status": "Usually normal ℹ️",
        "description":
            "Thin, clear fluid — common, but continuous leaking needs attention.",
        "tips": [
          "Stay well hydrated and wear breathable clothing",
          "If it is a steady trickle that soaks a pad, contact your doctor — it may be amniotic fluid",
          "Occasional watery discharge is completely normal",
        ],
        "contact_doctor": false,
        "emoji": "💧",
      },
      "Spotting": {
        "status": "Needs monitoring ⚠️",
        "description":
            "Light pink or brown discharge — common in early pregnancy but always monitor.",
        "tips": [
          "Rest and avoid strenuous physical activity",
          "Stay hydrated and try not to stress",
          "If spotting increases, turns bright red, or is painful → contact doctor immediately",
          "Light, brief spotting that stops on its own is usually not serious",
        ],
        "contact_doctor": true,
        "emoji": "🩸",
      },
      "Other": {
        "status": "Seek advice ⚠️",
        "description":
            "Yellow, green, lumpy, or foul-smelling discharge may indicate an infection.",
        "tips": [
          "Do not self-medicate with over-the-counter products",
          "Keep the area clean and dry",
          "Consult your doctor promptly — safe treatments are available during pregnancy",
          "Untreated infections can affect your pregnancy",
        ],
        "contact_doctor": true,
        "emoji": "📝",
      },
    };

    return guidance[type] ??
        {
          "status": "Unknown type",
          "description": "Select a discharge type for personalised guidance.",
          "tips": <String>[],
          "contact_doctor": false,
          "emoji": "❓",
        };
  }

  List<String> getPregnancyTipsForWeek(int week) {
    if (week <= 5) {
      return [
        "💊 Start prenatal vitamins with folic acid (400–800 mcg daily)",
        "🚫 Completely avoid alcohol, smoking, and harmful substances",
        "😴 Get 7–9 hours of sleep and manage stress actively",
        "💧 Drink 8–10 glasses of water daily",
        "🥗 Eat nutrient-rich foods: leafy greens, legumes, whole grains",
        "⚕️ Book your first prenatal appointment if not done yet",
      ];
    } else if (week <= 10) {
      return [
        "🤢 Manage nausea with 6–8 small meals spread through the day",
        "🫖 Try ginger tea or vitamin B6 supplements for nausea relief",
        "💧 Sip water frequently — dehydration worsens morning sickness",
        "🥜 Keep protein-rich snacks handy: nuts, cheese, boiled eggs",
        "😴 Extra rest is essential — your body is working incredibly hard",
        "🚫 Avoid nausea triggers: spicy food, strong smells, greasy meals",
      ];
    } else if (week <= 15) {
      return [
        "🚶 Begin light exercise: 30 minutes of walking or prenatal yoga daily",
        "🥗 Focus on balanced nutrition: protein, calcium, and iron",
        "🥤 Include dairy or fortified alternatives for 1,000 mg calcium daily",
        "🫘 Eat lentils, beans, and lean meat to prevent anaemia",
        "🧘 Continue prenatal vitamins and attend scheduled checkups",
        "💬 Consider joining a prenatal class to connect with other mothers",
      ];
    } else if (week <= 20) {
      return [
        "😴 Sleep on your left side — it improves blood flow to your baby",
        "👗 Switch to maternity clothes for comfort and circulation",
        "🧘 Prenatal yoga helps with flexibility, sleep, and back pain",
        "👂 You may start feeling baby move (quickening) — enjoy it!",
        "🥛 Aim for 1,000 mg of calcium daily: milk, yoghurt, cheese",
        "🧴 Apply belly oil or moisturiser daily to keep skin supple",
      ];
    } else if (week <= 25) {
      return [
        "👣 Start counting kicks — you should feel at least 10 movements per hour",
        "🧘 Do Kegel exercises 20 reps × 3 sets daily for pelvic floor strength",
        "🪑 Use a lumbar support pillow when sitting to prevent back pain",
        "🥗 Eat omega-3-rich foods: salmon, walnuts, flaxseeds",
        "💪 Continue light exercise: walking, swimming, or modified yoga",
        "👥 Discuss your birth plan preferences with your partner and doctor",
      ];
    } else if (week <= 30) {
      return [
        "🩸 Complete gestational diabetes screening (glucose tolerance test)",
        "🥩 Increase iron: red meat, spinach, fortified cereals (27 mg/day)",
        "🥛 Calcium needs are higher now — include 4 dairy servings daily",
        "⏸️ Avoid long periods of standing; elevate feet when resting",
        "🧘 Pelvic floor exercises are more important than ever now",
        "📚 Attend prenatal classes covering labour, delivery, and newborn care",
      ];
    } else if (week <= 35) {
      return [
        "🫁 Practice deep breathing and relaxation for labour preparation",
        "👶 Set up the baby's room, install the car seat, and stock essentials",
        "🎒 Start packing your hospital bag with comfort items for you and baby",
        "🔁 Baby typically moves head-down around weeks 34–36",
        "🧴 Continue daily belly moisturiser — skin is stretching rapidly",
        "💧 Drink plenty of water to maintain healthy amniotic fluid levels",
      ];
    } else {
      return [
        "👣 Monitor baby movements closely — report any significant changes",
        "🚨 Keep your doctor's and hospital's numbers easily accessible",
        "🤸 Try upright positions that may ease early labour: walking, squatting",
        "🎒 Ensure your hospital bag is fully packed and ready to go",
        "😴 Rest as much as possible — conserve energy for labour",
        "🏥 Attend weekly prenatal appointments from week 36 onwards",
        "📱 Call your doctor immediately if: heavy bleeding, severe pain, or fluid leaks",
      ];
    }
  }
}
