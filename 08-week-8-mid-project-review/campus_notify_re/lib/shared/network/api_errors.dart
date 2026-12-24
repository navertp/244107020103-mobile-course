import 'package:dio/dio.dart';

import '../../core/failures.dart';

const _kMsgUnauthorized = 'Sesi kamu telah berakhir. Silakan masuk kembali.';
const _kMsgForbidden = 'Kamu tidak memiliki akses ke fitur ini.';
const _kMsgNotFound = 'Data yang diminta tidak ditemukan.';
const _kMsgUnprocessable =
    'Data yang dikirim tidak valid. Periksa kembali isian kamu.';
const _kMsgServer = 'Terjadi kesalahan pada server. Coba beberapa saat lagi.';
const _kMsgTimeout =
    'Koneksi terlalu lama. Periksa jaringan kamu dan coba lagi.';
const _kMsgOffline =
    'Tidak ada koneksi internet. Periksa pengaturan jaringan kamu.';
const _kMsgUnknown = 'Terjadi kesalahan. Coba lagi atau hubungi tim kami.';

/// Ubah [DioException] menjadi pesan singkat, ramah pengguna.
String friendlyMessage(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return _kMsgTimeout;

    case DioExceptionType.connectionError:
      return _kMsgOffline;

    case DioExceptionType.badResponse:
      return _statusMessage(e.response?.statusCode);

    case DioExceptionType.cancel:
      return _kMsgUnknown;

    case DioExceptionType.badCertificate:
      return 'Sertifikat keamanan tidak valid. Hubungi tim kami.';

    case DioExceptionType.unknown:
    default:
      return _kMsgUnknown;
  }
}

/// Ubah [DioException] menjadi [Failure] yang aman sampai ke UI.
Failure failureFromDio(DioException e) => NetworkFailure(friendlyMessage(e));

String _statusMessage(int? code) {
  switch (code) {
    case 401:
      return _kMsgUnauthorized;
    case 403:
      return _kMsgForbidden;
    case 404:
      return _kMsgNotFound;
    case 422:
      return _kMsgUnprocessable;
    default:
      if (code != null && code >= 500) return _kMsgServer;
      return _kMsgUnknown;
  }
}
