import 'package:dio/dio.dart';

import '../models/api_failure.dart';
import '../models/prayer_times.dart';

/// مواقيت الصلاة من Aladhan API حسب المدينة.
class PrayerTimesService {
  PrayerTimesService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://api.aladhan.com/v1',
                connectTimeout: const Duration(seconds: 12),
                receiveTimeout: const Duration(seconds: 15),
                headers: <String, String>{'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  Future<PrayerTimes> fetchByCity({
    required String city,
    required String country,
    int method = 5,
  }) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.get<Map<String, dynamic>>(
        '/timingsByCity',
        queryParameters: <String, dynamic>{
          'city': city,
          'country': country,
          'method': method,
        },
      );
      final Map<String, dynamic>? body = response.data;
      final Object? data = body?['data'];
      if (body == null || data is! Map<String, dynamic>) {
        throw const ApiFailure(
          ApiFailureKind.badResponse,
          'رد غير متوقع من خدمة المواقيت.',
        );
      }
      final PrayerTimes times = PrayerTimes.fromAladhan(data, city: city);
      if (times.times.isEmpty) {
        throw const ApiFailure(
          ApiFailureKind.badResponse,
          'مفيش مواقيت متاحة للمدينة دي.',
        );
      }
      return times;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    } on ApiFailure {
      rethrow;
    } catch (_) {
      throw const ApiFailure(
        ApiFailureKind.unknown,
        'حصل خطأ غير متوقع في تحميل المواقيت.',
      );
    }
  }
}
