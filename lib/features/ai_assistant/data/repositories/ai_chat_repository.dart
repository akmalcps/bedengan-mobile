import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/constants/api_config.dart';
import '../models/chat_message_model.dart';

class AiChatRepository {
  final http.Client _client;

  AiChatRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<AiChatReply> sendMessage({
    required String message,
    required String sessionId,
  }) async {
    try {
      final uri = Uri.parse(ApiConfig.chatEndpoint);
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'message': message,
              'session_id': sessionId,
            }),
          )
          .timeout(const Duration(seconds: 25));

      final Map<String, dynamic> decoded = _safeDecodeObject(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic rawData = decoded['data'];
        final Map<String, dynamic> payload =
            rawData is Map<String, dynamic> ? rawData : decoded;

        final replyText = (payload['reply'] ??
                payload['response'] ??
                payload['ai_response'] ??
                payload['answer'] ??
                decoded['reply'] ??
                decoded['response'] ??
                '')
            .toString()
            .trim();

        if (replyText.isEmpty) {
          throw Exception(
            'Asisten AI tidak mengembalikan jawaban. Silakan coba lagi.',
          );
        }

        final topic = _nullableText(payload['topic'] ?? decoded['topic']);
        final source = _nullableText(payload['source'] ?? decoded['source']);
        final piiMasked = _toBool(
          payload['pii_masked'] ??
              payload['piiMasked'] ??
              decoded['pii_masked'],
        );
        final flaggedInjection = _toBool(
          payload['flagged_injection'] ??
              payload['flaggedInjection'] ??
              decoded['flagged_injection'],
        );

        return AiChatReply(
          reply: replyText,
          topic: topic,
          source: source,
          piiMasked: piiMasked,
          flaggedInjection: flaggedInjection,
        );
      }

      if (response.statusCode == 429) {
        final backendMsg = _nullableText(decoded['message'] ?? decoded['error']);
        throw Exception(
          backendMsg ??
              'Permintaan terlalu cepat (batas frekuensi tercapai). Tunggu sebentar lalu coba lagi.',
        );
      }

      if (response.statusCode == 400) {
        final backendMsg = _nullableText(decoded['message'] ?? decoded['error']);
        throw Exception(
          backendMsg ??
              'Pertanyaan tidak dapat diproses. Pastikan pesan jelas dan sesuai ketentuan.',
        );
      }

      final errMsg = _nullableText(decoded['message'] ?? decoded['error']);
      throw Exception(
        errMsg ??
            'Server asisten AI sedang bermasalah (HTTP ${response.statusCode}). Coba lagi beberapa saat lagi.',
      );
    } on TimeoutException {
      throw Exception(
        'Waktu tunggu respons asisten AI habis. Periksa koneksi internet Anda lalu coba lagi.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server Bedengan Xplore. Pastikan koneksi internet aktif.',
      );
    } on http.ClientException {
      throw Exception(
        'Gangguan koneksi ke server asisten AI. Pastikan jaringan dan server backend aktif.',
      );
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Terjadi kesalahan tak terduga: $e');
    }
  }

  Future<List<ChatMessageModel>> fetchHistory(String sessionId) async {
    if (sessionId.trim().isEmpty) return [];

    try {
      final uri = Uri.parse(ApiConfig.chatHistoryEndpoint(sessionId));
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return [];

      final decoded = jsonDecode(response.body);
      List<dynamic> rawLogs = [];

      if (decoded is List) {
        rawLogs = decoded;
      } else if (decoded is Map) {
        final data = decoded['data'];
        if (data is List) {
          rawLogs = data;
        } else if (data is Map) {
          final nested = data['history'] ?? data['logs'] ?? data['messages'];
          if (nested is List) {
            rawLogs = nested;
          }
        }
      }

      final List<ChatMessageModel> messages = [];
      for (final log in rawLogs) {
        if (log is Map) {
          messages.addAll(ChatMessageModel.fromHistoryLogJson(log));
        }
      }
      return messages;
    } catch (_) {
      // Gagal memuat riwayat ditangani defensif agar pengguna tetap bisa memulai chat baru
      return [];
    }
  }

  Map<String, dynamic> _safeDecodeObject(String body) {
    if (body.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v));
      }
    } catch (_) {
      // Abaikan body non-JSON
    }
    return {};
  }

  String? _nullableText(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  bool _toBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      return lower == 'true' || lower == '1';
    }
    return false;
  }
}
