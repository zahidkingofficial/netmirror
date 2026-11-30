import 'package:flutter_test/flutter_test.dart';
import 'package:netmirror/services/app_update.dart';

void main() {
  group('AppUpdate.fromRelease', () {
    test('selects the universal APK for a newer version', () {
      final update = AppUpdate.fromRelease(
        {
          'tag_name': 'v1.10.0',
          'draft': false,
          'prerelease': false,
          'body': 'Playback fixes',
          'assets': [
            {
              'name': 'app-release.apk',
              'browser_download_url':
                  'https://github.com/zahidkingofficial/netmirror/releases/download/v1.10.0/app-release.apk',
            },
          ],
        },
        currentVersion: '1.9.9',
      );

      expect(update, isNotNull);
      expect(update!.version, '1.10.0');
      expect(update.releaseNotes, 'Playback fixes');
      expect(
        update.apkUri.toString(),
        'https://github.com/zahidkingofficial/netmirror/releases/download/v1.10.0/app-release.apk',
      );
    });

    test('does not offer an equal or older release', () {
      expect(
        AppUpdate.fromRelease(
          {'tag_name': 'v1.0.0', 'assets': [_apkAsset()]},
          currentVersion: '1.0.0',
        ),
        isNull,
      );
      expect(
        AppUpdate.fromRelease(
          {'tag_name': 'v0.9.9', 'assets': [_apkAsset()]},
          currentVersion: '1.0.0',
        ),
        isNull,
      );
    });

    test('does not offer prereleases or releases without an APK', () {
      expect(
        AppUpdate.fromRelease(
          {
            'tag_name': 'v1.1.0',
            'prerelease': true,
            'assets': [_apkAsset()],
          },
          currentVersion: '1.0.0',
        ),
        isNull,
      );
      expect(
        AppUpdate.fromRelease(
          {'tag_name': 'v1.1.0', 'assets': []},
          currentVersion: '1.0.0',
        ),
        isNull,
      );
    });
  });
}

Map<String, dynamic> _apkAsset() => {
  'name': 'app-release.apk',
  'browser_download_url':
      'https://github.com/zahidkingofficial/netmirror/releases/download/v1.1.0/app-release.apk',
};
