import 'package:flutter/material.dart';

class HomeCarouselItem {
  final String label;
  final String imageUrl;
  final Color fallbackColor;

  const HomeCarouselItem({
    required this.label,
    required this.imageUrl,
    required this.fallbackColor,
  });
}

class VisitorReviewItem {
  final String initials;
  final Color avatarBg;
  final String name;
  final String role;
  final int rating;
  final String quote;
  final String zone;
  final String time;

  const VisitorReviewItem({
    required this.initials,
    required this.avatarBg,
    required this.name,
    required this.role,
    required this.rating,
    required this.quote,
    required this.zone,
    required this.time,
  });

  static const List<Color> _palette = [
    Color(0xFFC7E8D2),
    Color(0xFFE2F0CB),
    Color(0xFFD6EAE2),
    Color(0xFFD9EBD4),
  ];

  factory VisitorReviewItem.fromJson(
    Map<dynamic, dynamic> json, {
    int index = 0,
  }) {
    final rawName =
        (json['visitor_name'] ?? json['reviewer_name'] ?? json['name'] ?? '')
            .toString()
            .trim();
    final name = rawName.isNotEmpty ? rawName : 'Pengunjung Bedengan';
    final parts = name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    String initials = 'PB';
    if (parts.length >= 2) {
      initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.length == 1 && parts[0].length >= 2) {
      initials = parts[0].substring(0, 2).toUpperCase();
    } else if (parts.length == 1) {
      initials = parts[0][0].toUpperCase();
    }

    final rawRating = json['rating'];
    final parsedRating = rawRating is num
        ? rawRating.toInt()
        : (int.tryParse(rawRating?.toString() ?? '') ?? 5);
    final rating = parsedRating.clamp(1, 5);

    final rawComment = (json['comment'] ?? json['quote'] ?? '').toString().trim();
    final quote = rawComment.startsWith('“') ? rawComment : '“$rawComment”';
    final visitDate =
        (json['visit_date'] ?? json['time'] ?? 'Baru saja').toString().trim();
    final role = (json['role'] ?? 'Pengunjung Bedengan').toString().trim();
    final zone =
        (json['zone'] ?? 'Bumi Perkemahan Bedengan').toString().trim();

    return VisitorReviewItem(
      initials: initials,
      avatarBg: _palette[index % _palette.length],
      name: name,
      role: role.isNotEmpty ? role : 'Pengunjung Bedengan',
      rating: rating,
      quote: quote,
      zone: zone.isNotEmpty ? zone : 'Bumi Perkemahan Bedengan',
      time: visitDate.isNotEmpty ? visitDate : 'Baru saja',
    );
  }
}

class HomeLocationInfo {
  final double latitude;
  final double longitude;
  final String areaName;
  final String address;
  final String accessibilityNote;

  const HomeLocationInfo({
    required this.latitude,
    required this.longitude,
    required this.areaName,
    required this.address,
    required this.accessibilityNote,
  });
}

class HomeFeesInfo {
  final String campingFee;
  final String parkFee;

  const HomeFeesInfo({
    required this.campingFee,
    required this.parkFee,
  });
}

class GoogleMapsRatingInfo {
  static const double defaultRating = 4.6;
  static const int defaultTotalReviews = 6800;
  static const String defaultPlaceUrl =
      'https://www.google.com/maps/search/?api=1&query=Bumi+Perkemahan+Bedengan+Malang';

  final double rating;
  final int totalReviews;
  final String placeUrl;

  const GoogleMapsRatingInfo({
    this.rating = defaultRating,
    this.totalReviews = defaultTotalReviews,
    this.placeUrl = defaultPlaceUrl,
  });

  factory GoogleMapsRatingInfo.fromConfigs(Map<dynamic, dynamic>? configs) {
    if (configs == null) {
      return const GoogleMapsRatingInfo();
    }

    final rawRating = configs['gmaps_rating'];
    double? parsedRating;
    if (rawRating is num) {
      parsedRating = rawRating.toDouble();
    } else if (rawRating != null) {
      final normalized = rawRating.toString().trim().replaceAll(',', '.');
      parsedRating = double.tryParse(normalized);
    }
    final safeRating =
        (parsedRating != null && parsedRating > 0 && parsedRating <= 5.0)
            ? parsedRating
            : defaultRating;

    final rawTotal = configs['gmaps_total_reviews'];
    int? parsedTotal;
    if (rawTotal is num) {
      parsedTotal = rawTotal.toInt();
    } else if (rawTotal != null) {
      final digitsOnly = rawTotal.toString().replaceAll(RegExp(r'[^0-9]'), '');
      if (digitsOnly.isNotEmpty) {
        parsedTotal = int.tryParse(digitsOnly);
      }
    }
    final safeTotal =
        (parsedTotal != null && parsedTotal > 0) ? parsedTotal : defaultTotalReviews;

    final rawUrl = (configs['gmaps_place_url'] ?? '').toString().trim();
    final safeUrl = (rawUrl.isNotEmpty &&
            (rawUrl.startsWith('http://') || rawUrl.startsWith('https://')))
        ? rawUrl
        : defaultPlaceUrl;

    return GoogleMapsRatingInfo(
      rating: safeRating,
      totalReviews: safeTotal,
      placeUrl: safeUrl,
    );
  }

  String get formattedRating => rating.toStringAsFixed(1);

  String get formattedTotalReviews => formatIndonesianThousands(totalReviews);

  static String formatIndonesianThousands(int value) {
    return value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]}.',
        );
  }
}

class HomeDataResult {
  final String aboutDescription;
  final HomeLocationInfo locationInfo;
  final HomeFeesInfo feesInfo;
  final List<VisitorReviewItem> reviews;
  final List<HomeCarouselItem> carouselItems;
  final String overallMapUrl;
  final GoogleMapsRatingInfo googleMapsRating;
  final bool isOfflineFallback;
  final String? errorMessage;

  const HomeDataResult({
    required this.aboutDescription,
    required this.locationInfo,
    required this.feesInfo,
    required this.reviews,
    required this.carouselItems,
    this.overallMapUrl = '',
    this.googleMapsRating = const GoogleMapsRatingInfo(),
    this.isOfflineFallback = false,
    this.errorMessage,
  });
}
