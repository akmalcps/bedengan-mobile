import 'package:flutter/foundation.dart';

import '../../data/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  static const int maxReviewerNameLength = 80;
  static const int maxCommentLength = 500;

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
  bool _isSubmittingReview = false;
  String? _errorMessage;
  String? _reviewErrorMessage;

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
  bool get isSubmittingReview => _isSubmittingReview;
  String? get errorMessage => _errorMessage;
  String? get reviewErrorMessage => _reviewErrorMessage;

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

  Future<bool> submitReview({
    required String reviewerName,
    required int rating,
    required String comment,
  }) async {
    if (_isSubmittingReview) return false;

    final cleanName = reviewerName.trim();
    final cleanComment = comment.trim();

    if (cleanName.isEmpty) {
      _reviewErrorMessage = 'Nama pengunjung wajib diisi.';
      notifyListeners();
      return false;
    }
    if (cleanName.length > maxReviewerNameLength) {
      _reviewErrorMessage =
          'Nama pengunjung maksimal $maxReviewerNameLength karakter.';
      notifyListeners();
      return false;
    }
    if (rating < 1 || rating > 5) {
      _reviewErrorMessage = 'Pilih rating bintang antara 1 sampai 5.';
      notifyListeners();
      return false;
    }
    if (cleanComment.isEmpty) {
      _reviewErrorMessage = 'Komentar ulasan wajib diisi.';
      notifyListeners();
      return false;
    }
    if (cleanComment.length > maxCommentLength) {
      _reviewErrorMessage =
          'Komentar ulasan maksimal $maxCommentLength karakter.';
      notifyListeners();
      return false;
    }

    _isSubmittingReview = true;
    _reviewErrorMessage = null;
    notifyListeners();

    try {
      await _repository.submitReview(
        reviewerName: cleanName,
        rating: rating,
        comment: cleanComment,
      );
      _isSubmittingReview = false;
      notifyListeners();
      await loadHomeData(forceRefresh: true);
      return true;
    } catch (e) {
      _reviewErrorMessage = e.toString().replaceFirst('Exception: ', '');
      _isSubmittingReview = false;
      notifyListeners();
      return false;
    }
  }
}
