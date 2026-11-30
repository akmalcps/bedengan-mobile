import 'package:flutter/foundation.dart';

import '../../data/models/rule_model.dart';
import '../../data/repositories/panduan_repository.dart';

class PanduanViewModel extends ChangeNotifier {
  final PanduanRepository _repository;

  late List<RuleModel> _rules;
  late List<EmergencyContactModel> _emergencyContacts;
  late PanduanContactInfo _contactInfo;
  String _evacuationMapUrl = '';

  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isOfflineFallback = false;
  String? _errorMessage;

  PanduanViewModel({PanduanRepository? repository})
      : _repository = repository ?? PanduanRepository() {
    final fallback = _repository.getFallbackPanduan();
    _rules = fallback.rules;
    _emergencyContacts = fallback.emergencyContacts;
    _contactInfo = fallback.contactInfo;
  }

  List<RuleModel> get rules => List.unmodifiable(_rules);
  List<EmergencyContactModel> get emergencyContacts =>
      List.unmodifiable(_emergencyContacts);
  PanduanContactInfo get contactInfo => _contactInfo;
  String get evacuationMapUrl => _evacuationMapUrl;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get isOfflineFallback => _isOfflineFallback;
  String? get errorMessage => _errorMessage;

  Future<void> loadPanduan({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    final result = await _repository.fetchPanduanData();
    _rules = result.rules;
    _emergencyContacts = result.emergencyContacts;
    _evacuationMapUrl = result.evacuationMapUrl;
    _contactInfo = result.contactInfo;
    _isOfflineFallback = result.isOfflineFallback;
    _errorMessage = result.errorMessage;
    _hasLoaded = true;
    _isLoading = false;
    notifyListeners();
  }
}
