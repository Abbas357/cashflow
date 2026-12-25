import 'package:cash_flow/services/how_to_videos.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the id comes out of every kind of address, and out of nothing else', () {
    for (final address in [
      'https://www.youtube.com/watch?v=dQw4_9Wg-cQ',
      'https://www.youtube.com/watch?list=PL123&v=dQw4_9Wg-cQ&t=12s',
      'https://m.youtube.com/watch?v=dQw4_9Wg-cQ',
      'https://youtube.com/shorts/dQw4_9Wg-cQ?si=abc',
      'https://youtu.be/dQw4_9Wg-cQ?si=abc',
      'https://www.youtube.com/embed/dQw4_9Wg-cQ',
      'https://www.youtube-nocookie.com/embed/dQw4_9Wg-cQ?rel=0',
      'https://studio.youtube.com/video/dQw4_9Wg-cQ/edit',
      ' https://youtu.be/dQw4_9Wg-cQ\n',
    ]) {
      expect(youTubeId(address), 'dQw4_9Wg-cQ', reason: address);
    }
    for (final address in [
      'https://www.youtube.com/watch?v=REPLACE-ME-bus',
      'https://www.youtube.com/watch?v=REPLACE-ME-cashflow',
      'https://www.youtube.com/watch?v=dQw4_9Wg-cQx',
      'https://www.youtube.com/watch?v=dQw4_9Wg"cQ',
      'https://www.youtube.com/@somebody/playlists12',
      'https://www.youtube.com/',
      'https://youtu.be/',
      'https://notyoutube.com/watch?v=dQw4_9Wg-cQ',
      'https://youtube.com.example.org/watch?v=dQw4_9Wg-cQ',
      'https://www.youtube.com/watch?v=%FF',
      'https://[bad',
      '',
    ]) {
      expect(youTubeId(address), isNull, reason: address);
    }
  });

  test('the list is read once a day, sooner while a placeholder is left, and kept when it cannot be read', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsController(await SharedPreferences.getInstance());
    var now = DateTime(2026, 12, 25, 9);
    var asked = 0;
    var urls = {'rent': 'https://youtu.be/aaaaaaaaaaa', 'bus': 'https://www.youtube.com/watch?v=REPLACE-ME-bus'};
    var broken = false;
    final videos = HowToVideos(
      settings,
      now: () => now,
      fetch: () async {
        asked++;
        if (broken) throw Exception('no such table');
        return [for (final e in urls.entries) {'code': e.key, 'url': e.value}];
      },
    );

    await videos.check();
    await videos.check();
    expect(asked, 1);
    expect(settings.howToVideos, {'rent': 'aaaaaaaaaaa'});

    urls = {'rent': 'https://youtu.be/ccccccccccc', 'bus': 'https://youtu.be/bbbbbbbbbbb'};
    now = now.add(const Duration(hours: 1));
    await videos.check();
    expect(settings.howToVideos, {'rent': 'ccccccccccc', 'bus': 'bbbbbbbbbbb'});

    now = now.add(const Duration(hours: 23));
    await videos.check();
    expect(asked, 2);

    broken = true;
    now = now.add(const Duration(hours: 1));
    await videos.check();
    expect(asked, 3);
    expect(settings.howToVideos, {'rent': 'ccccccccccc', 'bus': 'bbbbbbbbbbb'});

    await settings.eraseAll();
    expect(settings.howToVideos, hasLength(2));

    broken = false;
    now = DateTime(2020);
    await videos.check();
    expect(asked, 4);
  });
}
