import 'package:flutter/foundation.dart';

import '../../data/models/katalog_models.dart';
import '../../data/repositories/katalog_repository.dart';

class KatalogViewModel extends ChangeNotifier {
  final KatalogRepository _repository;

  KatalogViewModel({KatalogRepository? repository})
      : _repository = repository ?? KatalogRepository();

  List<WarungModel> _warungs = [];
  List<RentalModel> _rentals = [];
  List<PhotographerModel> _photographers = [];

  int _selectedFilterIndex = 0;
  String _searchQuery = '';
  bool _isLoading = false;
  bool _hasLoaded = false;
  String? _errorMessage;

  List<WarungModel> get warungs => List.unmodifiable(_warungs);
  List<RentalModel> get rentals => List.unmodifiable(_rentals);
  List<PhotographerModel> get photographers => List.unmodifiable(_photographers);
  int get selectedFilterIndex => _selectedFilterIndex;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;

  List<WarungModel> get filteredWarungs {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_warungs);
    return _warungs.where((w) {
      return w.name.toLowerCase().contains(query) ||
          w.description.toLowerCase().contains(query) ||
          w.menus.any((m) => m.toLowerCase().contains(query));
    }).toList();
  }

  List<RentalModel> get filteredRentals {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_rentals);
    return _rentals.where((r) {
      return r.name.toLowerCase().contains(query) ||
          r.description.toLowerCase().contains(query) ||
          r.items.any(
            (i) =>
                i.name.toLowerCase().contains(query) ||
                i.price.toLowerCase().contains(query) ||
                i.unit.toLowerCase().contains(query),
          );
    }).toList();
  }

  List<PhotographerModel> get filteredPhotographers {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return List.unmodifiable(_photographers);
    return _photographers.where((p) {
      return p.username.toLowerCase().contains(query) ||
          p.title.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
    }).toList();
  }

  // 0: Semua, 1: Warung & Kuliner, 2: Fotografer Wedding, 3: Sewa Alat Camping
  bool get showWarung =>
      (_selectedFilterIndex == 0 || _selectedFilterIndex == 1) &&
      filteredWarungs.isNotEmpty;

  bool get showRental =>
      (_selectedFilterIndex == 0 || _selectedFilterIndex == 3) &&
      filteredRentals.isNotEmpty;

  bool get showPhotographer =>
      (_selectedFilterIndex == 0 || _selectedFilterIndex == 2) &&
      filteredPhotographers.isNotEmpty;

  bool get hasVisibleResults => showWarung || showRental || showPhotographer;

  Future<void> loadCatalogs({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bundle = await _repository.fetchApprovedCatalogs();
      _warungs = bundle.warungs;
      _rentals = bundle.rentals;
      _photographers = bundle.photographers;
      _hasLoaded = true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilterIndex(int index) {
    if (_selectedFilterIndex == index) return;
    _selectedFilterIndex = index;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<Map<String, dynamic>> registerVendor({
    required String category,
    required String name,
    required String applicantName,
    required String whatsapp,
    String? instagram,
    String? description,
    String? operatingHours,
    String? locationNote,
    String? priceText,
    List<String>? tags,
    String? imagePath,
    List<int>? imageBytes,
    String? imageName,
  }) {
    return _repository.applyVendor(
      category: category,
      name: name,
      applicantName: applicantName,
      whatsapp: whatsapp,
      instagram: instagram,
      description: description,
      operatingHours: operatingHours,
      locationNote: locationNote,
      priceText: priceText,
      tags: tags,
      imagePath: imagePath,
      imageBytes: imageBytes,
      imageName: imageName,
    );
  }
}
