import 'package:flutter/foundation.dart';

import '../../data/repositories/home_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final HomeRepository _repository;

  late final List<HomeCarouselItem> _carouselItems;
  late final List<VisitorReviewItem> _visitorReviews;
  late final HomeLocationInfo _locationInfo;
  late final String _aboutDescription;

  int _currentCarouselIndex = 0;

  HomeViewModel({HomeRepository? repository})
      : _repository = repository ?? HomeRepository() {
    _carouselItems = _repository.getCarouselItems();
    _visitorReviews = _repository.getVisitorReviews();
    _locationInfo = _repository.getLocationInfo();
    _aboutDescription = _repository.getAboutDescription();
  }

  List<HomeCarouselItem> get carouselItems => List.unmodifiable(_carouselItems);
  List<VisitorReviewItem> get visitorReviews =>
      List.unmodifiable(_visitorReviews);
  HomeLocationInfo get locationInfo => _locationInfo;
  String get aboutDescription => _aboutDescription;
  int get currentCarouselIndex => _currentCarouselIndex;

  void setCarouselIndex(int index) {
    if (_currentCarouselIndex == index) return;
    _currentCarouselIndex = index;
    notifyListeners();
  }
}
