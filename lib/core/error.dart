// Copyright 2026 ariefsetyonugroho
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     https://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'package:dio/dio.dart';

class AppErrorMessage {
  static const defaultMessage =
      'Terjadi kendala saat memproses permintaan. Silakan coba lagi.';
  static const connectionMessage =
      'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
  static const timeoutMessage =
      'Koneksi terlalu lama. Periksa internet lalu coba lagi.';

  static String from(Object error, {String fallback = defaultMessage}) {
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null) return _fromStatusCode(statusCode, fallback);

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return timeoutMessage;
        case DioExceptionType.connectionError:
          return connectionMessage;
        case DioExceptionType.badCertificate:
          return 'Koneksi ke server tidak aman. Silakan coba lagi nanti.';
        case DioExceptionType.cancel:
          return 'Permintaan dibatalkan.';
        case DioExceptionType.badResponse:
        case DioExceptionType.unknown:
          break;
      }

      final cause = '${error.error ?? ''} ${error.message ?? ''}'.toLowerCase();
      if (_isConnectionFailure(cause)) return connectionMessage;
      if (cause.contains('timed out') || cause.contains('timeout')) {
        return timeoutMessage;
      }
      return fallback;
    }
    if (error is FormatException ||
        error is StateError ||
        error is TypeError ||
        error is ArgumentError ||
        error is UnsupportedError) {
      return fallback;
    }

    final rawMessage = error.toString().trim();
    final statusCodeMatch = RegExp(
      r'(?:status(?:\s+code)?)\s*:?\s*(\d{3})',
      caseSensitive: false,
    ).firstMatch(rawMessage);
    final statusCode = int.tryParse(statusCodeMatch?.group(1) ?? '');
    if (statusCode != null) return _fromStatusCode(statusCode, fallback);

    final message = rawMessage
        .replaceFirst(
          RegExp(
            r'^(?:(?:Exception|StateError|ArgumentError|UnsupportedError|DioException|SocketException|FormatException):\s*)+',
            caseSensitive: false,
          ),
          '',
        )
        .trim();
    final normalizedMessage = message.toLowerCase();
    if (_isConnectionFailure(normalizedMessage)) return connectionMessage;
    if (normalizedMessage.contains('timed out') ||
        normalizedMessage.contains('timeout')) {
      return timeoutMessage;
    }
    if (_isTechnicalMessage(normalizedMessage) ||
        message.isEmpty ||
        normalizedMessage == 'null' ||
        normalizedMessage == 'undefined' ||
        normalizedMessage == '[object object]') {
      return fallback;
    }

    return message;
  }

  static String _fromStatusCode(int statusCode, String fallback) {
    return switch (statusCode) {
      400 ||
      422 => 'Data yang dikirim belum valid. Periksa kembali isian Anda.',
      401 => 'Autentikasi gagal. Periksa akun Anda atau masuk kembali.',
      403 => 'Anda tidak memiliki izin untuk melakukan tindakan ini.',
      404 => 'Data yang diminta tidak ditemukan.',
      408 || 504 => timeoutMessage,
      409 => 'Permintaan tidak dapat diproses karena terjadi perubahan data.',
      429 =>
        'Terlalu banyak permintaan. Silakan tunggu sebentar lalu coba lagi.',
      >= 500 => 'Server sedang mengalami gangguan. Silakan coba lagi nanti.',
      _ => fallback,
    };
  }

  static bool _isConnectionFailure(String message) {
    return message.contains('failed host lookup') ||
        message.contains('socketexception') ||
        message.contains('connection error') ||
        message.contains('connection refused') ||
        message.contains('connection reset') ||
        message.contains('failed to connect') ||
        message.contains('unable to connect') ||
        message.contains('network is unreachable') ||
        message.contains('no internet') ||
        message.contains('no address associated with hostname');
  }

  static bool _isTechnicalMessage(String message) {
    return message.startsWith('dioexception') ||
        message.startsWith('socketexception') ||
        message.startsWith('httpexception') ||
        message.startsWith('platformexception') ||
        message.startsWith('missingpluginexception') ||
        message.startsWith('handshakeexception') ||
        message.startsWith('lateinitializationerror') ||
        message.startsWith('formatexception') ||
        message.startsWith('typeerror') ||
        message.startsWith('nosuchmethoderror') ||
        message.startsWith('rangeerror') ||
        message.startsWith('filesystemexception') ||
        message.startsWith('bad state:') ||
        message.startsWith('null check operator used') ||
        message.startsWith('type ') ||
        message.startsWith('invalid argument(s):') ||
        message.startsWith('{') ||
        message.startsWith('[') ||
        message.startsWith('<!doctype') ||
        message.startsWith('<html') ||
        message.startsWith('server error') ||
        message.contains('internal server error') ||
        message.contains('stack trace') ||
        message.contains('failed to fetch') ||
        message.contains('handshakeexception') ||
        message.contains('errno ');
  }
}
