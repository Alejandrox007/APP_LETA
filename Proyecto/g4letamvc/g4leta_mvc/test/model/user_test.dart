import 'package:flutter_test/flutter_test.dart';
import 'package:g4leta_mvc/model/task.dart';
import 'package:g4leta_mvc/model/user.dart';

void main() {
  group('createDefaultUser', () {
    test('produce un usuario consistente', () {
      final u = createDefaultUser();
      expect(u.id, 'user_01');
      expect(u.name, isNotEmpty);
      expect(u.email, contains('@'));
      expect(u.avatarUrl, isNull);
      expect(u.preferences.theme, AppThemeMode.dark);
      expect(u.preferences.notificationsEnabled, isTrue);
      expect(u.preferences.defaultPriority, Priority.medium);
    });
  });

  group('UserPreferences serialización', () {
    test('round-trip preserva campos', () {
      const prefs = UserPreferences(
        theme: AppThemeMode.light,
        notificationsEnabled: false,
        defaultPriority: Priority.high,
      );
      final parsed = UserPreferences.fromMap(prefs.toMap());
      expect(parsed.theme, AppThemeMode.light);
      expect(parsed.notificationsEnabled, isFalse);
      expect(parsed.defaultPriority, Priority.high);
    });
  });
}
