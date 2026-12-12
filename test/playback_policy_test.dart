import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/services/playback_policy.dart';

void main() {
  test('شغال → إيقاف مؤقت', () {
    expect(
      resolvePlaybackAction(
        isPlaying: true,
        currentSurahNumber: 2,
        surahNumber: 2,
        hasCurrentAudio: true,
      ),
      PlaybackAction.pause,
    );
  });

  test('واقف على نفس السورة → resume مش إعادة من الأول', () {
    expect(
      resolvePlaybackAction(
        isPlaying: false,
        currentSurahNumber: 2,
        surahNumber: 2,
        hasCurrentAudio: true,
      ),
      PlaybackAction.resume,
    );
  });

  test('خلصت السورة وبيفتح سورة تانية → تشغيل جديد', () {
    expect(
      resolvePlaybackAction(
        isPlaying: false,
        currentSurahNumber: 2,
        surahNumber: 36,
        hasCurrentAudio: true,
      ),
      PlaybackAction.startNew,
    );
  });

  test('مفيش صوت شغال → تشغيل جديد', () {
    expect(
      resolvePlaybackAction(
        isPlaying: false,
        currentSurahNumber: null,
        surahNumber: 1,
        hasCurrentAudio: false,
      ),
      PlaybackAction.startNew,
    );
  });

  test('زرار الآية التالية بيتقدّم آية واحدة', () {
    expect(nextAyahNumber(current: 1, total: 7), 2);
    expect(nextAyahNumber(current: 5, total: 7), 6);
  });

  test('آخر آية في السورة مفيش بعدها', () {
    expect(nextAyahNumber(current: 7, total: 7), isNull);
    expect(nextAyahNumber(current: 286, total: 286), isNull);
  });
}
