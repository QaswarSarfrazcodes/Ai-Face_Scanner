import 'package:flutter_test/flutter_test.dart';
import 'package:ai_face_scanner_application/models.dart';

void main() {
  group('App Flow & State Transition Integration Tests', () {
    test('User profile and subscription tier progression flow', () {
      var user = const User(
        id: 'usr_abc_001',
        name: 'Jane Doe',
        email: 'jane@example.com',
        isPro: false,
      );

      expect(user.isPro, false);

      // Upgrade simulation
      user = user.copyWith(isPro: true);
      expect(user.isPro, true);

      // Downgrade / reset simulation
      user = user.copyWith(isPro: false);
      expect(user.isPro, false);
    });

    test('Theme and notification preference updates flow', () {
      var prefs = const AppPreferences();
      expect(prefs.theme, ThemeSetting.light);
      expect(prefs.pushNotificationsEnabled, true);

      prefs = prefs.copyWith(
        theme: ThemeSetting.dark,
        pushNotificationsEnabled: false,
      );

      expect(prefs.theme, ThemeSetting.dark);
      expect(prefs.pushNotificationsEnabled, false);
    });
  });
}
