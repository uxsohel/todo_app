import 'package:shared_preferences/shared_preferences.dart';

class DemoProfile {
  const DemoProfile({required this.name, required this.email});

  static const _key = 'demoProfile';
  static const defaultProfile = DemoProfile(
    name: 'Sohel Rana',
    email: 'sohel@example.com',
  );

  final String name;
  final String email;

  static Future<DemoProfile> load() async {
    final preferences = await SharedPreferences.getInstance();
    final fields = preferences.getStringList(_key);
    if (fields == null || fields.length != 2) return defaultProfile;
    return DemoProfile(name: fields[0], email: fields[1]);
  }

  Future<void> save() async {
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.setStringList(_key, [name, email])) {
      throw StateError('Could not save the demo profile');
    }
  }
}
