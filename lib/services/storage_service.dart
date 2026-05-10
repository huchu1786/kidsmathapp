import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class StorageService extends ChangeNotifier {
  static const String _profileKey = 'user_profile';
  UserProfile? _profile;

  UserProfile? get profile => _profile;

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? profileJson = prefs.getString(_profileKey);
    if (profileJson != null) {
      _profile = UserProfile.fromJson(profileJson);
    }
    notifyListeners();
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    _profile = profile;
    await prefs.setString(_profileKey, profile.toJson());
    notifyListeners();
  }

  Future<void> updateScore(int points) async {
    if (_profile == null) return;
    _profile!.totalScore += points;
    await saveProfile(_profile!);
  }

  Future<void> clearProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileKey);
    _profile = null;
    notifyListeners();
  }
}
