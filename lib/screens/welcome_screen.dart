import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';
import '../services/firebase_service.dart';

class _WheelPicker extends StatefulWidget {
  final List<String> items;
  final int initialIndex;
  final ValueChanged<int> onChanged;
  final double width;

  const _WheelPicker({
    Key? key,
    required this.items,
    required this.initialIndex,
    required this.onChanged,
    this.width = 100,
  }) : super(key: key);

  @override
  State<_WheelPicker> createState() => _WheelPickerState();
}

class _WheelPickerState extends State<_WheelPicker> {
  late FixedExtentScrollController _controller;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _controller = FixedExtentScrollController(initialItem: widget.initialIndex);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: 64.0,
        perspective: 0.003,
        diameterRatio: 2.2,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          setState(() => _selectedIndex = index);
          widget.onChanged(index);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          childCount: widget.items.length,
          builder: (context, index) {
            final isSelected = index == _selectedIndex;
            return Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: GoogleFonts.nunito(
                  fontSize: isSelected ? 32 : 24,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                  color: isSelected ? Colors.black : Colors.grey.shade300,
                ),
                child: Text(widget.items[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late TextEditingController _nameController;
  int _currentStep = 0;
  static const int _totalSteps = 5;
  bool _isSaving = false;

  bool _heightMetric = true;
  static final List<String> _cmList =
      List.generate(71, (i) => (140 + i).toString());
  int _heightCmIdx = 21;

  static final List<int> _inchValues = List.generate(49, (i) => 54 + i);
  static final List<String> _inchList =
      _inchValues.map((v) => "${v ~/ 12}' ${v % 12}\"").toList();
  int _heightInIdx = 13;

  bool _weightMetric = true;
  static final List<String> _kgIntList =
      List.generate(111, (i) => (40 + i).toString());
  static final List<String> _kgDecList = List.generate(10, (i) => i.toString());
  int _weightKgIntIdx = 20;
  int _weightKgDecIdx = 0;

  static final List<String> _lbsList =
      List.generate(243, (i) => (88 + i).toString());
  int _weightLbsIdx = 44;

  static final List<String> _years =
      List.generate(60, (i) => (1970 + i).toString());
  int _birthYearIdx = 35;

  int _currentWeek = 20;
  DateTime _lastMenstrualPeriod =
      DateTime.now().subtract(const Duration(days: 140));

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _nextStep() {
    FocusScope.of(context).unfocus();

    if (_currentStep == 0 && _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please enter your name"),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
      return;
    }

    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    } else {
      _completeSetup();
    }
  }

  void _previousStep() {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  Future<void> _completeSetup() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    final name = _nameController.text.trim();
    final heightCm = _heightMetric
        ? (140.0 + _heightCmIdx)
        : (_inchValues[_heightInIdx] * 2.54);
    final weightKg = _weightMetric
        ? (40.0 + _weightKgIntIdx + (_weightKgDecIdx / 10.0))
        : (_lbsList[_weightLbsIdx].contains('.')
            ? double.parse(_lbsList[_weightLbsIdx]) / 2.205
            : (88.0 + _weightLbsIdx) / 2.205);

    try {
      final profileSaved = await FirebaseService.saveUserProfile(
        name: name,
        height: heightCm,
        weight: weightKg,
      );

      final pregnancySaved = await FirebaseService.savePregnancyData(
        pregnancyData: {
          'weekNumber': _currentWeek,
          'lastMenstrualPeriod': _lastMenstrualPeriod.toIso8601String(),
          'dueDate': _lastMenstrualPeriod
              .add(const Duration(days: 280))
              .toIso8601String(),
        },
      );

      if (!profileSaved || !pregnancySaved) {
        debugPrint("⚠️ One or more saves failed — data saved locally only");
      }

      if (!mounted) return;

      final p = context.read<PregnancyProvider>();
      p.setupUserProfile(name: name, height: heightCm, weight: weightKg);
      p.setupPregnancy(
        name: name,
        weekNumber: _currentWeek,
        lastMenstrualPeriod: _lastMenstrualPeriod,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Welcome, $name! Your journey begins now 🌸"),
          backgroundColor: AppTheme.successColor,
          duration: const Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } catch (e) {
      debugPrint("❌ Setup error: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Setup encountered an issue: $e"),
          backgroundColor: AppTheme.dangerColor,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _lastMenstrualPeriod,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (pickedDate != null) {
      setState(() {
        _lastMenstrualPeriod = pickedDate;
        _currentWeek = DateTime.now().difference(pickedDate).inDays ~/ 7;
        if (_currentWeek < 1) _currentWeek = 1;
        if (_currentWeek > 40) _currentWeek = 40;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Row(
                    children: [
                      if (_currentStep > 0)
                        GestureDetector(
                          onTap: _previousStep,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.arrow_back,
                                size: 24, color: Colors.black),
                          ),
                        )
                      else
                        const SizedBox(width: 40),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (_currentStep + 1) / _totalSteps,
                            minHeight: 4,
                            backgroundColor: Colors.grey.shade200,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryColor),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (_currentStep > 0 && _currentStep < _totalSteps - 1)
                        GestureDetector(
                          onTap: _nextStep,
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              "Skip",
                              style: GoogleFonts.nunito(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade400,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 46),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: KeyedSubtree(
                      key: ValueKey(_currentStep),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _buildCurrentStep(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _nextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        disabledBackgroundColor:
                            AppTheme.primaryColor.withOpacity(0.6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                        elevation: 4,
                        shadowColor: AppTheme.primaryColor.withOpacity(0.4),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : Text(
                              _currentStep == _totalSteps - 1
                                  ? "Complete"
                                  : "Next",
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            if (_isSaving)
              Container(
                color: Colors.black.withOpacity(0.15),
                child: const Center(child: SizedBox()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildBirthStep();
      case 2:
        return _buildHeightStep();
      case 3:
        return _buildWeightStep();
      case 4:
        return _buildTimelineStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildHeader(String title, [String? subtitle]) {
    return Column(
      children: [
        const SizedBox(height: 30),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: Colors.black,
            letterSpacing: -0.5,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
                height: 1.4,
              ),
            ),
          ),
        ]
      ],
    );
  }

  Widget _buildPickerRow({required List<Widget> children}) {
    return SizedBox(
      height: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 64,
            decoration: BoxDecoration(
              border: Border.symmetric(
                horizontal: BorderSide(color: AppTheme.primaryLight, width: 2),
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: children,
          ),
        ],
      ),
    );
  }

  TextStyle get _unitTextStyle => GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Colors.grey.shade600,
      );

  Widget _buildNameStep() {
    return SingleChildScrollView(
      child: Column(
        children: [
          _buildHeader(
              "What's Your Name?", "Let's personalise your pregnancy journey"),
          const SizedBox(height: 60),
          TextField(
            controller: _nameController,
            autofocus: true,
            textAlign: TextAlign.center,
            textCapitalization: TextCapitalization.words,
            style: GoogleFonts.nunito(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.black,
            ),
            decoration: InputDecoration(
              hintText: "Enter your name",
              hintStyle: GoogleFonts.nunito(
                fontSize: 24,
                color: Colors.grey.shade300,
                fontWeight: FontWeight.w700,
              ),
              border: InputBorder.none,
              focusedBorder: InputBorder.none,
              enabledBorder: InputBorder.none,
              filled: false,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBirthStep() {
    return Column(
      children: [
        _buildHeader(
          "When were you born?",
          "Knowing your age helps us make better predictions.",
        ),
        Expanded(
          child: Center(
            child: _buildPickerRow(
              children: [
                _WheelPicker(
                  items: _years,
                  initialIndex: _birthYearIdx,
                  width: 140,
                  onChanged: (i) => setState(() => _birthYearIdx = i),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeightStep() {
    return Column(
      children: [
        _buildHeader("How tall are you?"),
        const SizedBox(height: 30),
        _buildUnitToggle(
          isMetric: _heightMetric,
          onToggle: (val) => setState(() => _heightMetric = val),
        ),
        Expanded(
          child: Center(
            child: _buildPickerRow(
              children: _heightMetric
                  ? [
                      _WheelPicker(
                        key: const ValueKey('height_cm'),
                        items: _cmList,
                        initialIndex: _heightCmIdx,
                        width: 100,
                        onChanged: (i) => setState(() => _heightCmIdx = i),
                      ),
                      const SizedBox(width: 8),
                      Text("cm", style: _unitTextStyle),
                    ]
                  : [
                      _WheelPicker(
                        key: const ValueKey('height_in'),
                        items: _inchList,
                        initialIndex: _heightInIdx,
                        width: 160,
                        onChanged: (i) => setState(() => _heightInIdx = i),
                      ),
                    ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeightStep() {
    return Column(
      children: [
        _buildHeader("How much do you weigh?"),
        const SizedBox(height: 30),
        _buildUnitToggle(
          isMetric: _weightMetric,
          onToggle: (val) => setState(() => _weightMetric = val),
        ),
        Expanded(
          child: Center(
            child: _buildPickerRow(
              children: _weightMetric
                  ? [
                      _WheelPicker(
                        key: const ValueKey('weight_kg_int'),
                        items: _kgIntList,
                        initialIndex: _weightKgIntIdx,
                        width: 80,
                        onChanged: (i) => setState(() => _weightKgIntIdx = i),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(".", style: _unitTextStyle),
                      ),
                      _WheelPicker(
                        key: const ValueKey('weight_kg_dec'),
                        items: _kgDecList,
                        initialIndex: _weightKgDecIdx,
                        width: 60,
                        onChanged: (i) => setState(() => _weightKgDecIdx = i),
                      ),
                      const SizedBox(width: 12),
                      Text("kg", style: _unitTextStyle),
                    ]
                  : [
                      _WheelPicker(
                        key: const ValueKey('weight_lbs'),
                        items: _lbsList,
                        initialIndex: _weightLbsIdx,
                        width: 110,
                        onChanged: (i) => setState(() => _weightLbsIdx = i),
                      ),
                      const SizedBox(width: 12),
                      Text("lbs", style: _unitTextStyle),
                    ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineStep() {
    final dueDate = _lastMenstrualPeriod.add(const Duration(days: 280));
    return Column(
      children: [
        _buildHeader(
          "Your Pregnancy Timeline",
          "When was your last menstrual period?",
        ),
        const SizedBox(height: 40),
        GestureDetector(
          onTap: _selectDate,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Last Menstrual Period",
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "${_lastMenstrualPeriod.day}/${_lastMenstrualPeriod.month}/${_lastMenstrualPeriod.year}",
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
                const Icon(Icons.calendar_today_rounded,
                    color: AppTheme.primaryColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryColor.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              _infoRow("📅", "Current Week", "Week $_currentWeek"),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              _infoRow(
                "🎯",
                "Due Date",
                "${dueDate.day}/${dueDate.month}/${dueDate.year}",
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String emoji, String label, String value) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.nunito(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUnitToggle({
    required bool isMetric,
    required ValueChanged<bool> onToggle,
  }) {
    return Container(
      height: 48,
      width: 240,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: isMetric ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: 120,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => onToggle(true),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight:
                            isMetric ? FontWeight.w800 : FontWeight.w600,
                        color: isMetric ? Colors.black : Colors.grey.shade500,
                      ),
                      child: const Text("Metric"),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => onToggle(false),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: GoogleFonts.nunito(
                        fontSize: 14,
                        fontWeight:
                            !isMetric ? FontWeight.w800 : FontWeight.w600,
                        color: !isMetric ? Colors.black : Colors.grey.shade500,
                      ),
                      child: const Text("Imperial"),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
