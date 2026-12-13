import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Copie locale des données Supabase (Supabase reste la source de vérité).
/// Le mot de passe n'est jamais enregistré ici.
class LocalStore {
  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static const _lastPhone = 'tombdo.lastPhone';
  static const catalogKey = 'tombdo.catalog';
  static String profileKey(String userId) => 'tombdo.user.$userId.profile';
  static String ordersKey(String userId) => 'tombdo.user.$userId.orders';

  // Une panne du stockage local ne doit jamais bloquer l'application.
  static Future<void> saveJson(String key, Object value) async {
    try {
      await _prefs.setString(key, jsonEncode(value));
    } catch (e) {
      debugPrint('Sauvegarde locale impossible : $e');
    }
  }

  static Future<Map<String, dynamic>?> readMap(String key) async {
    try {
      final raw = await _prefs.getString(key);
      return raw == null ? null : Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  static Future<List<Map<String, dynamic>>?> readList(String key) async {
    try {
      final raw = await _prefs.getString(key);
      if (raw == null) return null;
      return (jsonDecode(raw) as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return null;
    }
  }

  static Future<void> savePhone(String phone) async {
    try {
      await _prefs.setString(_lastPhone, phone);
    } catch (e) {
      debugPrint('Sauvegarde locale impossible : $e');
    }
  }

  static Future<String?> readPhone() async {
    try {
      return await _prefs.getString(_lastPhone);
    } catch (_) {
      return null;
    }
  }

  /// À la déconnexion : efface les données personnelles, garde le numéro.
  static Future<void> clearUser(String userId) async {
    try {
      await _prefs.remove(profileKey(userId));
      await _prefs.remove(ordersKey(userId));
    } catch (e) {
      debugPrint('Effacement local impossible : $e');
    }
  }
}
