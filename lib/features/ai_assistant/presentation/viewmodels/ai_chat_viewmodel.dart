import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/chat_message_model.dart';
import '../../data/repositories/ai_chat_repository.dart';

class AiChatViewModel extends ChangeNotifier {
  static const int maxMessageLength = 500;
  static const String _sessionPrefsKey = 'bedengan_ai_session_id';

  final AiChatRepository _repository;

  AiChatViewModel({AiChatRepository? repository})
      : _repository = repository ?? AiChatRepository();

  final List<String> quickPrompts = const [
    'Spot dekat sungai?',
    'Sewa tenda & matras?',
    'Warung yang buka malam?',
    'Akses mobil & parkir?',
  ];

  late List<ChatMessageModel> _messages = [_createWelcomeMessage()];
  String _sessionId = '';
  bool _isInitialized = false;
  bool _isLoadingHistory = false;
  bool _isSending = false;
  String? _errorMessage;

  List<ChatMessageModel> get messages => List.unmodifiable(_messages);
  String get sessionId => _sessionId;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  ChatMessageModel _createWelcomeMessage() {
    return ChatMessageModel(
      id: 'welcome_ai',
      text:
          'Halo Camper! Saya asisten AI Bedengan Xplore. Tanyakan apa saja tentang zona ground camping, sewa alat, warung lokal, tata tertib, atau rute lokasi.',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }

  String _generateSessionId() {
    final randomPart = Random().nextInt(900000) + 100000;
    return 'bedengan_${DateTime.now().millisecondsSinceEpoch}_$randomPart';
  }

  Future<void> initSession() async {
    if (_isInitialized) return;
    _isInitialized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString(_sessionPrefsKey)?.trim() ?? '';
      if (savedId.isNotEmpty) {
        _sessionId = savedId;
      } else {
        _sessionId = _generateSessionId();
        await prefs.setString(_sessionPrefsKey, _sessionId);
      }
    } catch (_) {
      _sessionId = _generateSessionId();
    }

    await _loadHistory();
  }

  Future<void> _loadHistory() async {
    if (_sessionId.isEmpty) return;

    _isLoadingHistory = true;
    notifyListeners();

    try {
      final history = await _repository.fetchHistory(_sessionId);
      if (history.isNotEmpty) {
        _messages = [_createWelcomeMessage(), ...history];
      }
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  Future<bool> sendMessage(String rawText) async {
    if (_isSending) return false;

    final text = rawText.trim();
    if (text.isEmpty) {
      _errorMessage = 'Pesan tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    if (text.length > maxMessageLength) {
      _errorMessage = 'Pesan maksimal $maxMessageLength karakter.';
      notifyListeners();
      return false;
    }

    if (_sessionId.isEmpty) {
      await initSession();
    }

    _errorMessage = null;
    _messages = [
      ..._messages,
      ChatMessageModel(
        id: 'user_${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ),
    ];
    _isSending = true;
    notifyListeners();

    try {
      final result = await _repository.sendMessage(
        message: text,
        sessionId: _sessionId,
      );

      _messages = [
        ..._messages,
        ChatMessageModel(
          id: 'ai_${DateTime.now().microsecondsSinceEpoch}',
          text: result.reply,
          isUser: false,
          timestamp: DateTime.now(),
          topic: result.topic,
          source: result.source,
          piiMasked: result.piiMasked,
          flaggedInjection: result.flaggedInjection,
        ),
      ];
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  Future<void> startNewSession() async {
    if (_isSending) return;

    _sessionId = _generateSessionId();
    _messages = [_createWelcomeMessage()];
    _errorMessage = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_sessionPrefsKey, _sessionId);
    } catch (_) {
      // Tetap lanjut dengan session ID di memori bila storage lokal gagal
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
