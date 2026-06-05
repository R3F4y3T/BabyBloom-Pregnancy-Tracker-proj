import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pregnancy_data.dart'; // Adjust path if needed
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';

class DoctorQuestionsScreen extends StatelessWidget {
  const DoctorQuestionsScreen({super.key});

  void _showAddQuestionDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Ask Doctor",
          style: GoogleFonts.nunito(fontWeight: FontWeight.w800),
        ),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: InputDecoration(
            hintText:
                "E.g., Is it normal to have lower back pain in the morning?",
            hintStyle: GoogleFonts.nunito(color: Colors.grey),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.primaryColor, width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                Text("Cancel", style: GoogleFonts.nunito(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                context
                    .read<PregnancyProvider>()
                    .addDoctorQuestion(controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: Text("Save",
                style: GoogleFonts.nunito(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "My Doctor Questions",
          style: GoogleFonts.nunito(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppTheme.textDarkColor),
        ),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddQuestionDialog(context),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text("Add Question",
            style: GoogleFonts.nunito(
                fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseService.streamDoctorQuestions(),
        builder: (context, snapshot) {
          // 1. THIS IS NEW: Catch any Firebase errors and show them!
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  "Firebase Error:\n${snapshot.error}",
                  style: GoogleFonts.nunito(
                      color: AppTheme.dangerColor, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          // 2. Loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryColor));
          }

          // 3. Empty state (No questions yet)
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("📝", style: TextStyle(fontSize: 80)),
                  const SizedBox(height: 16),
                  Text(
                    "No questions yet!",
                    style: GoogleFonts.nunito(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDarkColor),
                  ),
                  Text(
                    "Write down things to ask at your next appointment.",
                    style: GoogleFonts.nunito(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // 4. Show the list of questions
          final questions = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final doc = questions[index].data() as Map<String, dynamic>;
              final isAsked = doc['isAsked'] ?? false;
              final id = doc['id'];

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isAsked ? Colors.grey.shade100 : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: GestureDetector(
                    onTap: () => context
                        .read<PregnancyProvider>()
                        .toggleQuestionAsked(id),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: isAsked
                            ? AppTheme.successColor
                            : Colors.transparent,
                        border: Border.all(
                            color:
                                isAsked ? AppTheme.successColor : Colors.grey,
                            width: 2),
                        shape: BoxShape.circle,
                      ),
                      child: isAsked
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    ),
                  ),
                  title: Text(
                    doc['question'],
                    style: GoogleFonts.nunito(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isAsked ? Colors.grey : AppTheme.textDarkColor,
                      decoration: isAsked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppTheme.dangerColor),
                    onPressed: () => context
                        .read<PregnancyProvider>()
                        .deleteDoctorQuestion(id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
