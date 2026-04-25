enum PregnancySymptom {
  nausea,
  fatigue,
  backache,
  headache,
  moodSwings,
  cravings,
  swelling,
  heartburn,
  constipation,
  insomnia,
  shortnessOfBreath,
  dizziness,
}

class PregnancyTip {
  final String title;
  final String description;
  final List<String> recommendations;
  final bool isEmergency;

  PregnancyTip({
    required this.title,
    required this.description,
    required this.recommendations,
    this.isEmergency = false,
  });
}

class PregnancyTipsService {
  static final Map<PregnancySymptom, List<PregnancyTip>> _symptomTips = {
    PregnancySymptom.nausea: [
      PregnancyTip(
        title: "Morning Sickness Relief",
        description: "Nausea is common during pregnancy, especially in the first trimester.",
        recommendations: [
          "Eat small, frequent meals throughout the day",
          "Avoid spicy, greasy, or heavily processed foods",
          "Keep crackers by your bed and eat a few before getting up",
          "Stay hydrated with small sips of water or ginger tea",
          "Try ginger supplements or acupressure wristbands",
          "Get fresh air and avoid strong odors",
        ],
      ),
      PregnancyTip(
        title: "When to Contact Your Doctor",
        description: "Severe nausea may require medical attention.",
        recommendations: [
          "Contact your doctor if you can't keep any fluids down for 24 hours",
          "Seek immediate help if you're losing weight rapidly",
          "Watch for signs of dehydration (dark urine, dizziness)",
        ],
        isEmergency: true,
      ),
    ],
    PregnancySymptom.fatigue: [
      PregnancyTip(
        title: "Managing Pregnancy Fatigue",
        description: "Your body is working hard to grow a baby, so fatigue is normal.",
        recommendations: [
          "Prioritize 8-10 hours of sleep per night",
          "Take short naps during the day when possible",
          "Accept help from family and friends",
          "Gentle exercise like walking can boost energy",
          "Maintain a balanced diet rich in iron and protein",
          "Stay hydrated throughout the day",
        ],
      ),
      PregnancyTip(
        title: "Energy-Boosting Foods",
        description: "Nutrition plays a key role in managing fatigue.",
        recommendations: [
          "Eat iron-rich foods: lean meats, beans, spinach",
          "Include complex carbs: whole grains, sweet potatoes",
          "Snack on nuts and fruits for sustained energy",
          "Avoid sugary foods that cause energy crashes",
        ],
      ),
    ],
    PregnancySymptom.backache: [
      PregnancyTip(
        title: "Back Pain Relief",
        description: "Back pain is common as your body changes during pregnancy.",
        recommendations: [
          "Practice good posture: stand tall, shoulders back",
          "Use proper lifting techniques: bend at the knees",
          "Sleep on your side with pillows for support",
          "Try pregnancy-safe stretches and yoga",
          "Apply warm compresses to sore areas",
          "Consider a pregnancy support belt",
        ],
      ),
      PregnancyTip(
        title: "Preventive Measures",
        description: "Simple habits can help prevent back pain.",
        recommendations: [
          "Avoid high heels and wear supportive shoes",
          "Don't stand or sit for long periods without breaks",
          "Use a chair with good back support",
          "Maintain a healthy weight gain",
        ],
      ),
    ],
    PregnancySymptom.headache: [
      PregnancyTip(
        title: "Headache Management",
        description: "Hormonal changes can cause headaches during pregnancy.",
        recommendations: [
          "Rest in a dark, quiet room",
          "Apply cold compresses to your forehead",
          "Stay well hydrated",
          "Practice gentle neck stretches",
          "Try pregnancy-safe massage",
        ],
      ),
      PregnancyTip(
        title: "When to Seek Help",
        description: "Some headaches require medical attention.",
        recommendations: [
          "Contact your doctor for severe or persistent headaches",
          "Seek immediate care for headaches with vision changes",
          "Watch for headaches accompanied by swelling or high blood pressure",
        ],
        isEmergency: true,
      ),
    ],
    PregnancySymptom.moodSwings: [
      PregnancyTip(
        title: "Managing Mood Changes",
        description: "Hormonal fluctuations can affect your emotional state.",
        recommendations: [
          "Acknowledge your feelings without judgment",
          "Talk to your partner, friends, or a support group",
          "Practice relaxation techniques: deep breathing, meditation",
          "Get regular physical activity",
          "Maintain a consistent sleep schedule",
          "Consider speaking with a therapist if mood changes are severe",
        ],
      ),
    ],
    PregnancySymptom.cravings: [
      PregnancyTip(
        title: "Healthy Craving Management",
        description: "Food cravings are normal, but can be managed healthily.",
        recommendations: [
          "Find healthier alternatives to unhealthy cravings",
          "Eat balanced meals to reduce intense cravings",
          "Stay hydrated - thirst can mimic hunger",
          "Allow small portions of craved foods occasionally",
          "Keep healthy snacks readily available",
        ],
      ),
    ],
    PregnancySymptom.swelling: [
      PregnancyTip(
        title: "Managing Swelling (Edema)",
        description: "Mild swelling is normal, but should be monitored.",
        recommendations: [
          "Elevate your feet when resting",
          "Avoid standing for long periods",
          "Stay well hydrated",
          "Reduce sodium intake",
          "Wear comfortable, supportive shoes",
          "Try gentle walking or swimming",
        ],
      ),
      PregnancyTip(
        title: "When to Contact Your Doctor",
        description: "Sudden or severe swelling needs medical attention.",
        recommendations: [
          "Contact your doctor for sudden severe swelling",
          "Seek immediate help for swelling in face or hands",
          "Watch for swelling accompanied by headache or vision changes",
        ],
        isEmergency: true,
      ),
    ],
    PregnancySymptom.heartburn: [
      PregnancyTip(
        title: "Heartburn Relief",
        description: "Hormonal changes can cause acid reflux and heartburn.",
        recommendations: [
          "Eat small, frequent meals",
          "Avoid spicy, fatty, or acidic foods",
          "Don't lie down right after eating",
          "Sleep with your head elevated",
          "Chew gum after meals to increase saliva",
          "Drink milk or eat yogurt for relief",
        ],
      ),
    ],
    PregnancySymptom.constipation: [
      PregnancyTip(
        title: "Constipation Relief",
        description: "Hormonal changes can slow digestion during pregnancy.",
        recommendations: [
          "Increase fiber intake: fruits, vegetables, whole grains",
          "Drink plenty of water throughout the day",
          "Get regular physical activity like walking",
          "Try prunes or prune juice",
          "Establish a regular bathroom routine",
        ],
      ),
    ],
    PregnancySymptom.insomnia: [
      PregnancyTip(
        title: "Sleep Better During Pregnancy",
        description: "Sleep can be challenging as your pregnancy progresses.",
        recommendations: [
          "Establish a consistent bedtime routine",
          "Sleep on your left side with pillows for support",
          "Avoid caffeine, especially in the afternoon",
          "Keep the bedroom cool and dark",
          "Try relaxation techniques before bed",
          "Limit fluids before bedtime to reduce bathroom trips",
        ],
      ),
    ],
    PregnancySymptom.shortnessOfBreath: [
      PregnancyTip(
        title: "Managing Shortness of Breath",
        description: "Your growing uterus puts pressure on your diaphragm.",
        recommendations: [
          "Sit or stand up straight to give lungs more room",
          "Sleep with your head elevated",
          "Avoid overexertion and take frequent breaks",
          "Practice deep breathing exercises",
          "Try pregnancy-safe yoga poses",
        ],
      ),
      PregnancyTip(
        title: "When to Seek Help",
        description: "Severe breathing difficulties need medical attention.",
        recommendations: [
          "Contact your doctor if breathing is very difficult",
          "Seek immediate help for chest pain or severe shortness of breath",
          "Watch for breathing problems accompanied by dizziness or fainting",
        ],
        isEmergency: true,
      ),
    ],
    PregnancySymptom.dizziness: [
      PregnancyTip(
        title: "Managing Dizziness",
        description: "Blood pressure changes can cause dizziness during pregnancy.",
        recommendations: [
          "Get up slowly from sitting or lying positions",
          "Stay well hydrated and eat regular meals",
          "Avoid hot showers or standing for long periods",
          "Sit or lie down when you feel dizzy",
          "Keep snacks handy to maintain blood sugar",
        ],
      ),
      PregnancyTip(
        title: "When to Contact Your Doctor",
        description: "Some dizziness requires medical evaluation.",
        recommendations: [
          "Contact your doctor for frequent or severe dizziness",
          "Seek immediate help for dizziness with fainting or chest pain",
          "Watch for dizziness accompanied by vaginal bleeding",
        ],
        isEmergency: true,
      ),
    ],
  };

  static List<PregnancyTip> getTipsForSymptoms(List<PregnancySymptom> symptoms) {
    List<PregnancyTip> allTips = [];
    
    for (PregnancySymptom symptom in symptoms) {
      if (_symptomTips.containsKey(symptom)) {
        allTips.addAll(_symptomTips[symptom]!);
      }
    }
    
    // Remove duplicates based on title
    Map<String, PregnancyTip> uniqueTips = {};
    for (PregnancyTip tip in allTips) {
      uniqueTips[tip.title] = tip;
    }
    
    // Sort tips: emergency tips first, then by title
    List<PregnancyTip> sortedTips = uniqueTips.values.toList();
    sortedTips.sort((a, b) {
      if (a.isEmergency && !b.isEmergency) return -1;
      if (!a.isEmergency && b.isEmergency) return 1;
      return a.title.compareTo(b.title);
    });
    
    return sortedTips;
  }

  static List<PregnancyTip> getTipsForSymptom(PregnancySymptom symptom) {
    return getTipsForSymptoms([symptom]);
  }

  static List<PregnancySymptom> getAllSymptoms() {
    return PregnancySymptom.values;
  }

  static String getSymptomDisplayName(PregnancySymptom symptom) {
    switch (symptom) {
      case PregnancySymptom.nausea:
        return "Nausea/Morning Sickness";
      case PregnancySymptom.fatigue:
        return "Fatigue";
      case PregnancySymptom.backache:
        return "Back Pain";
      case PregnancySymptom.headache:
        return "Headaches";
      case PregnancySymptom.moodSwings:
        return "Mood Swings";
      case PregnancySymptom.cravings:
        return "Food Cravings";
      case PregnancySymptom.swelling:
        return "Swelling";
      case PregnancySymptom.heartburn:
        return "Heartburn";
      case PregnancySymptom.constipation:
        return "Constipation";
      case PregnancySymptom.insomnia:
        return "Sleep Problems";
      case PregnancySymptom.shortnessOfBreath:
        return "Shortness of Breath";
      case PregnancySymptom.dizziness:
        return "Dizziness";
    }
  }
}
