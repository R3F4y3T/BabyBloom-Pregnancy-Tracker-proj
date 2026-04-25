import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  // State for the interactive checklist
  final Map<String, bool> _checklistState = {
    "Take childbirth classes (Week 28-30)": false,
    "Create birth plan with your doctor": false,
    "Tour the hospital/birthing center": false,
    "Pack hospital bag (Week 36)": false,
    "Install and inspect baby car seat": false,
    "Plan newborn care arrangements": false,
    "Research pain relief options": false,
    "Prepare postpartum recovery space": false,
    "Batch-cook and freeze meals": false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0), // Soft, calming background
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 150.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              title: Text(
                'Learn & Grow 🌱',
                style: GoogleFonts.nunito(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.7),
                      AppTheme.primaryColor,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -30,
                      top: -10,
                      child: Icon(
                        Icons.menu_book_rounded,
                        size: 140,
                        color: Colors.white.withOpacity(0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome text
                  Text(
                    "Your ultimate guide to a healthy,\nhappy pregnancy journey.",
                    style: GoogleFonts.nunito(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textLightColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  _sectionHeader("📅", "Understanding Trimesters"),
                  const SizedBox(height: 16),

                  const _ExpandableTrimesterCard(
                    title: "First Trimester",
                    subtitle: "Weeks 1 - 13 • The Foundation",
                    color: Color(0xFFFFF3E0),
                    accentColor: Color(0xFFE65100),
                    content: [
                      "🧬 Rapid cell division & vital organ formation",
                      "💓 Baby's heart starts beating (around week 6)",
                      "🧠 Neural tube forms the brain & spinal cord",
                    ],
                    dos: [
                      "Take prenatal vitamins daily (critical for folic acid)",
                      "Drink 8-10 glasses of water daily",
                      "Eat small, frequent meals to combat morning sickness",
                      "Rest often—your body is working overtime",
                      "Schedule your first OB/GYN appointment",
                      "Ask your doctor before taking any OTC meds"
                    ],
                    donts: [
                      "Consume raw/undercooked meat, fish, or deli meats",
                      "Use hot tubs, saunas, or take very hot baths",
                      "Clean the cat litter box (risk of toxoplasmosis)"
                    ],
                  ),
                  const SizedBox(height: 12),

                  const _ExpandableTrimesterCard(
                    title: "Second Trimester",
                    subtitle: "Weeks 14 - 27 • The Honeymoon",
                    color: Color(0xFFE0F2F1),
                    accentColor: Color(0xFF00695C),
                    content: [
                      "🦋 First flutters of baby moving (quickening)",
                      "👂 Baby's hearing develops—they can hear your voice!",
                      "⚡ Energy levels usually return & nausea fades",
                    ],
                    dos: [
                      "Start sleeping on your side (preferably the left)",
                      "Begin doing Kegel exercises daily",
                      "Moisturize your stretching belly to prevent itching",
                      "Enjoy prenatal yoga or light swimming",
                      "Plan the nursery and start your baby registry",
                      "Schedule your mid-pregnancy anatomy ultrasound"
                    ],
                    donts: [
                      "Sleep flat on your back for prolonged periods",
                      "Skip dental checkups (pregnancy gingivitis is real)",
                      "Ignore sudden, severe abdominal pain"
                    ],
                  ),
                  const SizedBox(height: 12),

                  const _ExpandableTrimesterCard(
                    title: "Third Trimester",
                    subtitle: "Weeks 28 - 40 • The Final Stretch",
                    color: Color(0xFFFCE4EC),
                    accentColor: Color(0xFFC2185B),
                    content: [
                      "🍉 Rapid baby weight gain & fat accumulation",
                      "🫁 Lungs fully mature for breathing outside the womb",
                      "👶 Baby drops into the head-down birth position",
                    ],
                    dos: [
                      "Track baby's kick counts daily",
                      "Pack your hospital bag by week 36",
                      "Practice labor breathing & relaxation techniques",
                      "Install and inspect the baby car seat",
                      "Prepare postpartum recovery pads & supplies",
                      "Discuss your birth plan with your doctor"
                    ],
                    donts: [
                      "Overexert yourself or do heavy lifting",
                      "Travel far distances from your hospital",
                      "Ignore signs of labor (water breaking, regular contractions)"
                    ],
                  ),

                  const SizedBox(height: 36),

                  _sectionHeader("🥗", "Essential Nutrition & Foods"),
                  const SizedBox(height: 8),
                  Text(
                    "Swipe to see vital nutrients and where to find them naturally.",
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppTheme.textLightColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 270, // Increased height to fit rich food details
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      children: [
                        _nutritionCard(
                          emoji: "🥬",
                          title: "Folic Acid",
                          amount: "600 mcg daily",
                          desc:
                              "Crucial in early pregnancy. Prevents severe neural tube and brain defects.",
                          foods:
                              "🥑 Avocado\n🥦 Dark Leafy Greens\n🫘 Lentils & Beans\n🥣 Fortified Cereals",
                          color: const Color(0xFFE8F5E9),
                        ),
                        _nutritionCard(
                          emoji: "🍗",
                          title: "Protein",
                          amount: "75-100g daily",
                          desc:
                              "The building blocks of your baby's cells. Essential for growth of tissues and brain.",
                          foods:
                              "🥚 Eggs\n🍗 Lean Chicken\n🥛 Greek Yogurt\n🌱 Tofu & Quinoa",
                          color: const Color(0xFFFFF3E0),
                        ),
                        _nutritionCard(
                          emoji: "⚙️",
                          title: "Iron",
                          amount: "27 mg daily",
                          desc:
                              "Supports your increased blood volume. Prevents maternal anemia.",
                          foods:
                              "🥩 Lean Red Meat\n🥬 Spinach\n🎃 Pumpkin Seeds\n🥜 Lentils",
                          color: const Color(0xFFFFEBEE),
                        ),
                        _nutritionCard(
                          emoji: "🥛",
                          title: "Calcium",
                          amount: "1000 mg daily",
                          desc:
                              "Builds baby's bones, teeth, heart, nerves, and muscles.",
                          foods:
                              "🧀 Cheese & Milk\n🥦 Broccoli\n🐟 Canned Salmon\n🥛 Almonds",
                          color: const Color(0xFFE3F2FD),
                        ),
                        _nutritionCard(
                          emoji: "🐟",
                          title: "Omega-3 (DHA)",
                          amount: "200-300 mg daily",
                          desc:
                              "Incredibly vital for your baby's brain and eye development.",
                          foods:
                              "🍣 Cooked Salmon\n🌰 Walnuts\n🌱 Chia Seeds\n🥚 Fortified Eggs",
                          color: const Color(0xFFFFF8E1),
                        ),
                        _nutritionCard(
                          emoji: "🍊",
                          title: "Vitamin C",
                          amount: "85 mg daily",
                          desc:
                              "Helps your body absorb Iron and promotes a healthy immune system.",
                          foods:
                              "🍊 Oranges\n🍓 Strawberries\n🫑 Bell Peppers\n🥝 Kiwi",
                          color: const Color(0xFFF3E5F5),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  _sectionHeader("🩹", "Discomforts & Relief"),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _discomfortItem(
                          "🤢 Morning Sickness",
                          "Keep crackers by your bed and eat one before getting up. Sip on ginger or peppermint tea. Eat 5-6 small meals instead of 3 large ones.",
                        ),
                        const Divider(height: 1),
                        _discomfortItem(
                          "🔥 Heartburn",
                          "Avoid spicy, greasy, or highly acidic foods. Don't lie down immediately after eating. Elevate your head while sleeping.",
                        ),
                        const Divider(height: 1),
                        _discomfortItem(
                          "💥 Back & Pelvic Pain",
                          "Wear comfortable, supportive flat shoes. Use a pregnancy support belt. Try warm compresses and safe prenatal stretches/yoga.",
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  _sectionHeader("💪", "Staying Active Safely"),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _exerciseItem("🚶‍♀️ Walking",
                                  "30 mins daily - Best low impact cardio"),
                              const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Divider(height: 1)),
                              _exerciseItem("🏊‍♀️ Swimming",
                                  "Relieves joint pressure & swelling"),
                              const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Divider(height: 1)),
                              _exerciseItem("🧘‍♀️ Prenatal Yoga",
                                  "Improves flexibility & breathing"),
                              const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Divider(height: 1)),
                              _exerciseItem("⚡ Kegels",
                                  "Strengthens pelvic floor for birth"),
                            ],
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(20)),
                          ),
                          child: Row(
                            children: [
                              const Text("⚠️", style: TextStyle(fontSize: 22)),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "AVOID: Contact sports, heavy lifting, scuba diving, horseback riding, and hot yoga.",
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFFE65100),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  _sectionHeader("🎒", "Preparation Checklist"),
                  const SizedBox(height: 8),
                  Text(
                    "Tap to check items off your list as you complete them!",
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      color: AppTheme.textLightColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: _checklistState.keys.map((String key) {
                        return CheckboxListTile(
                          title: Text(
                            key,
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              fontWeight: _checklistState[key]!
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: _checklistState[key]!
                                  ? Colors.grey
                                  : AppTheme.textDarkColor,
                              decoration: _checklistState[key]!
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          value: _checklistState[key],
                          activeColor: AppTheme.primaryColor,
                          checkColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 2),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                          onChanged: (bool? value) {
                            setState(() {
                              _checklistState[key] = value ?? false;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 36),

                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFD32F2F), Color(0xFFE53935)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD32F2F).withOpacity(0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.warning_rounded,
                                  color: Colors.white),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              "When to call the Doctor",
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        _warningSign("Heavy vaginal bleeding or spotting"),
                        _warningSign("Severe, persistent belly or chest pain"),
                        _warningSign(
                            "Sudden swelling of face/hands (Preeclampsia)"),
                        _warningSign("Noticeably decreased baby movement"),
                        _warningSign("Fluid continuously leaking from vagina"),
                        _warningSign(
                            "Fever over 100.4°F (38°C) or severe chills"),
                        _warningSign("Severe headaches or blurry vision"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 36),

                  Center(
                    child: Text(
                      "Remember, every pregnancy is unique.\nAlways consult your doctor for personalized medical advice.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textLightColor,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String emoji, String title) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.nunito(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.textDarkColor,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _nutritionCard({
    required String emoji,
    required String title,
    required String amount,
    required String desc,
    required String foods,
    required Color color,
  }) {
    return Container(
      width: 240, // Wider to fit more details
      margin: const EdgeInsets.only(right: 16, bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.8),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  amount,
                  style: GoogleFonts.nunito(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDarkColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDarkColor.withOpacity(0.7),
              height: 1.3,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              foods,
              style: GoogleFonts.nunito(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDarkColor,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _discomfortItem(String title, String relief) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDarkColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "💡 Relief: $relief",
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.textLightColor,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseItem(String title, String subtitle) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDarkColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textLightColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _warningSign(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Icon(Icons.circle, color: Colors.white, size: 8),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.nunito(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableTrimesterCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color color;
  final Color accentColor;
  final List<String> content;
  final List<String> dos;
  final List<String> donts;

  const _ExpandableTrimesterCard({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.accentColor,
    required this.content,
    required this.dos,
    required this.donts,
  });

  @override
  State<_ExpandableTrimesterCard> createState() =>
      _ExpandableTrimesterCardState();
}

class _ExpandableTrimesterCardState extends State<_ExpandableTrimesterCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: widget.accentColor.withOpacity(0.2)),
        boxShadow: _isExpanded
            ? [
                BoxShadow(
                  color: widget.accentColor.withOpacity(0.15),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                )
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            onExpansionChanged: (expanded) {
              setState(() => _isExpanded = expanded);
            },
            tilePadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            title: Text(
              widget.title,
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: widget.accentColor,
              ),
            ),
            subtitle: Text(
              widget.subtitle,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: widget.accentColor.withOpacity(0.7),
              ),
            ),
            iconColor: widget.accentColor,
            collapsedIconColor: widget.accentColor,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    ...widget.content.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(item,
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textDarkColor,
                              )),
                        )),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildDoDontList(
                              "✅ DO", widget.dos, Colors.green.shade700),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDoDontList(
                              "❌ AVOID", widget.donts, Colors.red.shade700),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoDontList(String title, List<String> items, Color titleColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.nunito(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 8),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("• ",
                      style: TextStyle(
                          color: titleColor, fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      item,
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textDarkColor.withOpacity(0.85),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ))
      ],
    );
  }
}

// Extension utility for padding
extension WidgetPadding on Widget {
  Widget padOnly(
      {double top = 0, double bottom = 0, double left = 0, double right = 0}) {
    return Padding(
      padding:
          EdgeInsets.only(top: top, bottom: bottom, left: left, right: right),
      child: this,
    );
  }
}
