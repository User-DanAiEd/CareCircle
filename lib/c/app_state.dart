import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_database/firebase_database.dart';


class AppState {
  static List<Map<String, dynamic>> allFeedbacks = [];
  static List<Map<String, dynamic>> services = [];
  static bool isAdmin = false;
  static String? currentUserId;
  static bool firebaseReady = false;

  // Firebase Realtime Database reference (only when Firebase is initialized)
  static DatabaseReference? get db =>
      firebaseReady ? FirebaseDatabase.instance.ref() : null;

  static final List<Map<String, dynamic>> _defaultServices = [
    {"id": "s1", "name": "Community Health Center"},
    {"id": "s2", "name": "Food Bank Services"},
    {"id": "s3", "name": "Elderly Home Visit & Companionship"},
    {"id": "s4", "name": "Caregiver Support Helpline"},
  ];

  static final List<Map<String, dynamic>> _defaultFeedbacks = [
    {
      "id": "demo-fb-1",
      "service": "Community Health Center",
      "serviceId": "s1",
      "rating": 4.5,
      "comment": "Friendly staff and quick checkup process for seniors.",
      "isAnonymous": false,
      "date": DateTime.now().subtract(const Duration(days: 2)),
      "imageUrl": null,
      "userId": "demo-user",
      "name": "Demo Caregiver",
      "helpfulCount": 3,
    },
    {
      "id": "demo-fb-2",
      "service": "Food Bank Services",
      "serviceId": "s2",
      "rating": 5.0,
      "comment": "Well-organized weekly grocery packs. Very helpful!",
      "isAnonymous": true,
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "imageUrl": null,
      "userId": "other-user",
      "name": "Anonymous",
      "helpfulCount": 5,
    },
  ];

  /// Save feedbacks to local SharedPreferences (and Firebase if available)
  static Future<void> saveFeedbacks() async {
    final prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> encodedList = allFeedbacks.map((f) {
      final copy = Map<String, dynamic>.from(f);
      if (copy['date'] is DateTime) {
        copy['date'] = (copy['date'] as DateTime).toIso8601String();
      }
      return copy;
    }).toList();

    final data = jsonEncode(encodedList);
    await prefs.setString('feedbacks', data);

    if (!firebaseReady) return;
    try {
      await FirebaseDatabase.instance.ref('feedbacks').set(encodedList);
      debugPrint("✅ Uploaded feedbacks to Firebase");
    } catch (e) {
      debugPrint("❌ Failed to upload feedbacks to Firebase: $e");
    }
  }

  /// Load feedbacks from local SharedPreferences
  static Future<void> loadFeedbacks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('feedbacks');

    if (data != null) {
      try {
        final List<dynamic> decoded = jsonDecode(data);
        allFeedbacks = decoded.map<Map<String, dynamic>>((f) {
          final copy = Map<String, dynamic>.from(f);
          if (copy['date'] is String) {
            copy['date'] = DateTime.parse(copy['date']);
          }
          return copy;
        }).toList();
      } catch (e) {
        allFeedbacks = [];
      }
    }
  }

  /// Load feedbacks directly from Firebase, with local fallback
  static Future<void> loadFeedbacksFromFirebase() async {
    await loadFeedbacks();

    if (firebaseReady) {
      try {
        final snapshot = await FirebaseDatabase.instance.ref('feedbacks').get();
        if (snapshot.exists && snapshot.value != null) {
          final List<dynamic> rawList = snapshot.value as List<dynamic>;

          allFeedbacks = rawList.map<Map<String, dynamic>>((item) {
            final map = Map<String, dynamic>.from(item as Map);
            if (map['date'] is String) {
              map['date'] = DateTime.parse(map['date']);
            }
            return map;
          }).toList();

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('feedbacks', jsonEncode(
            allFeedbacks.map((f) {
              final copy = Map<String, dynamic>.from(f);
              copy['date'] = (copy['date'] as DateTime).toIso8601String();
              return copy;
            }).toList(),
          ));

          debugPrint("✅ Feedbacks loaded from Firebase");
        }
      } catch (e) {
        debugPrint("❌ Failed to parse feedbacks from Firebase: $e");
      }
    }

    if (allFeedbacks.isEmpty && !firebaseReady) {
      allFeedbacks = _defaultFeedbacks
          .map((f) => Map<String, dynamic>.from(f))
          .toList();
      await saveFeedbacks();
    }
  }

  /// Save services to local SharedPreferences (and Firebase if available)
  static Future<void> saveServices() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(services);
    await prefs.setString('services', data);

    if (!firebaseReady) return;
    try {
      await db?.child('services').set(services);
    } catch (e) {
      debugPrint("❌ Failed to upload services to Firebase: $e");
    }
  }

  /// Load services from local SharedPreferences
  static Future<void> loadServices() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('services');
    if (data != null) {
      try {
        services = List<Map<String, dynamic>>.from(jsonDecode(data));
      } catch (e) {
        services = [];
      }
    }
  }

  /// Load services directly from Firebase, with local/default fallback
  static Future<void> loadServicesFromFirebase() async {
    await loadServices();

    if (firebaseReady) {
      try {
        final snapshot = await db?.child('services').get();

        if (snapshot != null && snapshot.exists && snapshot.value != null) {
          final List<dynamic> data = List.from(snapshot.value as List);
          services = data.map<Map<String, dynamic>>((item) {
            return Map<String, dynamic>.from(item as Map);
          }).toList();

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('services', jsonEncode(services));

          debugPrint("✅ Services loaded from Firebase (List).");
        } else {
          debugPrint("⚠️ No services found in Firebase.");
        }
      } catch (e) {
        debugPrint("❌ Failed to load/parse services from Firebase: $e");
      }
    }

    if (services.isEmpty) {
      services = _defaultServices
          .map((s) => Map<String, dynamic>.from(s))
          .toList();
      await saveServices();
    }
  }
}