import 'dart:convert';

import '../../../../core/constants/api_config.dart';
import '../../../../core/utils/url_launcher_helper.dart';

List<String> parseCatalogTags(dynamic rawTags) {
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

String _firstNonEmpty(List<dynamic> candidates) {
  for (final value in candidates) {
    if (value == null) continue;
    final trimmed = value.toString().trim();
    if (trimmed.isNotEmpty) return trimmed;
  }
  return '';
}

class WarungModel {
  final String name;
  final String time;
  final String description;
  final List<String> menus;
  final String waLink;
  final String imageUrl;

  const WarungModel({
    required this.name,
    required this.time,
    required this.description,
    required this.menus,
    required this.waLink,
    this.imageUrl = '',
  });

  factory WarungModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'Warung Bedengan').toString().trim();
    final rawTime = (json['operating_hours'] ?? '').toString().trim();
    final time = rawTime.isNotEmpty ? rawTime : '07.00 - 21.00';
    final description = (json['description'] ?? '').toString().trim();
    final menus = parseCatalogTags(json['tags'] ?? json['tags_raw']);
    final phone = (json['contact_phone'] ?? '').toString().trim();
    final waLink = UrlLauncherHelper.buildWhatsAppUrl(
      phone,
      message: 'Halo $name, saya ingin pesan makanan/minuman',
    );
    final rawImageUrl = _firstNonEmpty([
      json['image_url'],
      json['imageUrl'],
      json['banner_url'],
      json['bannerUrl'],
      json['file_url'],
    ]);
    final imageUrl = ApiConfig.resolveImageUrl(rawImageUrl);

    return WarungModel(
      name: name,
      time: time,
      description: description,
      menus: menus,
      waLink: waLink,
      imageUrl: imageUrl,
    );
  }
}

class RentalEquipmentItem {
  final String name;
  final String price;
  final String unit;
  final String availability;
  final String imageUrl;

  const RentalEquipmentItem({
    required this.name,
    required this.price,
    this.unit = '',
    this.availability = 'Tersedia',
    this.imageUrl = '',
  });

  factory RentalEquipmentItem.fromJson(
    Map<dynamic, dynamic> json, {
    String fallbackPrice = 'Tersedia',
  }) {
    final name = (json['name'] ?? '').toString().trim();
    final rawPrice = (json['price'] ?? '').toString().trim();
    final unit = (json['unit'] ?? '').toString().trim();
    final rawAvailability = (json['availability'] ?? json['status'] ?? '')
        .toString()
        .trim();
    final rawImage = _firstNonEmpty([
      json['image_url'],
      json['imageUrl'],
      json['image'],
      json['photo_url'],
    ]);

    return RentalEquipmentItem(
      name: name,
      price: rawPrice.isNotEmpty ? rawPrice : fallbackPrice,
      unit: unit,
      availability: rawAvailability.isNotEmpty ? rawAvailability : 'Tersedia',
      imageUrl: ApiConfig.resolveImageUrl(rawImage),
    );
  }
}

class RentalModel {
  final String name;
  final String description;
  final List<RentalEquipmentItem> items;
  final String waLink;
  final String bannerUrl;

  const RentalModel({
    required this.name,
    required this.description,
    required this.items,
    required this.waLink,
    this.bannerUrl = '',
  });

  factory RentalModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'Rental Camping').toString().trim();
    final description = (json['description'] ?? '').toString().trim();
    final rawPrice = (json['price_text'] ?? '').toString().trim();
    final priceText = rawPrice.isNotEmpty ? rawPrice : 'Tersedia';

    final List<RentalEquipmentItem> rentalItems = [];
    dynamic rawItems = json['items'];

    // Mendukung array items baik berupa List langsung maupun JSON string dari backend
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
          final parsed = RentalEquipmentItem.fromJson(
            rawItem,
            fallbackPrice: priceText,
          );
          if (parsed.name.isNotEmpty) {
            rentalItems.add(parsed);
          }
        }
      }
    }

    // Fallback ke tags/tags_raw bila array items kosong (kompatibilitas data lama)
    if (rentalItems.isEmpty) {
      final tags = parseCatalogTags(json['tags'] ?? json['tags_raw']);
      for (final tag in tags) {
        rentalItems.add(
          RentalEquipmentItem(
            name: tag,
            price: priceText,
          ),
        );
      }
    }

    final phone = (json['contact_phone'] ?? '').toString().trim();
    final waLink = UrlLauncherHelper.buildWhatsAppUrl(
      phone,
      message: 'Halo $name, saya ingin sewa alat camping',
    );

    final rawBannerUrl = _firstNonEmpty([
      json['image_url'],
      json['imageUrl'],
      json['banner_url'],
      json['bannerUrl'],
      json['file_url'],
    ]);
    final bannerUrl = ApiConfig.resolveImageUrl(rawBannerUrl);

    return RentalModel(
      name: name,
      description: description,
      items: rentalItems,
      waLink: waLink,
      bannerUrl: bannerUrl,
    );
  }
}

class PhotographerModel {
  final String username;
  final String title;
  final List<String> imageUrls;
  final String description;
  final String igLink;
  final String? avatarInitials;

  const PhotographerModel({
    required this.username,
    required this.title,
    required this.imageUrls,
    required this.description,
    required this.igLink,
    this.avatarInitials,
  });

  factory PhotographerModel.fromJson(Map<String, dynamic> json) {
    final name = (json['name'] ?? 'Fotografer Bedengan').toString().trim();
    String rawHandle = (json['social_handle'] ?? '').toString().trim();
    if (rawHandle.isEmpty) {
      final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
      rawHandle = '@${slug.isNotEmpty ? slug : 'bedengan.photo'}';
    } else if (!rawHandle.startsWith('@')) {
      rawHandle = '@$rawHandle';
    }

    final cleanHandle = rawHandle.replaceFirst(RegExp(r'^@'), '');
    final rawLocation = (json['location_note'] ?? '').toString().trim();
    final rawPrice = (json['price_text'] ?? '').toString().trim();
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

    final rawPhotoUrl = _firstNonEmpty([
      json['image_url'],
      json['imageUrl'],
      json['banner_url'],
      json['bannerUrl'],
      json['file_url'],
    ]);
    final resolvedUrl = ApiConfig.resolveImageUrl(rawPhotoUrl);
    const List<String> defaultSamples = [
      'https://images.unsplash.com/photo-1519741497674-611481863552?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1511285560929-80b456fea0bc?q=80&w=600&auto=format&fit=crop',
      'https://images.unsplash.com/photo-1465495976277-4387d4b0b4c6?q=80&w=600&auto=format&fit=crop',
    ];
    final List<String> imageUrls = resolvedUrl.isNotEmpty
        ? [resolvedUrl, defaultSamples[1], defaultSamples[2]]
        : defaultSamples;

    final description = (json['description'] ?? '').toString().trim();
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
