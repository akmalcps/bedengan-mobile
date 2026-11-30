import 'dart:convert';

import '../../../../core/constants/api_config.dart';
import '../../../../core/utils/url_launcher_helper.dart';
import '../models/katalog_models.dart';
import '../services/katalog_service.dart';

class KatalogBundle {
  final List<WarungModel> warungs;
  final List<RentalModel> rentals;
  final List<PhotographerModel> photographers;

  const KatalogBundle({
    required this.warungs,
    required this.rentals,
    required this.photographers,
  });

  bool get isEmpty =>
      warungs.isEmpty && rentals.isEmpty && photographers.isEmpty;
}

class KatalogRepository {
  final KatalogService _service;

  KatalogRepository({KatalogService? service})
      : _service = service ?? KatalogService();

  Future<KatalogBundle> fetchApprovedCatalogs({String? category}) async {
    final rawList = await _service.fetchCatalogs(category: category);
    final List<WarungModel> warungs = [];
    final List<RentalModel> rentals = [];
    final List<PhotographerModel> photographers = [];

    for (final rawItem in rawList) {
      if (rawItem is! Map) continue;
      final item = rawItem.map((k, v) => MapEntry(k.toString(), v));

      final status = (item['status'] ?? 'approved').toString().toLowerCase();
      if (status != 'approved') continue;

      final cat = (item['category'] ?? '').toString().toLowerCase();
      if (cat == 'warung') {
        warungs.add(_mapToWarung(item));
      } else if (cat == 'rental') {
        rentals.add(_mapToRental(item));
      } else if (cat == 'photographer') {
        photographers.add(_mapToPhotographer(item));
      }
    }

    return KatalogBundle(
      warungs: warungs,
      rentals: rentals,
      photographers: photographers,
    );
  }

  Future<Map<String, dynamic>> applyVendor({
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
    return _service.applyVendor(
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

  List<String> _parseTagsList(dynamic rawTags) {
    if (rawTags is List) {
      return rawTags
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    if (rawTags is String && rawTags.trim().isNotEmpty) {
      return rawTags
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  WarungModel _mapToWarung(Map<String, dynamic> item) {
    final name = (item['name'] ?? 'Warung Bedengan').toString().trim();
    final rawTime = (item['operating_hours'] ?? '').toString().trim();
    final time = rawTime.isNotEmpty ? rawTime : '07.00 - 21.00';
    final description = (item['description'] ?? '').toString().trim();
    final menus = _parseTagsList(item['tags'] ?? item['tags_raw']);
    final phone = (item['contact_phone'] ?? '').toString().trim();
    final waLink = UrlLauncherHelper.buildWhatsAppUrl(
      phone,
      message: 'Halo $name, saya ingin pesan makanan/minuman',
    );

    return WarungModel(
      name: name,
      time: time,
      description: description,
      menus: menus,
      waLink: waLink,
    );
  }

  RentalModel _mapToRental(Map<String, dynamic> item) {
    final name = (item['name'] ?? 'Rental Camping').toString().trim();
    final description = (item['description'] ?? '').toString().trim();
    final rawPrice = (item['price_text'] ?? '').toString().trim();
    final priceText = rawPrice.isNotEmpty ? rawPrice : 'Tersedia';

    final List<Map<String, String>> rentalItems = [];
    dynamic rawItems = item['items'];

    // Mendukung format JSON string maupun List langsung dari backend
    if (rawItems is String && rawItems.trim().isNotEmpty) {
      try {
        rawItems = jsonDecode(rawItems);
      } catch (_) {
        rawItems = null;
      }
    }

    if (rawItems is List && rawItems.isNotEmpty) {
      for (final rawItem in rawItems) {
        if (rawItem is Map) {
          final itemName = (rawItem['name'] ?? '').toString().trim();
          if (itemName.isEmpty) continue;
          final rawItemPrice = (rawItem['price'] ?? '').toString().trim();
          final itemPrice = rawItemPrice.isNotEmpty ? rawItemPrice : priceText;
          final rawImage = (rawItem['image_url'] ??
                  rawItem['imageUrl'] ??
                  rawItem['image'] ??
                  rawItem['photo_url'] ??
                  '')
              .toString()
              .trim();
          final resolvedImage = ApiConfig.resolveImageUrl(rawImage);

          rentalItems.add({
            'name': itemName,
            'price': itemPrice,
            'image_url': resolvedImage,
            'imageUrl': resolvedImage,
          });
        }
      }
    }

    if (rentalItems.isEmpty) {
      final tags = _parseTagsList(item['tags'] ?? item['tags_raw']);
      for (final tag in tags) {
        rentalItems.add({
          'name': tag,
          'price': priceText,
          'image_url': '',
          'imageUrl': '',
        });
      }
    }

    final phone = (item['contact_phone'] ?? '').toString().trim();
    final waLink = UrlLauncherHelper.buildWhatsAppUrl(
      phone,
      message: 'Halo $name, saya ingin sewa alat camping',
    );

    final rawBannerUrl =
        (item['banner_url'] ?? item['image_url'] ?? '').toString().trim();
    final bannerUrl = ApiConfig.resolveImageUrl(rawBannerUrl);

    return RentalModel(
      name: name,
      description: description,
      items: rentalItems,
      waLink: waLink,
      bannerUrl: bannerUrl,
    );
  }

  PhotographerModel _mapToPhotographer(Map<String, dynamic> item) {
    final name = (item['name'] ?? 'Fotografer Bedengan').toString().trim();
    String rawHandle = (item['social_handle'] ?? '').toString().trim();
    if (rawHandle.isEmpty) {
      final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      rawHandle = '@${slug.isNotEmpty ? slug : 'bedengan.photo'}';
    } else if (!rawHandle.startsWith('@')) {
      rawHandle = '@$rawHandle';
    }

    final cleanHandle = rawHandle.replaceFirst(RegExp(r'^@'), '');
    final rawLocation = (item['location_note'] ?? '').toString().trim();
    final rawPrice = (item['price_text'] ?? '').toString().trim();
    final subtitlePart = rawLocation.isNotEmpty
        ? rawLocation
        : (rawPrice.isNotEmpty ? rawPrice : 'Only-MLG');
    final title = '$name | $subtitlePart';

    final nameParts =
        name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    String initials = 'PH';
    if (nameParts.length >= 2) {
      initials = '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    } else if (nameParts.length == 1 && nameParts[0].length >= 2) {
      initials = nameParts[0].substring(0, 2).toUpperCase();
    }

    final resolvedUrl = ApiConfig.resolveImageUrl(item['image_url']?.toString());
    const List<String> defaultSamples = [
      'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1465495976277-4387d4b0b4c6?q=80&w=600&auto=format&fit=crop',
    ];
    final List<String> imageUrls = resolvedUrl.isNotEmpty
        ? [resolvedUrl, defaultSamples[1], defaultSamples[2]]
        : defaultSamples;

    final description = (item['description'] ?? '').toString().trim();
    final igLink = 'https://instagram.com/$cleanHandle';

    return PhotographerModel(
      username: rawHandle,
      title: title,
      avatarInitials: initials,
      imageUrls: imageUrls,
      description: description,
      igLink: igLink,
    );
  }
}
