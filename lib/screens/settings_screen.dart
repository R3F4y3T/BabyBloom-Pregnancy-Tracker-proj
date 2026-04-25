import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart'; // For clipboard copying
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';
import '../utils/animation_helper.dart'; // Assuming your animations are here
import '../services/firebase_service.dart';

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

  void _showPersonalDetailsDialog() {
    final p = context.read<PregnancyProvider>();

    _nameController.text = p.userName;
    _heightController.text = p.height.toStringAsFixed(1);
    _weightController.text = p.weight.toStringAsFixed(1);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: AppTheme.surfaceColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Personal Details",
                            style: AppTheme.premiumHeadline(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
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

                      // Name Field
                      Text(
                        "Full Name",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDarkColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: "Enter your name",
                          prefixIcon: const Icon(Icons.person,
                              color: AppTheme.primaryColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryLight, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryColor, width: 2),
                          ),
                          filled: true,
                          fillColor: AppTheme.backgroundColor,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Height Field
                      Text(
                        "Height (cm)",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDarkColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _heightController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          hintText: "Your height (cm)",
                          prefixIcon: const Icon(Icons.height,
                              color: AppTheme.primaryColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryLight, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryColor, width: 2),
                          ),
                          filled: true,
                          fillColor: AppTheme.backgroundColor,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Weight Field
                      Text(
                        "Weight (kg)",
                        style: GoogleFonts.nunito(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDarkColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          hintText: "Your weight (kg)",
                          prefixIcon: const Icon(Icons.fitness_center,
                              color: AppTheme.primaryColor),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryLight, width: 1.5),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: AppTheme.primaryColor, width: 2),
                          ),
                          filled: true,
                          fillColor: AppTheme.backgroundColor,
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Action Buttons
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
                                // Validate and save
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

                                // Update provider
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

  // REUSABLE WIDGETS

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 4),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 22),
          const SizedBox(width: 8),
          Text(
            title,
            style: AppTheme.premiumHeadline(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
      String title, String description, bool value, Function(bool) onChanged,
      {bool isLast = false}) {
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
                        color: AppTheme.textDarkColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textLightColor,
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
                inactiveThumbColor: AppTheme.textMutedColor,
                inactiveTrackColor: AppTheme.surfaceColor,
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 1,
            thickness: 1,
            color: AppTheme.textMutedColor.withOpacity(0.2),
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
  ) {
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
                      color: AppTheme.textDarkColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: GoogleFonts.nunito(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textLightColor,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: AppTheme.textMutedColor, size: 16),
          ],
        ),
      ),
    );
  }

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    final p = context.watch<PregnancyProvider>();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: AppTheme.gradientText("Settings",
            style: AppTheme.premiumHeadline(fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. PROFILE & DETAILS SECTION
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: AppTheme.premiumCardDecoration(),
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
                              ]),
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
                                style: AppTheme.premiumHeadline(fontSize: 20),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Week ${p.currentWeek} • ${p.heightDisplay} • ${p.weightDisplay}",
                                style: AppTheme.premiumBody(
                                    color: AppTheme.primaryDark),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TouchableBounceCard(
                      onTap: () => _showPersonalDetailsDialog(),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryLight.withOpacity(0.15),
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

            // 2. PREFERENCES SECTION
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader("Preferences", Icons.tune_rounded),
              index: 1,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: AppTheme.premiumCardDecoration(),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      "Metric Units",
                      p.useMetricUnits ? "Using cm, kg" : "Using ft, lbs",
                      p.useMetricUnits,
                      (value) =>
                          context.read<PregnancyProvider>().toggleMetricUnits(),
                    ),
                    _buildSwitchTile(
                      "Dark Mode",
                      "Easier on the eyes at night",
                      p.isDarkMode,
                      (value) =>
                          context.read<PregnancyProvider>().toggleDarkMode(),
                      isLast: true,
                    ),
                  ],
                ),
              ),
              index: 2,
            ),

            // 3. NOTIFICATIONS SECTION
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader("Notifications", Icons.notifications_rounded),
              index: 3,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: AppTheme.premiumCardDecoration(),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _buildSwitchTile(
                      "Daily Reminder",
                      "Log symptoms & feelings at 9:00 AM",
                      true, // Replace with actual state later
                      (val) {},
                    ),
                    _buildSwitchTile(
                      "Weekly Insights",
                      "Get updates every new pregnancy week",
                      true, // Replace with actual state later
                      (val) {},
                      isLast: true,
                    ),
                  ],
                ),
              ),
              index: 4,
            ),

            // 4. HELP & SUPPORT SECTION
            AnimationHelper.staggeredListEntrance(
              _buildSectionHeader(
                  "Help & Support", Icons.support_agent_rounded),
              index: 5,
            ),
            AnimationHelper.staggeredListEntrance(
              Container(
                decoration: AppTheme.premiumCardDecoration(),
                margin: const EdgeInsets.only(bottom: 28),
                child: Column(
                  children: [
                    _buildActionTile(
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
                    ),
                  ],
                ),
              ),
              index: 6,
            ),

            // 5. ACCOUNT SECTION
            if (FirebaseService.isLoggedIn)
              AnimationHelper.staggeredListEntrance(
                _buildSectionHeader("Account", Icons.account_circle_rounded),
                index: 7,
              ),

            if (FirebaseService.isLoggedIn)
              AnimationHelper.staggeredListEntrance(
                Container(
                  decoration: AppTheme.premiumCardDecoration(),
                  margin: const EdgeInsets.only(bottom: 28),
                  child: TouchableBounceCard(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            backgroundColor: AppTheme.surfaceColor,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16)),
                            title: Text(
                              'Logout?',
                              style: AppTheme.premiumHeadline(fontSize: 18),
                            ),
                            content: Text(
                              'You will be returned to the login screen. Your data will be saved.',
                              style: GoogleFonts.nunito(
                                fontSize: 14,
                                color: AppTheme.textLightColor,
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
                                    color: AppTheme.textMutedColor,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context);
                                  await FirebaseService.signOut();
                                  // Reset provider setup state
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
                                    color: AppTheme.textLightColor,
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

            // 6. ABOUT SECTION
            AnimationHelper.staggeredListEntrance(
              Center(
                child: Column(
                  children: [
                    Text(
                      "BabyBloom",
                      style: GoogleFonts.nunito(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.textMutedColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Version 1.0.0",
                      style: GoogleFonts.nunito(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textMutedColor.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 40), // Bottom padding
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
