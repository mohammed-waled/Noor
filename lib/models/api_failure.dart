import 'package:dio/dio.dart';

/// نوع المشكلة اللي حصلت أثناء النداء.
enum ApiFailureKind {
  network,
  timeout,
  server,
  notFound,
  badResponse,
  cancelled,
  unknown,
}

/// خطأ التطبيق الموحّد: رسالة عربية واضحة للمستخدم بدل تفاصيل Dio.
class ApiFailure implements Exception {
  const ApiFailure(this.kind, this.message);

  final ApiFailureKind kind;
  final String message;

  factory ApiFailure.fromDio(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiFailure(
          ApiFailureKind.timeout,
          'الاتصال بطيء والرد اتأخر. جرّب تاني بعد شوية.',
        );
      case DioExceptionType.connectionError:
        return const ApiFailure(
          ApiFailureKind.network,
          'مفيش اتصال بالإنترنت. اتأكد من الشبكة وجرّب تاني.',
        );
      case DioExceptionType.badCertificate:
        return const ApiFailure(
          ApiFailureKind.network,
          'مشكلة في شهادة الأمان للاتصال. جرّب شبكة تانية.',
        );
      case DioExceptionType.cancel:
        return const ApiFailure(
          ApiFailureKind.cancelled,
          'الطلب اتلغى قبل ما يخلص.',
        );
      case DioExceptionType.badResponse:
        final int? status = error.response?.statusCode;
        if (status == 404) {
          return const ApiFailure(
            ApiFailureKind.notFound,
            'المحتوى المطلوب مش موجود على السيرفر.',
          );
        }
        if (status != null && status >= 500) {
          return const ApiFailure(
            ApiFailureKind.server,
            'السيرفر واقع دلوقتي. جرّب بعد شوية.',
          );
        }
        return ApiFailure(
          ApiFailureKind.badResponse,
          'السيرفر رجّع رد مش متوقع (${status ?? 'بدون كود'}).',
        );
      default:
        return const ApiFailure(
          ApiFailureKind.unknown,
          'حصل خطأ غير متوقع أثناء تحميل البيانات. جرّب تاني.',
        );
    }
  }

  @override
  String toString() => message;
}
