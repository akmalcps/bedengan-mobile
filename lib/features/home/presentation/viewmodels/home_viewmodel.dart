import 'package:flutter/foundation.dart';

import '../../data/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _repository;

  late List<HomeCarouselItem> _carouselItems;
  late List<VisitorReviewItem> _visitorReviews;
  late HomeLocationInfo _locationInfo;
  late HomeFeesInfo _feesInfo;
  late String _aboutDescription;
  String _overallMapUrl = '';
  late GoogleMapsRatingInfo _googleMapsRating;

  int _currentCarouselIndex = 0;
  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isOfflineFallback = false;
  String? _errorMessage;

  HomeViewModel({HomeRepository? repository})
      : _repository = repository ?? HomeRepository() {
    final fallback = _repository.getFallbackHomeData();
    _carouselItems = fallback.carouselItems;
    _visitorReviews = fallback.reviews;
    _locationInfo = fallback.locationInfo;
    _feesInfo = fallback.feesInfo;
    _aboutDescription = fallback.aboutDescription;
    _googleMapsRating = fallback.googleMapsRating;
  }

  List<HomeCarouselItem> get carouselItems => List.unmodifiable(_carouselItems);
  List<VisitorReviewItem> get visitorReviews =>
      List.unmodifiable(_visitorReviews);
  HomeLocationInfo get locationInfo => _locationInfo;
  HomeFeesInfo get feesInfo => _feesInfo;
  String get aboutDescription => _aboutDescription;
  String get overallMapUrl => _overallMapUrl;
  GoogleMapsRatingInfo get googleMapsRating => _googleMapsRating;
  int get currentCarouselIndex => _currentCarouselIndex;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get isOfflineFallback => _isOfflineFallback;
  String? get errorMessage => _errorMessage;

  double get averageRating {
    if (_visitorReviews.isEmpty) return 4.9;
    final total = _visitorReviews.fold<int>(0, (sum, r) => sum + r.rating);
    return total / _visitorReviews.length;
  }

  Future<void> loadHomeData({bool forceRefresh = false}) async {
    if (_isLoading) return;
    if (_hasLoaded && !forceRefresh) return;

    _isLoading = true;
    notifyListeners();

    final result = await _repository.fetchHomeData();
    _aboutDescription = result.aboutDescription;
    _locationInfo = result.locationInfo;
    _feesInfo = result.feesInfo;
    _visitorReviews = result.reviews;
    _carouselItems = result.carouselItems;
    _overallMapUrl = result.overallMapUrl;
    _googleMapsRating = result.googleMapsRating;
    _isOfflineFallback = result.isOfflineFallback;
    _errorMessage = result.errorMessage;
    _hasLoaded = true;
    _isLoading = false;
    notifyListeners();
  }

  void setCarouselIndex(int index) {
    if (_currentCarouselIndex == index) return;
    _currentCarouselIndex = index;
    notifyListeners();
  }
}
