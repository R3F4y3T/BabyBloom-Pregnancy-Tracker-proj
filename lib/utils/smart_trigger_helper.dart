import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../models/pregnancy_data.dart';
import '../theme/app_theme.dart';

class SmartTriggerHelper {
  static void checkAndPrompt(BuildContext context, {required String dischargeType}) {
    // SMART LOGIC: If discharge is 'Spotting' or 'Other', trigger the popup!
    if (dischargeType == "Spotting" || dischargeType == "Other") {
      Future.delayed(const Duration(milliseconds: 500), () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            title: Row(
              children: [
                const Text("💡 ", style: TextStyle(fontSize: 24)),
                Expanded(
                  child: Text(
                    "Smart Suggestion",
                    style: GoogleFonts.nunito(fontWeight: FontWeight.w800, color: AppTheme.primaryColor),
                  ),
                ),
              ],
            ),
            content: Text(
              "We noticed you logged '$dischargeType' discharge. While often normal, it's a good idea to mention this to your doctor.\n\nWould you like to add this to your 'Questions for Doctor' list?",
              style: GoogleFonts.nunito(fontSize: 16, height: 1.4),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("No thanks", style: GoogleFonts.nunito(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () {
                  // Automatically add it to their list!
                  context.read<PregnancyProvider>().addDoctorQuestion(
                    "I experienced $dischargeType discharge recently. Is this normal for week ${context.read<PregnancyProvider>().currentWeek}?"
                  );
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Added to your Doctor Questions list! ✅"), backgroundColor: AppTheme.successColor),
                  );
                },
                child: Text("Add to List", style: GoogleFonts.nunito(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        );
      });
    }
  }
}
