import 'package:dio/dio.dart';

import '../models/api_failure.dart';
import '../models/audio_edition.dart';
import '../models/ayah_search_result.dart';
import '../models/surah.dart';
import '../models/surah_detail.dart';

/// كل النداءات على alquran.cloud هنا، مش في الويدجتس.
class QuranApiService {
  QuranApiService({Dio? dio, String baseUrl = defaultBaseUrl})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 15),
                headers: <String, String>{'Accept': 'application/json'},
                responseType: ResponseType.json,
              ),
            );

  static const String defaultBaseUrl = 'https://api.alquran.cloud/v1';

  /// القرّاء المفضّلين بالترتيب، وباقي الإصدارات الصوتية بتستعمل كبديل.
  static const List<String> preferredReciters = <String>[
    'ar.alafasy',
    'ar.abdulbasitmurattal',
    'ar.husary',
    'ar.minshawi',
    'ar.abdurrahmaansudais',
    'ar.mahermuaiqly',
    'ar.shaatree',
    'ar.hudhaify',
    'ar.ahmedajamy',
    'ar.muhammadayyoub',
  ];

  final Dio _dio;

  Future<List<Surah>> fetchSurahs() async {
    final Object? data = await _getData('/surah');
    if (data is! List) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'رد غير متوقع من السيرفر لقائمة السور.',
      );
    }
    final List<Surah> surahs = data
        .whereType<Map<String, dynamic>>()
        .map(Surah.fromJson)
        .where((Surah surah) => surah.number > 0)
        .toList(growable: false);
    if (surahs.isEmpty) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'قائمة السور رجعت فاضية. جرّب تاني.',
      );
    }
    return surahs;
  }

  Future<List<AudioEdition>> fetchAudioEditions() async {
    final Object? data = await _getData(
      '/edition',
      query: <String, dynamic>{'format': 'audio', 'language': 'ar'},
    );
    if (data is! List) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'رد غير متوقع من السيرفر لقائمة القرّاء.',
      );
    }
    final List<AudioEdition> editions = data
        .whereType<Map<String, dynamic>>()
        .map(AudioEdition.fromJson)
        .where((AudioEdition edition) => edition.identifier.isNotEmpty)
        .toList();
    if (editions.isEmpty) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'قائمة القرّاء رجعت فاضية. جرّب تاني.',
      );
    }
    final Map<String, AudioEdition> byId = <String, AudioEdition>{
      for (final AudioEdition edition in editions) edition.identifier: edition,
    };
    final List<AudioEdition> ordered = <AudioEdition>[
      for (final String id in preferredReciters)
        if (byId.containsKey(id)) byId[id]!,
    ];
    return ordered.isNotEmpty ? ordered : editions.take(8).toList();
  }

  Future<SurahDetail> fetchSurah(int surahNumber, {required String reciterId}) async {
    final Object? data = await _getData('/surah/$surahNumber/$reciterId');
    if (data is! Map<String, dynamic>) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'رد غير متوقع من السيرفر لآيات السورة.',
      );
    }
    final SurahDetail detail = SurahDetail.fromJson(data);
    if (detail.ayahs.isEmpty) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'مفيش آيات في الرد. جرّب قارئ تاني من الإعدادات.',
      );
    }
    return detail;
  }

  /// بحث في نص المصحف كله عن كلمة أو جزء من آية.
  Future<List<AyahSearchResult>> searchAyahs(String query) async {
    final String encoded = Uri.encodeComponent(query.trim());
    final Object? data =
        await _getData('/search/$encoded/all/quran-uthmani');
    if (data is! Map<String, dynamic>) {
      throw const ApiFailure(
        ApiFailureKind.badResponse,
        'رد غير متوقع من السيرفر في البحث.',
      );
    }
    final Object? matches = data['matches'];
    if (matches is! List) {
      return const <AyahSearchResult>[];
    }
    return matches
        .whereType<Map<String, dynamic>>()
        .map(AyahSearchResult.fromJson)
        .where((AyahSearchResult item) => item.surahNumber > 0)
        .toList(growable: false);
  }

  Future<Object?> _getData(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(path, queryParameters: query);
      final Map<String, dynamic>? body = response.data;
      if (body == null) {
        throw const ApiFailure(
          ApiFailureKind.badResponse,
          'السيرفر رجّع رد فاضي. جرّب تاني.',
        );
      }
      final int? code = body['code'] as int?;
      if (code != null && code != 200) {
        throw ApiFailure(
          ApiFailureKind.badResponse,
          'السيرفر رجّع كود $code. جرّب تاني.',
        );
      }
      return body['data'];
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    } on ApiFailure {
      rethrow;
    } catch (_) {
      throw const ApiFailure(
        ApiFailureKind.unknown,
        'حصل خطأ غير متوقع أثناء تحميل البيانات. جرّب تاني.',
      );
    }
  }
}

/// امتداد لخدمة الـAPI: تفسير آية من إصدار «الميسر».
extension TafsirApi on QuranApiService {
  Future<String> fetchTafsir({
    required int surahNumber,
    required int ayahNumber,
  }) async {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: QuranApiService.defaultBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
      ),
    );
    try {
      final Response<Map<String, dynamic>> response =
          await dio.get<Map<String, dynamic>>('/surah/$surahNumber/ar.muyassar');
      final Object? data = response.data?['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApiFailure(
          ApiFailureKind.badResponse,
          'التفسير مش متاح دلوقتي.',
        );
      }
      final Object? ayahs = data['ayahs'];
      if (ayahs is List) {
        for (final Object? item in ayahs) {
          if (item is Map<String, dynamic> &&
              item['numberInSurah'] == ayahNumber) {
            return (item['text'] as String? ?? '').replaceAll('\ufeff', '').trim();
          }
        }
      }
      throw const ApiFailure(
        ApiFailureKind.notFound,
        'مفيش تفسير للآية دي.',
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    } finally {
      dio.close();
    }
  }
}
