import 'package:shared_preferences/shared_preferences.dart';

class DemoSession {
  static const _sessionKey = 'demoSessionActive';

  Future<bool> restore() async {
    final preferences = await SharedPreferences.getInstance();
    // Remove credentials saved by the previous prototype.
    for (final key in ['savedEmail', 'savedPassword', 'isLoggedIn']) {
      if (preferences.containsKey(key) && !await preferences.remove(key)) {
        throw StateError('Could not remove legacy login data');
      }
    }
    return preferences.getBool(_sessionKey) ?? false;
  }

  Future<void> setActive(bool active) async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setBool(_sessionKey, active)) {
      throw StateError('Could not save the demo session');
    }
  }
}
