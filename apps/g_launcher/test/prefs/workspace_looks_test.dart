import 'package:flutter_test/flutter_test.dart';
import 'package:g_launcher/data/prefs/launcher_prefs.dart';

void main() {
  group('WorkspaceLook', () {
    test('survives a JSON round trip inside LauncherPrefs', () {
      const prefs = LauncherPrefs(
        workspaceLooks: [
          WorkspaceLook(page: 1, name: 'Work', wallpaper: '/w/a.jpg'),
          WorkspaceLook(page: 3, wallpaper: 'theme:wall2.png'),
        ],
      );
      final back = LauncherPrefs.fromJson(prefs.toJson());
      expect(back.workspaceLooks, prefs.workspaceLooks);
      expect(back, prefs);
    });

    test('old prefs without the key read as no looks', () {
      final back = LauncherPrefs.fromJson(const LauncherPrefs().toJson());
      expect(back.workspaceLooks, isEmpty);
      expect(const LauncherPrefs().toJson().containsKey('workspaceLooks'),
          isFalse);
    });

    test('a blank name and no wallpaper is empty', () {
      expect(const WorkspaceLook(page: 0, name: '  ').isEmpty, isTrue);
      expect(const WorkspaceLook(page: 0, name: 'Media').isEmpty, isFalse);
      expect(const WorkspaceLook(page: 0, wallpaper: 'x').isEmpty, isFalse);
    });

    test('atPage moves the look and keeps its contents', () {
      const look = WorkspaceLook(page: 2, name: 'Media', wallpaper: 'x');
      expect(
        look.atPage(0),
        const WorkspaceLook(page: 0, name: 'Media', wallpaper: 'x'),
      );
    });
  });
}
