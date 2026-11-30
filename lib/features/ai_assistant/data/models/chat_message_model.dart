class ChatMessageModel {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? topic;
  final String? source;
  final bool piiMasked;
  final bool flaggedInjection;

  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.topic,
    this.source,
    this.piiMasked = false,
    this.flaggedInjection = false,
  });

  /// Mengonversi satu baris log riwayat backend (sanitized_prompt & ai_response)
  /// menjadi pasangan bubble chat (pesan pengguna diikuti balasan asisten AI).
  static List<ChatMessageModel> fromHistoryLogJson(Map<dynamic, dynamic> json) {
    final baseId = (json['id'] ?? DateTime.now().microsecondsSinceEpoch)
        .toString();
    final rawTime =
        (json['created_at'] ?? json['timestamp'] ?? '').toString().trim();
    final timestamp = DateTime.tryParse(rawTime) ?? DateTime.now();

    final topic = _parseNullableString(json['topic']);
    final source = _parseNullableString(json['source']);
    final piiMasked = _parseBool(json['pii_masked'] ?? json['piiMasked']);
    final flaggedInjection = _parseBool(
      json['flagged_injection'] ?? json['flaggedInjection'],
    );

    final List<ChatMessageModel> pair = [];

    final prompt =
        (json['sanitized_prompt'] ?? json['prompt'] ?? json['user_message'] ?? '')
            .toString()
            .trim();
    if (prompt.isNotEmpty) {
      pair.add(
        ChatMessageModel(
          id: '${baseId}_user',
          text: prompt,
          isUser: true,
          timestamp: timestamp,
          piiMasked: piiMasked,
          flaggedInjection: flaggedInjection,
        ),
      );
    }

    final aiReply =
        (json['ai_response'] ?? json['reply'] ?? json['response'] ?? '')
            .toString()
            .trim();
    if (aiReply.isNotEmpty) {
      pair.add(
        ChatMessageModel(
          id: '${baseId}_ai',
          text: aiReply,
          isUser: false,
          timestamp: timestamp,
          topic: topic,
          source: source,
          piiMasked: piiMasked,
          flaggedInjection: flaggedInjection,
        ),
      );
    }

    // Fallback defensif bila format log sudah berupa satu pesan tunggal
    if (pair.isEmpty) {
      final text = (json['text'] ?? json['message'] ?? '').toString().trim();
      if (text.isNotEmpty) {
        final role = (json['role'] ?? '').toString().toLowerCase();
        final isUser = json['is_user'] == true ||
            json['isUser'] == true ||
            role == 'user';
        pair.add(
          ChatMessageModel(
            id: baseId,
            text: text,
            isUser: isUser,
            timestamp: timestamp,
            topic: topic,
            source: source,
            piiMasked: piiMasked,
            flaggedInjection: flaggedInjection,
          ),
        );
      }
    }

    return pair;
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final trimmed = value.toString().trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.trim().toLowerCase();
      return lower == 'true' || lower == '1';
    }
    return false;
  }
}

class AiChatReply {
  final String reply;
  final String? topic;
  final String? source;
  final bool piiMasked;
  final bool flaggedInjection;

  const AiChatReply({
    required this.reply,
    this.topic,
    this.source,
    this.piiMasked = false,
    this.flaggedInjection = false,
  });
}
