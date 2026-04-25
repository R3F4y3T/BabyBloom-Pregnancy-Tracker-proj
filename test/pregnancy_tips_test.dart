import 'package:flutter_test/flutter_test.dart';
import 'package:babybloom/services/pregnancy_tips_service.dart';

void main() {
  group('PregnancyTipsService Tests', () {
    test('Should return tips for nausea symptom', () {
      final tips =
          PregnancyTipsService.getTipsForSymptom(PregnancySymptom.nausea);

      expect(tips.isNotEmpty, true);
      expect(tips.any((tip) => tip.title.contains("Morning Sickness")), true);
      expect(tips.any((tip) => tip.isEmergency), true);
    });

    test('Should return tips for multiple symptoms', () {
      final symptoms = [PregnancySymptom.nausea, PregnancySymptom.fatigue];
      final tips = PregnancyTipsService.getTipsForSymptoms(symptoms);

      expect(tips.length, greaterThan(2));
      expect(tips.any((tip) => tip.title.contains("Morning Sickness")), true);
      expect(tips.any((tip) => tip.title.contains("Fatigue")), true);
    });

    test('Should prioritize emergency tips', () {
      final symptoms = [PregnancySymptom.nausea];
      final tips = PregnancyTipsService.getTipsForSymptoms(symptoms);

      // Emergency tips should come first
      expect(tips.first.isEmergency, true);
    });

    test('Should return empty list for no symptoms', () {
      final tips = PregnancyTipsService.getTipsForSymptoms([]);
      expect(tips.isEmpty, true);
    });

    test('Should handle all symptoms', () {
      final allSymptoms = PregnancyTipsService.getAllSymptoms();
      expect(allSymptoms.length, 12);

      for (final symptom in allSymptoms) {
        final tips = PregnancyTipsService.getTipsForSymptom(symptom);
        expect(tips.isNotEmpty, true, reason: "No tips found for $symptom");
      }
    });

    test('Should return display names for symptoms', () {
      expect(
          PregnancyTipsService.getSymptomDisplayName(PregnancySymptom.nausea),
          "Nausea/Morning Sickness");
      expect(
          PregnancyTipsService.getSymptomDisplayName(PregnancySymptom.fatigue),
          "Fatigue");
      expect(
          PregnancyTipsService.getSymptomDisplayName(PregnancySymptom.backache),
          "Back Pain");
    });

    test('Tips should have required fields', () {
      final tips =
          PregnancyTipsService.getTipsForSymptom(PregnancySymptom.nausea);
      final tip = tips.first;

      expect(tip.title.isNotEmpty, true);
      expect(tip.description.isNotEmpty, true);
      expect(tip.recommendations.isNotEmpty, true);
      expect(tip.recommendations.every((rec) => rec.isNotEmpty), true);
    });

    test('Should handle specific symptoms: nausea, fatigue, backache', () {
      final symptoms = [
        PregnancySymptom.nausea,
        PregnancySymptom.fatigue,
        PregnancySymptom.backache
      ];

      final tips = PregnancyTipsService.getTipsForSymptoms(symptoms);

      // Should have tips for all three symptoms
      expect(
          tips.any((tip) =>
              tip.title.toLowerCase().contains("morning") ||
              tip.title.toLowerCase().contains("nausea")),
          true);
      expect(
          tips.any((tip) =>
              tip.title.toLowerCase().contains("fatigue") ||
              tip.title.toLowerCase().contains("energy")),
          true);
      expect(
          tips.any((tip) =>
              tip.title.toLowerCase().contains("back") ||
              tip.title.toLowerCase().contains("pain")),
          true);

      // Should include practical recommendations
      final allRecommendations =
          tips.expand((tip) => tip.recommendations).toList();
      expect(allRecommendations.length, greaterThan(10));
    });
  });
}
