/// القرار اللي بيتاخد لما المستخدم يضغط زرار التشغيل في شاشة القراءة.
enum PlaybackAction { pause, resume, startNew }

/// سياسة التشغيل: نفس السورة وواقف على مقطع → resume،
/// سورة تانية أو مفيش حاجة → تشغيل جديد، وشغال → إيقاف مؤقت.
PlaybackAction resolvePlaybackAction({
  required bool isPlaying,
  required int? currentSurahNumber,
  required int surahNumber,
  required bool hasCurrentAudio,
}) {
  if (isPlaying) {
    return PlaybackAction.pause;
  }
  if (hasCurrentAudio && currentSurahNumber == surahNumber) {
    return PlaybackAction.resume;
  }
  return PlaybackAction.startNew;
}
