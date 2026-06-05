import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../firebase_options.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static FirebaseFirestore? _firestoreInstance;

  static Future<void> initialize() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint("✓ Firebase initialized successfully");

      _firestoreInstance = FirebaseFirestore.instance;
      _firestoreInstance!.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      debugPrint("✓ Firestore settings applied");
    } catch (e) {
      debugPrint("❌ Firebase initialization error: $e");
    }
  }

  static FirebaseFirestore get firestore =>
      _firestoreInstance ?? FirebaseFirestore.instance;

  static FirebaseAuth get auth => _auth;
  static User? get currentUser => _auth.currentUser;
  static bool get isLoggedIn => _auth.currentUser != null;
  static String? get userId => _auth.currentUser?.uid;

  static Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    String? name,
  }) async {
    try {
      debugPrint("🔄 Starting signup for email: $email");

      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;
      debugPrint("✅ User created: $uid");

      final wrote = await _writeWithRetry(
        ref: firestore.collection('users').doc(uid),
        data: {
          'uid': uid,
          'email': email,
          if (name != null && name.isNotEmpty) 'name': name,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

      if (!wrote) {
        debugPrint("⚠️ Initial user doc could not be written (rules issue?)");
      }

      return {
        'success': true,
        'user': userCredential,
        'message': 'Account created successfully!',
      };
    } on FirebaseAuthException catch (e) {
      debugPrint("❌ FirebaseAuthException during signup: ${e.code}");
      return {
        'success': false,
        'error': e.code,
        'message': _authErrorMessage(e.code, isSignup: true),
      };
    } catch (e) {
      debugPrint("❌ Unexpected signup error: $e");
      return {
        'success': false,
        'error': 'unknown',
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  static Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("🔄 Starting login for email: $email");
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint("✅ Login successful: ${userCredential.user?.uid}");
      return {
        'success': true,
        'user': userCredential,
        'message': 'Login successful!',
      };
    } on FirebaseAuthException catch (e) {
      debugPrint("❌ FirebaseAuthException during login: ${e.code}");
      return {
        'success': false,
        'error': e.code,
        'message': _authErrorMessage(e.code, isSignup: false),
      };
    } catch (e) {
      debugPrint("❌ Unexpected login error: $e");
      return {
        'success': false,
        'error': 'unknown',
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
  }

  static Future<Map<String, dynamic>> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      return {
        'success': true,
        'user': userCredential,
        'message': 'Guest mode activated!',
      };
    } on FirebaseAuthException catch (e) {
      debugPrint("❌ Anonymous login error: ${e.message}");
      return {
        'success': false,
        'error': e.code,
        'message': e.code == 'operation-not-allowed'
            ? 'Anonymous accounts are not enabled. Please sign up instead.'
            : e.message ?? 'An error occurred during guest login.',
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'unknown',
        'message': 'An unexpected error occurred. Please try again.',
      };
    }
  }

  static Future<bool> saveUserProfile({
    required String name,
    required double height,
    required double weight,
  }) async {
    if (userId == null) {
      debugPrint("❌ saveUserProfile: no user logged in");
      return false;
    }

    final data = {
      'name': name,
      'height': height,
      'weight': weight,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    return _writeWithRetry(
      ref: firestore.collection('users').doc(userId),
      data: data,
      merge: true,
    );
  }

  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (userId == null) return null;
    try {
      DocumentSnapshot doc;
      try {
        // Removed Source.server so it uses smart caching automatically
        doc = await firestore
            .collection('users')
            .doc(userId)
            .get()
            .timeout(const Duration(seconds: 5)); // Lowered to 5 seconds
      } catch (_) {
        debugPrint("⚠️ Server unreachable, trying cache for profile");
        doc = await firestore
            .collection('users')
            .doc(userId)
            .get(const GetOptions(source: Source.cache));
      }
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      debugPrint("❌ Get profile error: $e");
      return null;
    }
  }

  static Future<bool> savePregnancyData({
    required Map<String, dynamic> pregnancyData,
  }) async {
    if (userId == null) return false;

    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('pregnancyData')
          .doc('current'),
      data: {
        ...pregnancyData,
        'syncedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> updatePregnancyWeek(int week) async {
    if (userId == null) return false;

    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('pregnancyData')
          .doc('current'),
      data: {
        'weekNumber': week,
        'weekUpdatedAt': FieldValue.serverTimestamp(),
        'syncedAt': FieldValue.serverTimestamp(),
      },
      merge: true,
    );
  }

  static Future<Map<String, dynamic>?> getPregnancyData() async {
    if (userId == null) return null;
    try {
      DocumentSnapshot doc;
      try {
        doc = await firestore
            .collection('users')
            .doc(userId)
            .collection('pregnancyData')
            .doc('current')
            .get()
            .timeout(const Duration(seconds: 5)); // Lowered to 5 seconds
      } catch (_) {
        debugPrint("⚠️ Server unreachable, trying cache for pregnancy data");
        doc = await firestore
            .collection('users')
            .doc(userId)
            .collection('pregnancyData')
            .doc('current')
            .get(const GetOptions(source: Source.cache));
      }
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      debugPrint("❌ Get pregnancy data error: $e");
      return null;
    }
  }

  static Future<bool> saveMoodEntry({
    required DateTime date,
    required String mood,
    required String emoji,
  }) async {
    if (userId == null) return false;
    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('moods')
          .doc(date.toIso8601String().split('T')[0]),
      data: {
        'date': Timestamp.fromDate(date),
        'mood': mood,
        'emoji': emoji,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> saveDischargeEntry({
    required DateTime date,
    required String type,
    required String amount,
  }) async {
    if (userId == null) return false;
    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('discharges')
          .doc(date.toIso8601String().split('T')[0]),
      data: {
        'date': Timestamp.fromDate(date),
        'type': type,
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> saveSymptomEntry({
    required DateTime date,
    required String symptomName,
    required int severity,
  }) async {
    if (userId == null) return false;
    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('symptoms')
          .doc('${date.toIso8601String().split('T')[0]}_$symptomName'),
      data: {
        'date': Timestamp.fromDate(date),
        'symptom': symptomName,
        'severity': severity,
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
  }

  static Future<bool> saveDailyHealthEntry({
    required DateTime date,
    required String mood,
    required String moodEmoji,
    required List<Map<String, dynamic>> symptoms,
    required String dischargeType,
    required String dischargeAmount,
    String? notes,
  }) async {
    if (userId == null) return false;
    try {
      final batch = firestore.batch();
      final dateStr = date.toIso8601String().split('T')[0];

      batch.set(
        firestore
            .collection('users')
            .doc(userId)
            .collection('moods')
            .doc(dateStr),
        {
          'date': Timestamp.fromDate(date),
          'mood': mood,
          'emoji': moodEmoji,
          'notes': notes ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

      batch.set(
        firestore
            .collection('users')
            .doc(userId)
            .collection('discharges')
            .doc(dateStr),
        {
          'date': Timestamp.fromDate(date),
          'type': dischargeType,
          'amount': dischargeAmount,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );

      for (int i = 0; i < symptoms.length; i++) {
        final symptom = symptoms[i];
        batch.set(
          firestore
              .collection('users')
              .doc(userId)
              .collection('symptoms')
              .doc('${dateStr}_${i}_${symptom['name']}'),
          {
            'date': Timestamp.fromDate(date),
            'symptom': symptom['name'] ?? 'Unknown',
            'severity': symptom['severity'] ?? 0,
            'notes': symptom['notes'] ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          },
        );
      }

      await batch.commit().timeout(
          const Duration(seconds: 30)); // Increased timeout for Flutter Web
      return true;
    } catch (e) {
      debugPrint("❌ Save daily health entry error: $e");
      return false;
    }
  }

  static Future<Map<String, dynamic>?> getDailyHealthSummary(
      DateTime date) async {
    if (userId == null) return null;
    try {
      final dateStr = date.toIso8601String().split('T')[0];
      final results = await Future.wait([
        firestore
            .collection('users')
            .doc(userId)
            .collection('moods')
            .doc(dateStr)
            .get(),
        firestore
            .collection('users')
            .doc(userId)
            .collection('discharges')
            .doc(dateStr)
            .get(),
      ]).timeout(const Duration(seconds: 10));

      final symptomsSnapshot = await firestore
          .collection('users')
          .doc(userId)
          .collection('symptoms')
          .where('date', isEqualTo: Timestamp.fromDate(date))
          .get()
          .timeout(const Duration(seconds: 10));

      return {
        'mood': (results[0] as DocumentSnapshot).data(),
        'discharge': (results[1] as DocumentSnapshot).data(),
        'symptoms': symptomsSnapshot.docs.map((doc) => doc.data()).toList(),
        'date': dateStr,
      };
    } catch (e) {
      debugPrint("❌ Get daily health summary error: $e");
      return null;
    }
  }

  static Stream<DocumentSnapshot> streamUserProfile() {
    if (userId == null) return const Stream.empty();
    return firestore.collection('users').doc(userId).snapshots();
  }

  static Stream<DocumentSnapshot> streamPregnancyData() {
    if (userId == null) return const Stream.empty();
    return firestore
        .collection('users')
        .doc(userId)
        .collection('pregnancyData')
        .doc('current')
        .snapshots();
  }

  static Future<bool> batchUpdateData({
    required Map<String, dynamic> profileUpdates,
  }) async {
    if (userId == null) return false;
    try {
      final batch = firestore.batch();
      batch.update(
        firestore.collection('users').doc(userId),
        {...profileUpdates, 'updatedAt': FieldValue.serverTimestamp()},
      );
      await batch.commit().timeout(
          const Duration(seconds: 30)); // Increased timeout for Flutter Web
      return true;
    } catch (e) {
      debugPrint("❌ Batch update error: $e");
      return false;
    }
  }

  static Future<bool> deleteAllUserData() async {
    if (userId == null) return false;
    try {
      final collections = ['pregnancyData', 'moods', 'discharges', 'symptoms'];
      for (final col in collections) {
        if (col == 'pregnancyData') {
          await firestore
              .collection('users')
              .doc(userId)
              .collection(col)
              .doc('current')
              .delete();
        } else {
          final snapshot = await firestore
              .collection('users')
              .doc(userId)
              .collection(col)
              .get();
          for (final doc in snapshot.docs) {
            await doc.reference.delete();
          }
        }
      }
      await firestore.collection('users').doc(userId).delete();
      return true;
    } catch (e) {
      debugPrint("❌ Delete user data error: $e");
      return false;
    }
  }

  static Future<bool> _writeWithRetry({
    required DocumentReference ref,
    required Map<String, dynamic> data,
    bool merge = false,
    int maxAttempts = 3,
  }) async {
    for (int attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        if (merge) {
          await ref.set(data, SetOptions(merge: true)).timeout(
              const Duration(seconds: 25)); // Increased timeout for Flutter Web
        } else {
          await ref.set(data).timeout(
              const Duration(seconds: 25)); // Increased timeout for Flutter Web
        }
        debugPrint(
            "✅ Firestore write succeeded (attempt $attempt): ${ref.path}");
        return true;
      } catch (e) {
        debugPrint("⚠️ Firestore write attempt $attempt failed: $e");
        if (attempt < maxAttempts) {
          await Future.delayed(Duration(
              seconds: 2 << (attempt - 1))); // Increased delay between retries
        }
      }
    }
    debugPrint("❌ All $maxAttempts write attempts failed for: ${ref.path}");
    return false;
  }

  static String _authErrorMessage(String code, {required bool isSignup}) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please log in instead.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'user-not-found':
        return 'No account found with this email. Please sign up first.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please try again.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return isSignup
            ? 'Signup failed. Please try again.'
            : 'Login failed. Please try again.';
    }
  }

  // --- DOCTOR QUESTIONS FIREBASE METHODS ---

  static Future<bool> saveDoctorQuestion(dynamic question) async {
    if (userId == null) return false;
    // Assuming 'question' is QuestionForDoctor, we convert it to JSON
    return _writeWithRetry(
      ref: firestore
          .collection('users')
          .doc(userId)
          .collection('doctorQuestions')
          .doc(question.id),
      data: question.toJson(),
    );
  }

  static Future<bool> deleteDoctorQuestion(String questionId) async {
    if (userId == null) return false;
    try {
      await firestore
          .collection('users')
          .doc(userId)
          .collection('doctorQuestions')
          .doc(questionId)
          .delete();
      return true;
    } catch (e) {
      debugPrint("❌ Error deleting question: $e");
      return false;
    }
  }

  static Stream<QuerySnapshot> streamDoctorQuestions() {
    if (userId == null) {
      // This tells Dart exactly what type of empty stream to return so it doesn't get confused
      return const Stream<QuerySnapshot>.empty();
    }
    return firestore
        .collection('users')
        .doc(userId)
        .collection('doctorQuestions')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
