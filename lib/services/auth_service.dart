import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String id;
  String name;
  String avatar; // emoji
  String color; // hex

  UserProfile({
    required this.id,
    required this.name,
    required this.avatar,
    required this.color,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatar': avatar,
        'color': color,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        name: json['name'],
        avatar: json['avatar'],
        color: json['color'],
      );

  Color get colorValue => Color(int.parse(color.replaceFirst('#', '0xFF')));
}

class AuthService extends ChangeNotifier {
  static const _keyProfiles = 'hf_profiles';
  static const _keyCurrentUser = 'hf_current_user';

  List<UserProfile> _profiles = [];
  UserProfile? _currentUser;

  List<UserProfile> get profiles => _profiles;
  UserProfile? get currentUser => _currentUser;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    // Load profiles
    final profilesJson = prefs.getString(_keyProfiles);
    if (profilesJson != null) {
      final list = jsonDecode(profilesJson) as List;
      _profiles = list.map((e) => UserProfile.fromJson(e)).toList();
    } else {
      // Create default profiles on first run
      _profiles = _defaultProfiles();
      await _saveProfiles();
    }

    // Check current session
    final currentId = prefs.getString(_keyCurrentUser);
    if (currentId != null) {
      _currentUser = _profiles.firstWhere(
        (p) => p.id == currentId,
        orElse: () => _profiles.first,
      );
    }

    notifyListeners();
  }

  List<UserProfile> _defaultProfiles() {
    return [
      UserProfile(id: 'user_1', name: 'Usuario 1', avatar: '👤', color: '#3d5af1'),
      UserProfile(id: 'user_2', name: 'Usuario 2', avatar: '👤', color: '#6c4ef2'),
    ];
  }

  Future<void> login(UserProfile user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCurrentUser, user.id);
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyCurrentUser);
    notifyListeners();
  }

  Future<void> addProfile(String name, String avatar, String color) async {
    final id = 'user_${DateTime.now().millisecondsSinceEpoch}';
    _profiles.add(UserProfile(id: id, name: name, avatar: avatar, color: color));
    await _saveProfiles();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile profile) async {
    final idx = _profiles.indexWhere((p) => p.id == profile.id);
    if (idx != -1) {
      _profiles[idx] = profile;
      if (_currentUser?.id == profile.id) _currentUser = profile;
      await _saveProfiles();
      notifyListeners();
    }
  }

  Future<void> deleteProfile(String id) async {
    _profiles.removeWhere((p) => p.id == id);
    await _saveProfiles();
    notifyListeners();
  }

  Future<void> _saveProfiles() async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(_profiles.map((p) => p.toJson()).toList());
    await prefs.setString(_keyProfiles, json);
  }
}
