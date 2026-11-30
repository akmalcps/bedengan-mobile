import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../../core/constants/api_config.dart';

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
    final role =
        (json['role'] ?? 'Pengunjung Bedengan').toString().trim();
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

class HomeDataResult {
  final String aboutDescription;
  final HomeLocationInfo locationInfo;
  final HomeFeesInfo feesInfo;
  final List<VisitorReviewItem> reviews;
  final List<HomeCarouselItem> carouselItems;
  final String overallMapUrl;
  final bool isOfflineFallback;
  final String? errorMessage;

  const HomeDataResult({
    required this.aboutDescription,
    required this.locationInfo,
    required this.feesInfo,
    required this.reviews,
    required this.carouselItems,
    this.overallMapUrl = '',
    this.isOfflineFallback = false,
    this.errorMessage,
  });
}

class HomeRepository {
  final http.Client _client;

  HomeRepository({http.Client? client}) : _client = client ?? http.Client();

  List<HomeCarouselItem> getCarouselItems() {
    return const [
      HomeCarouselItem(
        label: 'Aliran Sungai',
        imageUrl:
            'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?q=80&w=800&auto=format&fit=crop',
        fallbackColor: Color(0xFF3E5B42),
      ),
      HomeCarouselItem(
        label: 'Hutan Pinus Asri',
        imageUrl:
            'https://images.unsplash.com/photo-1473448912268-2022ce9509d8?q=80&w=800&auto=format&fit=crop',
        fallbackColor: Color(0xFF2E4B33),
      ),
      HomeCarouselItem(
        label: 'Camping Malam Hari',
        imageUrl:
            'https://images.unsplash.com/photo-1510312305653-8ed496efae75?q=80&w=800&auto=format&fit=crop',
        fallbackColor: Color(0xFF1D3524),
      ),
    ];
  }

  List<VisitorReviewItem> getFallbackReviews() {
    return const [
      VisitorReviewItem(
        initials: 'RM',
        avatarBg: Color(0xFFC7E8D2),
        name: 'Rian & Maya',
        role: 'Keluarga • Surabaya',
        rating: 5,
        quote:
            '“Suasana aliran sungainya sangat jernih dan ramah anak. Udaranya sejuk khas pinus”',
        zone: 'Zona B (Tepi Sungai)',
        time: '2 hari lalu',
      ),
      VisitorReviewItem(
        initials: 'DP',
        avatarBg: Color(0xFFE2F0CB),
        name: 'Dimas P.',
        role: 'Solo Camper • Malang',
        rating: 5,
        quote:
            '“Spot Ground F tenang banget buat yang suka ketenangan. Tidur super nyenyak tiap akhir pekan.”',
        zone: 'Zona F (Hutan Pinus)',
        time: '5 hari lalu',
      ),
      VisitorReviewItem(
        initials: 'AS',
        avatarBg: Color(0xFFD6EAE2),
        name: 'Anisa S.',
        role: 'Komunitas • Sidoarjo',
        rating: 5,
        quote:
            '“Fasilitas toilet bersih, sumber air melimpah. Sangat rekomendasi buat acara camping bareng tim.”',
        zone: 'Zona A (Dekat Pos)',
        time: '1 minggu lalu',
      ),
    ];
  }

  HomeLocationInfo getFallbackLocationInfo() {
    return const HomeLocationInfo(
      latitude: -7.9572,
      longitude: 112.5298,
      areaName: 'Dau, Selorejo, Malang',
      address: 'Jl. Raya Selorejo, Dusun Selokerto, Dau, Kabupaten Malang',
      accessibilityNote:
          '± 45 menit dari Pusat Kota Malang (Akses Mobil & Motor Aman)',
    );
  }

  HomeFeesInfo getFallbackFeesInfo() {
    return const HomeFeesInfo(
      campingFee: 'Rp 25.000 / orang / malam',
      parkFee: 'Motor: Rp 5.000 | Mobil: Rp 10.000',
    );
  }

  String getFallbackAboutDescription() {
    return 'Bumi Perkemahan Bedengan adalah destinasi wisata alam dan camping ground favorit di lereng Gunung Kawi, Dau, Malang. Dikelilingi hutan pinus yang asri, udara pegunungan yang sejuk, serta aliran sungai jernih berbatu alami, Bedengan menjadi tempat sempurna untuk melepas penat, berkemah bersama keluarga, dan menikmati keindahan alam terbuka.';
  }

  HomeDataResult getFallbackHomeData({String? errorMessage}) {
    return HomeDataResult(
      aboutDescription: getFallbackAboutDescription(),
      locationInfo: getFallbackLocationInfo(),
      feesInfo: getFallbackFeesInfo(),
      reviews: getFallbackReviews(),
      carouselItems: getCarouselItems(),
      isOfflineFallback: true,
      errorMessage: errorMessage,
    );
  }

  Future<HomeDataResult> fetchHomeData() async {
    try {
      final uri = Uri.parse(ApiConfig.homeEndpoint);
      final response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return getFallbackHomeData(
          errorMessage: 'Gagal memuat data beranda (HTTP ${response.statusCode}).',
        );
      }

      final decoded = jsonDecode(response.body);
      final dynamic rawData = decoded is Map ? decoded['data'] : null;
      if (rawData is! Map) {
        return getFallbackHomeData();
      }

      final about = (rawData['about_bedengan'] ?? '').toString().trim();
      final rawLocation = rawData['location'];
      final fallbackLoc = getFallbackLocationInfo();
      final locationInfo = rawLocation is Map
          ? HomeLocationInfo(
              latitude: _parseDouble(rawLocation['latitude']) ??
                  fallbackLoc.latitude,
              longitude: _parseDouble(rawLocation['longitude']) ??
                  fallbackLoc.longitude,
              areaName: fallbackLoc.areaName,
              address: (rawLocation['address'] ?? '').toString().trim().isNotEmpty
                  ? rawLocation['address'].toString().trim()
                  : fallbackLoc.address,
              accessibilityNote: fallbackLoc.accessibilityNote,
            )
          : fallbackLoc;

      final rawFees = rawData['fees'];
      final fallbackFees = getFallbackFeesInfo();
      final feesInfo = rawFees is Map
          ? HomeFeesInfo(
              campingFee:
                  (rawFees['camping_fee'] ?? '').toString().trim().isNotEmpty
                      ? rawFees['camping_fee'].toString().trim()
                      : fallbackFees.campingFee,
              parkFee: (rawFees['park_fee'] ?? '').toString().trim().isNotEmpty
                  ? rawFees['park_fee'].toString().trim()
                  : fallbackFees.parkFee,
            )
          : fallbackFees;

      final List<VisitorReviewItem> parsedReviews = [];
      final rawReviews = rawData['reviews'];
      if (rawReviews is List) {
        for (int i = 0; i < rawReviews.length; i++) {
          final item = rawReviews[i];
          if (item is Map) {
            parsedReviews.add(VisitorReviewItem.fromJson(item, index: i));
          }
        }
      }

      final rawConfigs = rawData['configs'];
      String overallMapUrl = '';
      if (rawConfigs is Map) {
        overallMapUrl = ApiConfig.resolveImageUrl(
          (rawConfigs['overall_map_url'] ?? rawConfigs['ground_map_url'] ?? '')
              .toString(),
        );
      }

      return HomeDataResult(
        aboutDescription:
            about.isNotEmpty ? about : getFallbackAboutDescription(),
        locationInfo: locationInfo,
        feesInfo: feesInfo,
        reviews: parsedReviews.isNotEmpty ? parsedReviews : getFallbackReviews(),
        carouselItems: getCarouselItems(),
        overallMapUrl: overallMapUrl,
        isOfflineFallback: false,
      );
    } catch (e) {
      return getFallbackHomeData(
        errorMessage: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  Future<void> submitReview({
    required String reviewerName,
    required int rating,
    required String comment,
    String visitDate = 'Hari ini',
  }) async {
    try {
      final uri = Uri.parse(ApiConfig.homeReviewsEndpoint);
      final response = await _client
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'visitor_name': reviewerName.trim(),
              'rating': rating,
              'comment': comment.trim(),
              'visit_date': visitDate,
            }),
          )
          .timeout(const Duration(seconds: 15));

      Map<String, dynamic> decoded = {};
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map) {
          decoded = raw.map((k, v) => MapEntry(k.toString(), v));
        }
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      if (response.statusCode == 429) {
        throw Exception(
          decoded['message']?.toString() ??
              'Pengiriman ulasan terlalu sering. Tunggu beberapa saat lalu coba lagi.',
        );
      }

      if (response.statusCode == 400) {
        throw Exception(
          decoded['message']?.toString() ??
              'Data ulasan belum valid. Periksa kembali nama, rating, dan komentar Anda.',
        );
      }

      throw Exception(
        decoded['message']?.toString() ??
            'Gagal mengirim ulasan (HTTP ${response.statusCode}).',
      );
    } on TimeoutException {
      throw Exception(
        'Waktu tunggu habis saat mengirim ulasan. Periksa koneksi internet Anda.',
      );
    } on SocketException {
      throw Exception(
        'Tidak dapat terhubung ke server Bedengan Xplore. Pastikan internet aktif.',
      );
    } on http.ClientException {
      throw Exception(
        'Gangguan jaringan saat mengirim ulasan. Silakan coba lagi.',
      );
    }
  }

  double? _parseDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}
