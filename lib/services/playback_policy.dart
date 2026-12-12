/// القرار اللي بيتاخد لما المستخدم يضغط زرار التشغيل في شاشة القراءة.
enum PlaybackAction { pause, resume, startNew }

/// سياسة التشغيل:
/// - مفيش صوت خالص → تشغيل جديد.
/// - الصوت الشغال غير المطلوب (آية واحدة مقابل سورة كاملة، أو سورة تانية)
///   → تشغيل جديد مهما كانت حالته، عشان الطلب الجديد ياخد مكانه.
/// - نفس السورة ونفس الوضع: شغال → إيقاف مؤقت، واقف → resume.
PlaybackAction resolvePlaybackAction({
  required bool isPlaying,
  required int? currentSurahNumber,
  required int surahNumber,
  required bool hasCurrentAudio,
  bool continuousMode = false,
  bool audioIsContinuous = false,
}) {
  if (!hasCurrentAudio) {
    return PlaybackAction.startNew;
  }
  if (continuousMode != audioIsContinuous) {
    return PlaybackAction.startNew;
  }
  if (currentSurahNumber != surahNumber) {
    return PlaybackAction.startNew;
  }
  if (isPlaying) {
    return PlaybackAction.pause;
  }
  return PlaybackAction.resume;
}

/// رقم الآية التالية، أو null لو إحنا على آخر آية في السورة.
int? nextAyahNumber({required int current, required int total}) {
  if (total <= 0) {
    return null;
  }
  if (current >= total) {
    return null;
  }
  return current + 1;
}
