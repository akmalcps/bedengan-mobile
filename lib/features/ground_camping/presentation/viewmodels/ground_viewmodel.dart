import 'package:flutter/foundation.dart';

import '../../data/models/ground_model.dart';
import '../../data/repositories/ground_repository.dart';

class GroundViewModel extends ChangeNotifier {
  final GroundRepository _repository;

  GroundViewModel({GroundRepository? repository})
      : _repository = repository ?? GroundRepository();

  List<GroundModel> _allGrounds = [];
  String _searchQuery = '';
  GroundModel? _selectedGround;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isOfflineFallback = false;
  String? _errorMessage;

  List<GroundModel> get allGrounds => List.unmodifiable(_allGrounds);
  String get searchQuery => _searchQuery;
  GroundModel? get selectedGround => _selectedGround;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get isOfflineFallback => _isOfflineFallback;
  String? get errorMessage => _errorMessage;

  List<GroundModel> get grounds {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_allGrounds);

    return _allGrounds.where((g) {
      return g.name.toLowerCase().contains(query) ||
          g.id.toLowerCase().contains(query) ||
          g.description.toLowerCase().contains(query) ||
          g.terrainType.toLowerCase().contains(query) ||
          g.facility1.toLowerCase().contains(query) ||
          g.facility2.toLowerCase().contains(query) ||
          g.highlightBadgeText.toLowerCase().contains(query);
    }).toList();
  }

  Future<void> loadGrounds({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    final result = await _repository.fetchGrounds();
    _allGrounds = result.grounds;
    _isOfflineFallback = result.isOfflineFallback;
    _errorMessage = result.errorMessage;
    _hasLoaded = true;
    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    if (_searchQuery.isEmpty) return;
    _searchQuery = '';
    notifyListeners();
  }

  void selectGround(GroundModel? ground) {
    if (_selectedGround == ground) return;
    _selectedGround = ground;
    notifyListeners();
  }
}
