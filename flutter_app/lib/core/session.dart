import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api.dart';

class ScholarSession extends ChangeNotifier {
  Map<String, dynamic>? user;
  bool get loggedIn => user != null && Api.token != null;
  bool get organizerApproved =>
      (user?['organizer_profile']?['status'] == 'approved');
  bool get organizerPending =>
      (user?['organizer_profile']?['status'] == 'pending');
  String get name => (user?['name'] ?? 'Teman Scholarify').toString();

  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    Api.token = prefs.getString('scholarify_token');
    if (Api.token != null) {
      try {
        user = await Api.get('/auth/me')
            .then((v) => v['user'] as Map<String, dynamic>);
      } catch (_) {
        Api.token = null;
        await prefs.remove('scholarify_token');
      }
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    final data =
        await Api.post('/auth/login', {'email': email, 'password': password});
    await _accept(data);
  }

  Future<void> register(String name, String email, String password) async {
    final data = await Api.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'password_confirmation': password
    });
    await _accept(data);
  }

  Future<void> _accept(Map<String, dynamic> response) async {
    user = response['user'] as Map<String, dynamic>;
    Api.token = response['token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('scholarify_token', Api.token!);
    notifyListeners();
  }

  Future<void> refresh() async {
    if (!loggedIn) return;
    final data = await Api.get('/auth/me');
    user = data['user'] as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> updateProfile(String name, String email) async {
    final response =
        await Api.put('/auth/profile', {'name': name, 'email': email});
    user = response['user'] as Map<String, dynamic>;
    notifyListeners();
  }

  Future<void> changePassword(String current, String next) async {
    await Api.put('/auth/password', {
      'current_password': current,
      'password': next,
      'password_confirmation': next
    });
  }

  Future<void> signOut() async {
    try {
      await Api.post('/auth/logout', {});
    } catch (_) {}
    Api.token = null;
    user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('scholarify_token');
    notifyListeners();
  }
}

final session = ScholarSession();
