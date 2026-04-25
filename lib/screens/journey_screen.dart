import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';

class _Phase {
  final String label;
  final Color color;
  final List<_JMilestone> milestones;
  const _Phase(
      {required this.label, required this.color, required this.milestones});
}

class _JMilestone {
  final int weekStart;
  final int weekEnd;
  final String emoji;
  final String title;
  final String subtitle;
  final String detail;
  final List<String> bullets;
  const _JMilestone({
    required this.weekStart,
    required this.weekEnd,
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.bullets,
  });
}

const List<_Phase> _phases = [
  _Phase(
    label: "First Trimester",
    color: Color(0xFFE84393),
    milestones: [
      _JMilestone(
        weekStart: 1,
        weekEnd: 4,
        emoji: "🌱",
        title: "Conception",
        subtitle: "The beginning of life",
        detail:
            "Fertilisation occurs and the embryo travels to the uterus for implantation. The neural tube, heart, and early organ foundations begin forming.",
        bullets: [
          "Start folic acid 400–800 mcg daily",
          "Avoid alcohol, smoking & raw fish",
          "Book your first prenatal appointment",
          "Nausea and breast tenderness may begin",
        ],
      ),
      _JMilestone(
        weekStart: 5,
        weekEnd: 8,
        emoji: "❤️",
        title: "Heartbeat",
        subtitle: "Embryonic development",
        detail:
            "Baby's heart begins beating — visible on ultrasound around week 6. Tiny arm and leg buds appear, and facial features start taking shape.",
        bullets: [
          "First ultrasound usually at week 6–8",
          "Morning sickness often peaks now",
          "Heart is beating ~150 bpm",
          "Eyes, ears, and nose are forming",
        ],
      ),
      _JMilestone(
        weekStart: 9,
        weekEnd: 12,
        emoji: "🎉",
        title: "First Trimester End",
        subtitle: "Features become defined",
        detail:
            "Your baby is now officially a fetus. Fingers and toes are fully separated, bones are hardening, and the risk of miscarriage drops significantly.",
        bullets: [
          "Nuchal translucency scan at week 11–13",
          "Nausea often eases after week 12",
          "Baby can move, kick, and swallow",
          "Placenta is taking over hormone production",
        ],
      ),
    ],
  ),
  _Phase(
    label: "Second Trimester",
    color: Color(0xFF00B09B),
    milestones: [
      _JMilestone(
        weekStart: 13,
        weekEnd: 20,
        emoji: "📈",
        title: "Rapid Growth",
        subtitle: "The golden trimester",
        detail:
            "Energy returns for most mothers. Baby's skeleton, organs, and muscles are developing rapidly. You'll likely feel the first movements (quickening) around week 16–20.",
        bullets: [
          "Anatomy scan (mid-pregnancy) at week 18–20",
          "First baby kicks felt — enjoy every one!",
          "Sleep on your left side for best blood flow",
          "Hair, eyebrows, and fingerprints forming",
        ],
      ),
      _JMilestone(
        weekStart: 21,
        weekEnd: 27,
        emoji: "💪",
        title: "Viability Milestone",
        subtitle: "Baby can hear your voice",
        detail:
            "Baby reaches viability at week 24 — meaning survival outside the womb is possible with medical care. Eyes begin to open and close, and baby responds to sound and light.",
        bullets: [
          "Gestational diabetes screening at week 24–28",
          "Baby's lungs are maturing rapidly",
          "Kicks become stronger and more regular",
          "Start counting kick cycles daily",
        ],
      ),
    ],
  ),
  _Phase(
    label: "Third Trimester",
    color: Color(0xFF3A86FF),
    milestones: [
      _JMilestone(
        weekStart: 28,
        weekEnd: 32,
        emoji: "🍼",
        title: "Third Trimester",
        subtitle: "Final growth phase begins",
        detail:
            "Baby is gaining weight rapidly — about 200 g per week. Brain development accelerates. Baby often moves to a head-down position in preparation for birth.",
        bullets: [
          "Rhesus factor injection if Rh-negative",
          "Start packing your hospital bag",
          "Attend breastfeeding preparation class",
          "Swelling, heartburn, and backache common",
        ],
      ),
      _JMilestone(
        weekStart: 33,
        weekEnd: 36,
        emoji: "🎀",
        title: "Nearly Full Term",
        subtitle: "Final preparations",
        detail:
            "Most organs are fully mature. Baby is plumping up with fat layers. Movements may feel less frequent as space becomes limited — but they should still be regular.",
        bullets: [
          "Weekly prenatal visits begin at week 36",
          "Baby likely head-down by week 36",
          "Braxton Hicks contractions increase",
          "Finalise your birth plan with your doctor",
        ],
      ),
      _JMilestone(
        weekStart: 37,
        weekEnd: 40,
        emoji: "👶",
        title: "Full Term — Birth Ready",
        subtitle: "Any day now!",
        detail:
            "Baby is fully developed and ready to meet the world. Labour can begin at any time. Call your doctor if contractions are regular, your water breaks, or bleeding occurs.",
        bullets: [
          "Contractions every 5 min → go to hospital",
          "Water breaking → go to hospital immediately",
          "Baby is fully developed and ready",
          "You've done an incredible job — almost there!",
        ],
      ),
    ],
  ),
];

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key});

  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  int? _expandedIndex; // global flat index of expanded card

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // Flat list of all milestones in order
  List<({_Phase phase, _JMilestone m, int flatIndex})> get _flat {
    final list = <({_Phase phase, _JMilestone m, int flatIndex})>[];
    int i = 0;
    for (final phase in _phases) {
      for (final m in phase.milestones) {
        list.add((phase: phase, m: m, flatIndex: i));
        i++;
      }
    }
    return list;
  }

  /// Returns flat index of the milestone whose range contains [week],
  /// clamped to valid bounds.
  int _activeIndex(int week) {
    final items = _flat;
    for (int i = items.length - 1; i >= 0; i--) {
      if (week >= items[i].m.weekStart) return i;
    }
    return 0;
  }

  DateTime _calculateDueDate(int currentWeek) {
    final weeksRemaining = (40 - currentWeek).clamp(0, 40);
    return DateTime.now().add(Duration(days: weeksRemaining * 7));
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month - 1];
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PregnancyProvider>();
    final week = provider.currentWeek.clamp(1, 40);
    final progress = week / 40.0;
    final activeIdx = _activeIndex(week);
    final items = _flat;

    // Due date calculations
    final dueDate = _calculateDueDate(week);
    final daysRemaining =
        dueDate.difference(DateTime.now()).inDays.clamp(0, 280);

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: FadeTransition(
        opacity: _fade,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              backgroundColor: AppTheme.primaryColor,
              title: Text(
                "Your Journey",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE84393), Color(0xFFFF6B9D)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            "Your Journey",
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Week $week of 40 · ${provider.pregnancyStageName}",
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(height: 14),
                          // Progress bar
                          Stack(
                            children: [
                              Container(
                                height: 10,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                              FractionallySizedBox(
                                widthFactor: progress,
                                child: Container(
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.5),
                                        blurRadius: 6,
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "${(progress * 100).toStringAsFixed(0)}% complete · ${provider.remainingWeeks} weeks to go",
                            style: GoogleFonts.nunito(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
                child: Row(
                  children: _phases.map((p) {
                    return Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          color: p.color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: p.color.withOpacity(0.3), width: 1),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: p.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              p.label.replaceAll(" ", "\n"),
                              textAlign: TextAlign.center,
                              style: GoogleFonts.nunito(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: p.color,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 28, 22, 0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.grey.shade200, width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryColor.withOpacity(0.06),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Physical Calendar Icon Graphic
                      Container(
                        width: 90,
                        height: 105,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Calendar Red Top Binder
                            Container(
                              height: 30,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE84393), // Match primary theme
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(14)),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  _calendarRing(),
                                  _calendarRing(),
                                  _calendarRing(),
                                ],
                              ),
                            ),
                            // Calendar Body
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    _getMonthName(dueDate.month).toUpperCase(),
                                    style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.grey.shade500,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  Text(
                                    "${dueDate.day}",
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textDarkColor,
                                      height: 1.1,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      // Details Side
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "ESTIMATED DUE DATE",
                                style: GoogleFonts.nunito(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryColor,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "${_getMonthName(dueDate.month)} ${dueDate.day}, ${dueDate.year}",
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDarkColor,
                              ),
                            ),
                            Text(
                              "$daysRemaining days to go! ⏳",
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textLightColor,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 40),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  childCount: items.length,
                  (context, listIdx) {
                    final item = items[listIdx];
                    final isActive = listIdx == activeIdx;
                    final isDone = listIdx < activeIdx;
                    final isLast = listIdx == items.length - 1;

                    // Check if this is the first milestone of its phase
                    final isPhaseFirst = listIdx == 0 ||
                        items[listIdx - 1].phase.label != item.phase.label;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Phase header chip
                        if (isPhaseFirst) ...[
                          if (listIdx != 0) const SizedBox(height: 10),
                          _PhaseChip(phase: item.phase),
                          const SizedBox(height: 16),
                        ],

                        // Milestone row
                        _MilestoneRow(
                          phase: item.phase,
                          milestone: item.m,
                          isActive: isActive,
                          isDone: isDone,
                          isLast: isLast,
                          isExpanded: _expandedIndex == listIdx,
                          onTap: () => setState(() {
                            _expandedIndex =
                                _expandedIndex == listIdx ? null : listIdx;
                          }),
                          currentWeek: week,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Visual helper for calendar rings
  Widget _calendarRing() {
    return Container(
      width: 8,
      height: 18,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.shade400, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 2,
              offset: const Offset(0, 1),
            )
          ]),
    );
  }
}

class _PhaseChip extends StatelessWidget {
  final _Phase phase;
  const _PhaseChip({required this.phase});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [phase.color, phase.color.withOpacity(0.75)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: phase.color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            phase.label,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneRow extends StatelessWidget {
  final _Phase phase;
  final _JMilestone milestone;
  final bool isActive;
  final bool isDone;
  final bool isLast;
  final bool isExpanded;
  final VoidCallback onTap;
  final int currentWeek;

  const _MilestoneRow({
    required this.phase,
    required this.milestone,
    required this.isActive,
    required this.isDone,
    required this.isLast,
    required this.isExpanded,
    required this.onTap,
    required this.currentWeek,
  });

  @override
  Widget build(BuildContext context) {
    final Color nodeColor =
        isDone || isActive ? phase.color : Colors.grey.shade300;
    final Color lineColor = isDone ? phase.color : Colors.grey.shade200;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 44,
            child: Column(
              children: [
                // Node circle
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: isActive ? 44 : 36,
                  height: isActive ? 44 : 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: nodeColor,
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: phase.color.withOpacity(0.45),
                              blurRadius: 14,
                              spreadRadius: 2,
                            )
                          ]
                        : [],
                    border: Border.all(
                      color: isDone || isActive
                          ? phase.color
                          : Colors.grey.shade300,
                      width: isActive ? 3 : 2,
                    ),
                  ),
                  child: Center(
                    child: isDone
                        ? const Icon(Icons.check_rounded,
                            size: 18, color: Colors.white)
                        : Text(
                            milestone.emoji,
                            style: TextStyle(fontSize: isActive ? 20 : 16),
                          ),
                  ),
                ),
                // Vertical connector line
                if (!isLast)
                  Expanded(
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: isActive ? 3 : 2,
                        decoration: BoxDecoration(
                          color: lineColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
              child: GestureDetector(
                onTap: onTap,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isActive
                          ? phase.color.withOpacity(0.5)
                          : isDone
                              ? phase.color.withOpacity(0.2)
                              : Colors.grey.shade200,
                      width: isActive ? 2 : 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: phase.color.withOpacity(0.15),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            )
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            )
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Card header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Week badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 9, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: (isActive || isDone)
                                          ? phase.color.withOpacity(0.12)
                                          : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      "Week ${milestone.weekStart}–${milestone.weekEnd}",
                                      style: GoogleFonts.nunito(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: (isActive || isDone)
                                            ? phase.color
                                            : Colors.grey,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    milestone.title,
                                    style: GoogleFonts.playfairDisplay(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: isActive
                                          ? phase.color
                                          : isDone
                                              ? const Color(0xFF2D2D2D)
                                              : Colors.grey.shade500,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    milestone.subtitle,
                                    style: GoogleFonts.nunito(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Status badge / expand icon
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                if (isActive)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: phase.color,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "Now",
                                      style: GoogleFonts.nunito(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  )
                                else if (isDone)
                                  Icon(Icons.check_circle_rounded,
                                      size: 20, color: phase.color)
                                else
                                  Icon(Icons.lock_outline_rounded,
                                      size: 18, color: Colors.grey.shade300),
                                const SizedBox(height: 8),
                                AnimatedRotation(
                                  turns: isExpanded ? 0.5 : 0,
                                  duration: const Duration(milliseconds: 250),
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20,
                                    color: isActive || isDone
                                        ? phase.color
                                        : Colors.grey.shade300,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      AnimatedCrossFade(
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild:
                            _ExpandedDetail(milestone: milestone, phase: phase),
                        crossFadeState: isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 280),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedDetail extends StatelessWidget {
  final _JMilestone milestone;
  final _Phase phase;
  const _ExpandedDetail({required this.milestone, required this.phase});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: phase.color.withOpacity(0.15), height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Text(
            milestone.detail,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF4A4A4A),
              height: 1.6,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "What to expect",
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: phase.color,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              ...milestone.bullets.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 5),
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: phase.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            b,
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF4A4A4A),
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ],
    );
  }
}
