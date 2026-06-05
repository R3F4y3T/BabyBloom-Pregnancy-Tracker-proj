import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';
import '../utils/animation_helper.dart';
import '../services/firebase_service.dart';
import 'doctor_questions_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _heightController;
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _heightController = TextEditingController();
    _weightController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _showPersonalDetailsDialog(bool isDark) {
    final p = context.read<PregnancyProvider>();
    final cardBg = isDark ? AppTheme.darkSurfaceColor : AppTheme.surfaceColor;
    final inputFill = isDark ? AppTheme.darkBgColor : AppTheme.backgroundColor;
    final labelColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.textDarkColor;
    final hintColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.textMutedColor;

    _nameController.text = p.userName;
    _heightController.text = p.height.toStringAsFixed(1);
    _weightController.text = p.weight.toStringAsFixed(1);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Personal Details",
                            style: GoogleFonts.nunito(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: labelColor,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryLight.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  color: AppTheme.primaryColor, size: 20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _dialogLabel("Full Name", labelColor),
                      const SizedBox(height: 8),
                      _dialogField(
                        controller: _nameController,
                        hint: "Enter your name",
                        icon: Icons.person,
                        fillColor: inputFill,
                        hintColor: hintColor,
                        labelColor: labelColor,
                      ),
                      const SizedBox(height: 20),
                      _dialogLabel("Height (cm)", labelColor),
                      const SizedBox(height: 8),
                      _dialogField(
                        controller: _heightController,
                        hint: "Your height (cm)",
                        icon: Icons.height,
                        fillColor: inputFill,
                        hintColor: hintColor,
                        labelColor: labelColor,
                        isNumber: true,
                      ),
                      const SizedBox(height: 20),
                      _dialogLabel("Weight (kg)", labelColor),
                      const SizedBox(height: 8),
                      _dialogField(
                        controller: _weightController,
                        hint: "Your weight (kg)",
                        icon: Icons.fitness_center,
                        fillColor: inputFill,
                        hintColor: hintColor,
                        labelColor: labelColor,
                        isNumber: true,
                      ),
                      const SizedBox(height: 28),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                side: const BorderSide(
                                    color: AppTheme.primaryLight, width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                "Cancel",
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                final name = _nameController.text.trim();
                                final height =
                                    double.tryParse(_heightController.text);
                                final weight =
                                    double.tryParse(_weightController.text);

                                if (name.isEmpty ||
                                    height == null ||
                                    weight == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: const Text(
                                          "Please fill all fields correctly"),
                                      backgroundColor: AppTheme.dangerColor,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  );
                                  return;
                                }

                                p.updateUserProfile(name, height, weight);
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text(
                                        "Personal details updated! ✓"),
                                    backgroundColor: AppTheme.successColor,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                              ),
                              child: Text(
                                "Save Changes",
                                style: GoogleFonts.nunito(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _dialogLabel(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.nunito(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }

  Widget _dialogField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color fillColor,
    required Color hintColor,
    required Color labelColor,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      style: GoogleFonts.nunito(color: labelColor, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.nunito(color: hintColor, fontSize: 14),
        prefixIcon: Icon(icon, color: AppTheme.primaryColor),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide:
              const BorderSide(color: AppTheme.primaryLight, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
              color: AppTheme.primaryLight.withOpacity(0.4), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: GoogleFonts.nunito(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String description,
    bool value,
    Function(bool) onChanged,
    bool isDark, {
    bool isLast = false,
  }) {
    final titleColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.textDarkColor;
    final subtitleColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.textLightColor;
    final dividerColor = isDark
        ? AppTheme.darkTextSecondary.withOpacity(0.15)
        : AppTheme.textMutedColor.withOpacity(0.2);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.nunito(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: subtitleColor,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeColor: AppTheme.primaryColor,
                activeTrackColor: AppTheme.primaryLight.withOpacity(0.4),
                inactiveThumbColor: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textMutedColor,
                inactiveTrackColor:
                    isDark ? AppTheme.darkBgColor : AppTheme.surfaceColor,
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: dividerColor,
            indent: 20,
            endIndent: 20,
          ),
      ],
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
    bool isDark,
  ) {
    final titleColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.textDarkColor;
    final subtitleColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.textLightColor;

    return TouchableBounceCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppTheme.primaryDark, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color:
                  isDark ? AppTheme.darkTextSecondary : AppTheme.textMutedColor,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration(bool isDark) {
    final cardColor =
        isDark ? AppTheme.darkSurfaceColor : AppTheme.surfaceColor;
    return BoxDecoration(
      color: cardColor,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: isDark
              ? Colors.black.withOpacity(0.3)
              : AppTheme.primaryColor.withOpacity(0.06),
          blurRadius: 24,
          offset: const Offset(0, 10),
          spreadRadius: 0,
        ),
        BoxShadow(
          color: Colors.black.withOpacity(isDark ? 0.15 : 0.03),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PregnancyProvider>();
    final isDark = p.isDarkMode;
    final scaffoldBg = isDark ? AppTheme.darkBgColor : AppTheme.backgroundColor;
    final titleColor =
        isDark ? AppTheme.darkTextPrimary : AppTheme.textDarkColor;
    final subtitleColor =
        isDark ? AppTheme.darkTextSecondary : AppTheme.textLightColor;
    final profileHighlight =
        isDark ? AppTheme.darkBgColor : AppTheme.primaryLight.withOpacity(0.15);

    return Scaffold(
      backgroundColor: scaffoldBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: AppTheme.gradientText(
          "Settings",
          style: AppTheme.premiumHeadline(fontSize: 24),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: _cardDecoration(isDark),
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                            gradient: AppTheme.radiantGradient,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: const Center(
                            child: Icon(Icons.person_rounded,
                                color: Colors.white, size: 30),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.userName.isNotEmpty
                                    ? p.userName
                                    : "Expecting Mom",
                                style: GoogleFonts.nunito(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: titleColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Week ${p.currentWeek} • ${p.heightDisplay} • ${p.weightDisplay}",
                                style: GoogleFonts.nunito(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TouchableBounceCard(
                      onTap: () => _showPersonalDetailsDialog(isDark),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: profileHighlight,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text(
                            "Change Personal Details",
                            style: GoogleFonts.nunito(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              index: 0,
            ),
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader(
                  "Preferences", Icons.tune_rounded, titleColor),
              index: 1,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: _cardDecoration(isDark),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      "Metric Units",
                      p.useMetricUnits ? "Using cm, kg" : "Using ft, lbs",
                      p.useMetricUnits,
                      (value) =>
                          context.read<PregnancyProvider>().toggleMetricUnits(),
                      isDark,
                    ),
                    _buildSwitchTile(
                      "Dark Mode",
                      "Easier on the eyes at night",
                      p.isDarkMode,
                      (value) =>
                          context.read<PregnancyProvider>().toggleDarkMode(),
                      isDark,
                      isLast: true,
                    ),
                  ],
                ),
              ),
              index: 2,
            ),
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader(
                  "Notifications", Icons.notifications_rounded, titleColor),
              index: 3,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: _cardDecoration(isDark),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      "Daily Reminder",
                      "Log symptoms & feelings at 9:00 AM",
                      true,
                      (val) {},
                      isDark,
                    ),
                    _buildSwitchTile(
                      "Weekly Insights",
                      "Get updates every new pregnancy week",
                      true,
                      (val) {},
                      isDark,
                      isLast: true,
                    ),
                  ],
                ),
              ),
              index: 4,
            ),
            // --- ADD THIS NEW SECTION HERE ---
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader(
                  "Medical", Icons.medical_information_rounded, titleColor),
              index: 5,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: _cardDecoration(isDark),
                margin: const EdgeInsets.only(bottom: 28),
                child: _buildActionTile(
                  "Questions for Doctor",
                  "Prepare for your next appointment",
                  Icons.question_answer_rounded,
                  () {
                    // Navigate to our new screen!
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DoctorQuestionsScreen(),
                      ),
                    );
                  },
                  isDark,
                ),
              ),
              index: 6,
            ),
            // --- END OF NEW SECTION --- (Note: Don't worry too much about the index numbers for the animation, just pasting it in will work perfectly and animate beautifully!)
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader(
                  "Help & Support", Icons.support_agent_rounded, titleColor),
              index: 7,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: _cardDecoration(isDark),
                margin: const EdgeInsets.only(bottom: 28),
                child: _buildActionTile(
                  "Contact Developer",
                  "refayethossain908@gmail.com",
                  Icons.mail_rounded,
                  () {
                    Clipboard.setData(const ClipboardData(
                        text: "refayethossain908@gmail.com"));
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: const Text("Email copied to clipboard! 📋"),
                      backgroundColor: AppTheme.successColor,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ));
                  },
                  isDark,
                ),
              ),
              index: 6,
            ),
            if (FirebaseService.isLoggedIn)
              AnimationHelper.staggeredListEntrance(
                _buildSectionHeader(
                    "Account", Icons.account_circle_rounded, titleColor),
                index: 7,
              ),
            if (FirebaseService.isLoggedIn)
              AnimationHelper.staggeredListEntrance(
                Container(
                  decoration: _cardDecoration(isDark),
                  margin: const EdgeInsets.only(bottom: 28),
                  child: TouchableBounceCard(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            backgroundColor: isDark
                                ? AppTheme.darkSurfaceColor
                                : AppTheme.surfaceColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            title: Text(
                              'Logout?',
                              style: GoogleFonts.nunito(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            content: Text(
                              'You will be returned to the login screen. Your data will be saved.',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: subtitleColor,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Cancel',
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppTheme.darkTextSecondary
                                        : AppTheme.textMutedColor,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await FirebaseService.signOut();
                                  if (mounted) {
                                    context
                                        .read<PregnancyProvider>()
                                        .resetSetupState();
                                    Navigator.pushNamedAndRemoveUntil(
                                        context, '/', (route) => false);
                                  }
                                },
                                child: Text(
                                  'Logout',
                                  style: GoogleFonts.nunito(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.dangerColor,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.dangerColor.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.logout_rounded,
                                color: AppTheme.dangerColor, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Logout',
                                  style: GoogleFonts.nunito(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.dangerColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Sign out from your account',
                                  style: GoogleFonts.nunito(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: subtitleColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                index: 8,
              ),
            AnimationHelper.staggeredListEntrance(
              Center(
                child: Column(
                  children: [
                    Text(
                      "BabyBloom",
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: isDark
                            ? AppTheme.darkTextSecondary
                            : AppTheme.textMutedColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Version 1.0.0",
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppTheme.darkTextSecondary.withOpacity(0.6)
                            : AppTheme.textMutedColor.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
              index: FirebaseService.isLoggedIn ? 9 : 7,
            ),
          ],
        ),
      ),
    );
  }
}
