import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late AnimationController _babyAnimController;
  late AnimationController _pageAnimController;
  late Animation<double> _scaleAnimation;

  String _selectedDischargeType = "";
  int _selectedDischargeAmount = 2; // 1: Light, 2: Normal, 3: Heavy

  @override
  void initState() {
    super.initState();
    _babyAnimController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _pageAnimController = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pageAnimController, curve: Curves.easeOutBack),
    );

    _pageAnimController.forward();
  }

  @override
  void dispose() {
    _babyAnimController.dispose();
    _pageAnimController.dispose();
    super.dispose();
  }

  final Map<String, Map<String, dynamic>> _moodTipsData = {
    "Calm": {
      "icon": "😌",
      "color": const Color(0xFFE8F5E9),
      "accent": const Color(0xFF388E3C),
      "title": "Embrace the Peace",
      "tip":
          "It's wonderful that you're feeling calm. A relaxed mind is great for you and baby. Keep this energy going with some gentle deep breathing.",
    },
    "Happy": {
      "icon": "😊",
      "color": const Color(0xFFFFF3E0),
      "accent": const Color(0xFFE65100),
      "title": "Ride the Positive Wave",
      "tip":
          "Enjoy this joy! Your baby can actually sense your happy hormones. Treat yourself to something you love doing today.",
    },
    "Mood Swings": {
      "icon": "🎭",
      "color": const Color(0xFFF3E5F5),
      "accent": const Color(0xFF8E24AA),
      "title": "Give Yourself Grace",
      "tip":
          "Hormones can make emotions feel like a rollercoaster. Be gentle with yourself—this is completely normal. Take things one hour at a time.",
    },
    "Energetic": {
      "icon": "⚡",
      "color": const Color(0xFFE3F2FD),
      "accent": const Color(0xFF1565C0),
      "title": "Channel that Energy",
      "tip":
          "Great time for some light prenatal yoga, a refreshing walk, or preparing the nursery! Just remember to take breaks and not overdo it.",
    },
    "Tired": {
      "icon": "😴",
      "color": const Color(0xFFEFEBE9),
      "accent": const Color(0xFF5D4037),
      "title": "Rest is Crucial",
      "tip":
          "Your body is working incredibly hard growing a tiny human. Listen to it. Take a nap or aim for an early bedtime tonight.",
    },
    "Overwhelmed": {
      "icon": "😵",
      "color": const Color(0xFFFFEBEE),
      "accent": const Color(0xFFC62828),
      "title": "Take a Deep Breath",
      "tip":
          "Pregnancy can be a lot. Break tasks down into tiny steps, and don't hesitate to ask for help from your partner, family, or friends.",
    },
  };

  Map<String, dynamic> _getDynamicDischargeTip(String type, int amount) {
    if (type.isEmpty) return {};

    final Map<String, Map<String, dynamic>> baseTips = {
      "Egg White": {
        "icon": "🥚",
        "color": const Color(0xFFFFF8E1),
        "accent": const Color(0xFFF9A825),
        "title": "Healthy Discharge",
        "tip":
            "Clear, stretchy egg-white discharge is perfectly normal and indicates good cervical health. Wear breathable cotton underwear.",
      },
      "Creamy": {
        "icon": "🥛",
        "color": const Color(0xFFF3E5F5),
        "accent": const Color(0xFF8E24AA),
        "title": "Creamy Discharge",
        "tip":
            "Creamy white discharge is common during pregnancy due to hormonal changes. Keep the area clean and avoid scented products.",
      },
      "Watery": {
        "icon": "💧",
        "color": const Color(0xFFE3F2FD),
        "accent": const Color(0xFF1976D2),
        "title": "Watery Discharge",
        "tip":
            "Watery discharge is generally normal during pregnancy, mostly due to an increase in estrogen.",
      },
      "Spotting": {
        "icon": "🩸",
        "color": const Color(0xFFFFEBEE),
        "accent": const Color(0xFFD32F2F),
        "title": "Spotting",
        "tip":
            "Light spotting can occur in early pregnancy after intercourse or an exam. Monitor it closely.",
      },
      "Other": {
        "icon": "📝",
        "color": const Color(0xFFE8F5E9),
        "accent": const Color(0xFF388E3C),
        "title": "Unusual Discharge",
        "tip":
            "Discharge that is yellow, green, lumpy, or foul-smelling may indicate an infection. Contact your doctor.",
      },
    };

    final base = baseTips[type]!;
    String amountLabel = amount == 1
        ? "Light"
        : amount == 2
            ? "Normal"
            : "Heavy";
    String extraTip = "";

    if (amount == 3) {
      // 🚨 HEAVY ALERTS
      if (type == "Watery") {
        extraTip =
            "\n\n🚨 ALERT: Heavy watery discharge could be amniotic fluid. Please contact your healthcare provider immediately to rule out your water breaking early.";
        return {
          "icon": "🚨",
          "color": const Color(0xFFFFEBEE),
          "accent": const Color(0xFFD32F2F),
          "title": "Heavy Watery Leakage",
          "tip": "${base["tip"]}$extraTip",
        };
      } else if (type == "Spotting" || type == "Other") {
        extraTip =
            "\n\n🚨 ALERT: Heavy spotting, bleeding, or thick unusual discharge requires immediate medical attention. Please call your doctor now.";
        return {
          "icon": "🚨",
          "color": const Color(0xFFFFEBEE),
          "accent": const Color(0xFFD32F2F),
          "title": "Heavy $type — Seek Help",
          "tip": "${base["tip"]}$extraTip",
        };
      } else {
        extraTip =
            "\n\n💡 While heavy amounts can be normal due to peak hormones, wearing a breathable panty liner helps. If it causes any itching or burning, consult your doctor.";
      }
    } else if (amount == 1) {
      // LIGHT ALERTS
      extraTip =
          "\n\n💡 Light amounts are very common and generally nothing to worry about. Just keep the area clean and dry.";
    } else {
      // NORMAL ALERTS
      extraTip =
          "\n\n💡 This is a typical amount. It's your body's natural way of keeping the birth canal clean and preventing infection.";
    }

    return {
      "icon": base["icon"],
      "color": base["color"],
      "accent": base["accent"],
      "title": "$amountLabel ${base["title"]}",
      "tip": "${base["tip"]}$extraTip",
    };
  }

  List<Map<String, String>> _getTipsForWeek(int week) {
    if (week <= 4) {
      return [
        {
          "emoji": "🌱",
          "title": "Early Implantation",
          "desc":
              "Your embryo is just implanting into the uterine lining. This is when the crucial neural tube forms, which will become your baby's brain and spinal cord. Start taking a prenatal vitamin with 400–800 mcg of folic acid daily to prevent defects."
        },
        {
          "emoji": "🚫",
          "title": "Avoid Alcohol & Smoking",
          "desc":
              "These early weeks are the most critical for organ formation. Every major organ system begins to develop now. Eliminate alcohol, cigarettes, and recreational drugs immediately to ensure a safe environment for your baby."
        },
        {
          "emoji": "💊",
          "title": "Begin Prenatal Vitamins",
          "desc":
              "Diet alone isn't always enough right now. Start a high-quality prenatal supplement containing folic acid, iron, iodine, and DHA. This provides the fundamental building blocks your baby needs right from the start."
        },
      ];
    } else if (week <= 8) {
      return [
        {
          "emoji": "🤢",
          "title": "Morning Sickness Relief",
          "desc":
              "Nausea usually peaks around this time. Eat small, frequent meals rather than three large ones. Keep plain crackers by your bed and eat one before standing up in the morning. Sip on ginger tea throughout the day."
        },
        {
          "emoji": "😴",
          "title": "Rest is Essential",
          "desc":
              "Your body is working overtime to build the placenta, which drains your energy completely. It is absolutely normal to feel exhausted. Aim for 8–9 hours of sleep at night and don't feel guilty about taking daily naps."
        },
        {
          "emoji": "🩺",
          "title": "Book First Prenatal Visit",
          "desc":
              "If you haven't already, call your OB/GYN to schedule your first prenatal appointment. Most doctors want to see you around week 8. An early ultrasound will confirm the baby's heartbeat and give you an official due date."
        },
      ];
    } else if (week <= 12) {
      return [
        {
          "emoji": "🧬",
          "title": "Genetic Screening Window",
          "desc":
              "Weeks 10 through 13 are the ideal time for the Nuchal Translucency (NT) scan and first-trimester blood work. This screens for chromosomal abnormalities. Discuss your screening options with your doctor."
        },
        {
          "emoji": "💧",
          "title": "Hydration is Crucial",
          "desc":
              "Your blood volume is expanding rapidly, and amniotic fluid is being created. Drink at least 8–10 glasses of water daily. Proper hydration also helps reduce pregnancy headaches, swelling, and constipation."
        },
        {
          "emoji": "🥦",
          "title": "Iron-Rich Foods",
          "desc":
              "Because your blood volume is increasing, you are at a higher risk for anemia. Incorporate iron-rich foods into your diet, such as spinach, lentils, lean beef, and fortified cereals. Pair them with Vitamin C (like oranges) for better absorption."
        },
      ];
    } else if (week <= 16) {
      return [
        {
          "emoji": "🎉",
          "title": "Second Trimester Energy",
          "desc":
              "Welcome to the 'honeymoon phase' of pregnancy! Your placenta takes over hormone production, meaning morning sickness usually fades and your energy returns. Take advantage of this time to prep the nursery and enjoy yourself."
        },
        {
          "emoji": "🚶‍♀️",
          "title": "Prenatal Exercise",
          "desc":
              "With your energy back, establish a safe workout routine. 30 minutes of low-impact activity (like brisk walking, swimming, or prenatal yoga) most days of the week reduces back pain, improves sleep, and boosts your mood."
        },
        {
          "emoji": "🥗",
          "title": "Nutritious Calorie Intake",
          "desc":
              "You now need about 300 to 350 extra calories per day to support your growing baby. Don't waste these on empty sugars; focus on nutrient-dense foods like avocados, nuts, Greek yogurt, and lean proteins."
        },
      ];
    } else if (week <= 20) {
      return [
        {
          "emoji": "👶",
          "title": "The Anatomy Scan",
          "desc":
              "Between weeks 18 and 20, you'll have the mid-pregnancy anatomy scan. The technician will measure your baby's organs, check the heart chambers, and examine the spine. If you wish, this is usually when you can find out the sex!"
        },
        {
          "emoji": "🤸",
          "title": "First Flutters (Quickening)",
          "desc":
              "You may start feeling your baby move! Early movements, known as 'quickening', feel like butterflies, gas bubbles, or light tapping. Don't panic if you don't feel it every day yet; baby is still small."
        },
        {
          "emoji": "🛌",
          "title": "Side Sleeping Posture",
          "desc":
              "As your uterus grows, it can compress a major blood vessel (the vena cava) if you lay flat on your back. Try to sleep on your side—preferably the left side—to maximize blood flow and nutrients to the placenta."
        },
      ];
    } else if (week <= 24) {
      return [
        {
          "emoji": "🦷",
          "title": "Dental Care Matters",
          "desc":
              "Pregnancy hormones make your gums more susceptible to plaque, leading to 'pregnancy gingivitis' which can cause bleeding and swelling. Brush twice daily, floss, and don't skip your routine dental checkup."
        },
        {
          "emoji": "🩸",
          "title": "Glucose Screening test",
          "desc":
              "Between weeks 24 and 28, your doctor will test you for Gestational Diabetes. You'll drink a sugary liquid and have your blood drawn an hour later. Reduce your refined sugar intake leading up to the test."
        },
        {
          "emoji": "💪",
          "title": "Start Kegel Exercises",
          "desc":
              "Your pelvic floor is under a lot of pressure from the weight of the baby. Doing Kegel exercises daily will strengthen these muscles, help prevent urine leaks, and prepare your body for labor and postpartum recovery."
        },
      ];
    } else if (week <= 28) {
      return [
        {
          "emoji": "📋",
          "title": "Plan Your Birth",
          "desc":
              "The third trimester is approaching! Start thinking about your birth preferences. Do you want an epidural? Who do you want in the delivery room? Write down your birth plan and discuss it with your OB/GYN."
        },
        {
          "emoji": "🩺",
          "title": "Rhesus (Rh) Factor",
          "desc":
              "If your blood type is Rh-negative, you will likely receive an anti-D (RhoGAM) injection around week 28. This prevents your body from developing antibodies that could attack your baby's red blood cells."
        },
        {
          "emoji": "🧘",
          "title": "Managing Swelling",
          "desc":
              "Mild swelling in your feet and ankles (edema) is completely normal now. Elevate your feet whenever you sit, avoid standing for long periods, wear comfortable shoes, and keep drinking water to flush out excess sodium."
        },
      ];
    } else if (week <= 32) {
      return [
        {
          "emoji": "🏥",
          "title": "Hospital Bag Checklist",
          "desc":
              "Don't wait until the last minute! Pack your hospital bag now. Include loose clothing, comfortable underwear, toiletries, an extra long phone charger, and your baby's going-home outfit and installed car seat."
        },
        {
          "emoji": "🤱",
          "title": "Breastfeeding Prep",
          "desc":
              "If you plan to breastfeed, take a lactation class or watch detailed tutorials now. Learn about proper latching techniques, different nursing positions, and how to tell if your baby is getting enough milk."
        },
        {
          "emoji": "🛏️",
          "title": "Rest & Delegation",
          "desc":
              "Your body is carrying a significant amount of extra weight and your lung capacity is restricted. Rest frequently. Delegate heavy household chores to your partner or family. Avoid heavy lifting entirely."
        },
      ];
    } else if (week <= 36) {
      return [
        {
          "emoji": "🔄",
          "title": "Baby's Final Position",
          "desc":
              "Your baby should be moving into a head-down (vertex) position to prepare for birth. Your doctor will feel your belly at your next appointment to confirm. If baby is breech, they may discuss turning options."
        },
        {
          "emoji": "⚡",
          "title": "Braxton Hicks",
          "desc":
              "You will likely feel practice contractions. Your belly will get very tight for a few seconds and then relax. If they become painful, regular, or occur more than 4 times in an hour, call your doctor immediately."
        },
        {
          "emoji": "🍽️",
          "title": "Heartburn & Meals",
          "desc":
              "Your growing baby is pushing your stomach upwards, making heartburn very common. Eat 5 to 6 small meals instead of large ones. Avoid spicy and greasy foods, and don't lie down for at least an hour after eating."
        },
      ];
    } else {
      return [
        {
          "emoji": "🎀",
          "title": "The Final Countdown",
          "desc":
              "You made it to the final weeks! Your baby is fully developed and just putting on weight. Rest as much as physically possible. Stay close to home and ensure your phone is always charged and your car is ready."
        },
        {
          "emoji": "👁️",
          "title": "Signs of True Labor",
          "desc":
              "Watch for the real signs: your water breaking (a gush or continuous trickle of fluid), losing your mucus plug, or contractions that grow consistently stronger, last longer, and get closer together (the 5-1-1 rule)."
        },
        {
          "emoji": "🧘‍♀️",
          "title": "Mental Preparedness",
          "desc":
              "Anxiety is normal right now. Practice your deep breathing techniques. Trust that your body knows exactly what to do. Surround yourself with positivity and get ready to meet your beautiful baby!"
        },
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PregnancyProvider>();
    final currentMood = p.getTodayMood()?.label;

    return Scaffold(
      backgroundColor: const Color(0xFFFDF6F0),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.primaryColor,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 24, bottom: 16),
              title: Text(
                p.greetingText,
                style: GoogleFonts.nunito(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.primaryColor.withOpacity(0.6),
                      AppTheme.primaryColor,
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -10,
                      child: Text(
                        "✨",
                        style: TextStyle(
                          fontSize: 100,
                          color: Colors.white.withOpacity(0.15),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 24,
                      top: 50,
                      child: Text(
                        "Here is your daily update",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.85),
                        ),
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
                  _slideInWrapper(
                    delay: 0.1,
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 28),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFF6B58C), Color(0xFFE89A6A)],
                          ),
                          borderRadius: BorderRadius.circular(36),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE89A6A).withOpacity(0.4),
                              blurRadius: 25,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Text(
                              "Week ${p.currentWeek}",
                              style: GoogleFonts.nunito(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.pregnancyStatusText,
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Explicit Baby Size Text
                            Text(
                              "Your baby is the size of a",
                              style: GoogleFonts.nunito(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              p.currentBabySize, // E.g., "Apple", "Lemon"
                              style: GoogleFonts.nunito(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Circular Progress Ring & Emoji
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 140,
                                  height: 140,
                                  child: CircularProgressIndicator(
                                    value:
                                        (p.currentWeek / 40.0).clamp(0.0, 1.0),
                                    backgroundColor:
                                        Colors.white.withOpacity(0.2),
                                    color: Colors.white,
                                    strokeWidth: 8,
                                    strokeCap: StrokeCap.round,
                                  ),
                                ),
                                ScaleTransition(
                                  scale: Tween<double>(begin: 0.92, end: 1.05)
                                      .animate(_babyAnimController),
                                  child: Container(
                                    width: 100,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.2),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.1),
                                          blurRadius: 20,
                                          spreadRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Center(
                                      child: Text(
                                        p.currentBabyEmoji,
                                        style: const TextStyle(fontSize: 54),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),

                            // Info Pills for Weight and Length
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                _glassPill("⚖️ Weight: ${p.currentBabyWeight}"),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 36),
                  _slideInWrapper(
                    delay: 0.2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "My Daily Insights",
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDataInsightCard(
                                "🧠 Trimester",
                                p
                                    .getPregnancyStage()
                                    .replaceAll(" Trimester", ""),
                                const Color(0xFFC8E6E5),
                                AppTheme.primaryColor,
                                "🌿",
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Builder(builder: (context) {
                                final bmi = p.bmi;
                                final bmiColor = bmi == 0
                                    ? Colors.grey
                                    : bmi < 18.5
                                        ? Colors.blue
                                        : bmi < 25
                                            ? Colors.green
                                            : bmi < 30
                                                ? Colors.orange
                                                : Colors.red;
                                return _buildDataInsightCard(
                                  "💪 BMI",
                                  bmi > 0 ? bmi.toStringAsFixed(1) : "N/A",
                                  const Color(0xFFFFD4D4),
                                  bmiColor,
                                  bmi > 0 ? p.bmiCategory : "Setup",
                                );
                              }),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Builder(builder: (context) {
                                final d = p.getTodayDischarge();
                                return _buildDataInsightCard(
                                  "🩺 Discharge",
                                  d != null ? d.type : "Log it",
                                  const Color(0xFFFFC8E5),
                                  d != null
                                      ? AppTheme.primaryColor
                                      : Colors.grey,
                                  d != null
                                      ? [
                                          "Light",
                                          "Normal",
                                          "Heavy"
                                        ][d.amount - 1]
                                      : "Today",
                                );
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  _slideInWrapper(
                    delay: 0.3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "😊 How are you feeling?",
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          height: 110,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            clipBehavior: Clip.none,
                            children: [
                              {"label": "Calm", "emoji": "😌"},
                              {"label": "Happy", "emoji": "😊"},
                              {"label": "Mood Swings", "emoji": "🎭"},
                              {"label": "Energetic", "emoji": "⚡"},
                              {"label": "Tired", "emoji": "😴"},
                              {"label": "Overwhelmed", "emoji": "😵"},
                            ].map((mood) {
                              final isLogged = currentMood == mood["label"];
                              return GestureDetector(
                                onTap: () => p.logMood(
                                    1, mood["label"]!, mood["emoji"]!),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeOutBack,
                                  width: 85,
                                  margin: const EdgeInsets.only(right: 12),
                                  decoration: BoxDecoration(
                                    gradient: isLogged
                                        ? AppTheme.radiantGradient
                                        : const LinearGradient(colors: [
                                            Colors.white,
                                            Colors.white
                                          ]),
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: isLogged
                                          ? Colors.transparent
                                          : Colors.grey.shade200,
                                      width: 1.5,
                                    ),
                                    boxShadow: isLogged
                                        ? [
                                            BoxShadow(
                                                color: AppTheme.primaryColor
                                                    .withOpacity(0.3),
                                                blurRadius: 12,
                                                offset: const Offset(0, 6))
                                          ]
                                        : [
                                            BoxShadow(
                                                color: Colors.black
                                                    .withOpacity(0.02),
                                                blurRadius: 8,
                                                offset: const Offset(0, 4))
                                          ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedScale(
                                        scale: isLogged ? 1.2 : 1.0,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        child: Text(mood["emoji"]!,
                                            style:
                                                const TextStyle(fontSize: 32)),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        mood["label"]!,
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.nunito(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: isLogged
                                              ? Colors.white
                                              : AppTheme.textDarkColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        // Mood Tip Expansion
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: currentMood != null &&
                                  _moodTipsData.containsKey(currentMood)
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 16),
                                  child: _infoTipCard(
                                    color: _moodTipsData[currentMood]!["color"],
                                    accent:
                                        _moodTipsData[currentMood]!["accent"],
                                    icon: _moodTipsData[currentMood]!["icon"],
                                    title: _moodTipsData[currentMood]!["title"],
                                    tip: _moodTipsData[currentMood]!["tip"],
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  _slideInWrapper(
                    delay: 0.4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "🩺 Vaginal Discharge",
                          style: GoogleFonts.nunito(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textDarkColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Type",
                                  style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textLightColor)),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  {"label": "Egg White"},
                                  {"label": "Creamy"},
                                  {"label": "Watery"},
                                  {"label": "Spotting"},
                                  {"label": "Other"},
                                ].map((type) {
                                  final isSelected =
                                      _selectedDischargeType == type["label"];
                                  return GestureDetector(
                                    onTap: () => setState(() =>
                                        _selectedDischargeType =
                                            type["label"]!),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppTheme.primaryColor
                                            : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        type["label"]!,
                                        style: GoogleFonts.nunito(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textDarkColor,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 20),
                              Text("Amount",
                                  style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textLightColor)),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  {"label": "Light", "value": 1},
                                  {"label": "Normal", "value": 2},
                                  {"label": "Heavy", "value": 3},
                                ].expand((amount) {
                                  final isSelected = _selectedDischargeAmount ==
                                      amount["value"];
                                  return [
                                    Expanded(
                                      child: GestureDetector(
                                        onTap: () => setState(() =>
                                            _selectedDischargeAmount =
                                                amount["value"]! as int),
                                        child: AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 200),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 12),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppTheme.primaryColor
                                                : Colors.grey.shade100,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: Text(
                                              amount["label"]! as String,
                                              style: GoogleFonts.nunito(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: isSelected
                                                    ? Colors.white
                                                    : AppTheme.textDarkColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (amount["value"] != 3)
                                      const SizedBox(width: 8),
                                  ];
                                }).toList(),
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    if (_selectedDischargeType.isNotEmpty) {
                                      p.logDischarge(_selectedDischargeType,
                                          _selectedDischargeAmount);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: const Text(
                                              "✅ Discharge logged securely"),
                                          backgroundColor:
                                              AppTheme.successColor,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                        ),
                                      );
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                    elevation: 2,
                                  ),
                                  child: Text("Log Discharge",
                                      style: GoogleFonts.nunito(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white)),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Dynamic Discharge Tip Expansion
                        AnimatedSize(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          child: _selectedDischargeType.isNotEmpty
                              ? Builder(
                                  builder: (context) {
                                    final tipData = _getDynamicDischargeTip(
                                        _selectedDischargeType,
                                        _selectedDischargeAmount);
                                    if (tipData.isEmpty)
                                      return const SizedBox.shrink();
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 16),
                                      child: _infoTipCard(
                                        color: tipData["color"],
                                        accent: tipData["accent"],
                                        icon: tipData["icon"],
                                        title: tipData["title"],
                                        tip: tipData["tip"],
                                      ),
                                    );
                                  },
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),
                  if (p.getHealthSolutionsForSymptoms().isNotEmpty) ...[
                    _slideInWrapper(
                      delay: 0.5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "🏥 Action Plan",
                            style: GoogleFonts.nunito(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            p.getHealthTipsForSymptoms(),
                            style: GoogleFonts.nunito(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textLightColor,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListView.builder(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: p.getHealthSolutionsForSymptoms().length,
                            itemBuilder: (context, index) {
                              return _healthSolutionCard(
                                  p.getHealthSolutionsForSymptoms()[index]);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),
                  ],
                  _slideInWrapper(
                    delay: 0.6,
                    child: Consumer<PregnancyProvider>(
                      builder: (context, provider, _) {
                        final tips = _getTipsForWeek(provider.currentWeek);
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "✨ Tips for Week ${provider.currentWeek}",
                              style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDarkColor,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ...tips.asMap().entries.map((e) => Padding(
                                  padding: EdgeInsets.only(
                                      bottom: e.key < tips.length - 1 ? 14 : 0),
                                  child: _fancyTipCard(
                                    e.value["emoji"]!,
                                    e.value["title"]!,
                                    e.value["desc"]!,
                                  ),
                                )),
                          ],
                        );
                      },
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

  Widget _glassPill(String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border:
                Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
          ),
          child: Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _slideInWrapper({required double delay, required Widget child}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
      builder: (context, value, childWidget) {
        final actualProgress =
            ((value - delay) / (1.0 - delay)).clamp(0.0, 1.0);
        return Opacity(
          opacity: actualProgress,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - actualProgress)),
            child: childWidget,
          ),
        );
      },
      child: child,
    );
  }

  Widget _infoTipCard({
    required Color color,
    required Color accent,
    required String icon,
    required String title,
    required String tip,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.12),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 26)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.nunito(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tip,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textDarkColor.withOpacity(0.85),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _healthSolutionCard(HealthSolution solution) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: AppTheme.primaryColor.withOpacity(0.15),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => _solutionDetailSheet(solution),
          ),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: solution.category == 'nutrition'
                        ? const Color(0xFFFFEECC)
                        : solution.category == 'exercise'
                            ? const Color(0xFFFFD6D6)
                            : const Color(0xFFD0EFEE),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Text(solution.icon,
                        style: const TextStyle(fontSize: 28)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        solution.title,
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDarkColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        solution.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.nunito(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textLightColor,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 15, color: AppTheme.primaryColor.withOpacity(0.6)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _solutionDetailSheet(HealthSolution solution) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 22),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Center(
                          child: Text(solution.icon,
                              style: const TextStyle(fontSize: 40)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              solution.title,
                              style: GoogleFonts.nunito(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textDarkColor,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                solution.category.toUpperCase(),
                                style: GoogleFonts.nunito(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    solution.description,
                    style: GoogleFonts.nunito(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDarkColor.withOpacity(0.85),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    "Steps to Follow",
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...List.generate(
                      solution.steps.length,
                      (index) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppTheme.primaryColor,
                                        Color(0xFFD65082)
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      "${index + 1}",
                                      style: GoogleFonts.nunito(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      solution.steps[index],
                                      style: GoogleFonts.nunito(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textDarkColor,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppTheme.primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                      ),
                      child: Text(
                        "Got it!",
                        style: GoogleFonts.nunito(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPregnancyTipDetails(
      String emoji, String title, String description) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.2),
                        width: 1.5),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 36)),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200, width: 1.5),
              ),
              child: Text(
                description,
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDarkColor.withOpacity(0.85),
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                child: Text(
                  "Understood!",
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _fancyTipCard(String emoji, String title, String description) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () => _showPregnancyTipDetails(emoji, title, description),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.09),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.15),
                        width: 1.5),
                  ),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 26)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded,
                    size: 16, color: AppTheme.primaryColor.withOpacity(0.7)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDataInsightCard(String title, String data, Color bgColor,
      Color accentColor, String emoji) {
    return Container(
      height: 155,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade200, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(emoji, style: const TextStyle(fontSize: 16)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title.replaceAll(RegExp(r'[^\w\s]+'), '').trim(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textLightColor,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data,
              style: GoogleFonts.nunito(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppTheme.textDarkColor,
              ),
            ),
          ),
          Text(
            "Current",
            style: GoogleFonts.nunito(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}
