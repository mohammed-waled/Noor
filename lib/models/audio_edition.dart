/// إصدار صوتي (قارئ) متاح على الـAPI.
class AudioEdition {
  const AudioEdition({
    required this.identifier,
    required this.name,
    required this.englishName,
  });

  final String identifier;
  final String name;
  final String englishName;

  factory AudioEdition.fromJson(Map<String, dynamic> json) {
    return AudioEdition(
      identifier: (json['identifier'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      englishName: (json['englishName'] as String? ?? '').trim(),
    );
  }
}
