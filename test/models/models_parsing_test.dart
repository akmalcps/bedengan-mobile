import 'dart:convert';

import 'package:bedengan_mobile/core/constants/api_config.dart';
import 'package:bedengan_mobile/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:bedengan_mobile/features/ground_camping/data/models/ground_model.dart';
import 'package:bedengan_mobile/features/home/data/repositories/home_repository.dart';
import 'package:bedengan_mobile/features/katalog/data/models/katalog_models.dart';
import 'package:bedengan_mobile/features/panduan/data/models/rule_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WarungModel.fromJson', () {
    test('meresolusi image_url relatif (/uploads/...) dan Cloudinary dengan benar',
        () {
      final relativeWarung = WarungModel.fromJson({
        'name': 'Warung Soto Bedengan',
        'operating_hours': '07.00 - 20.00',
        'description': 'Soto hangat dan kopi tubruk',
        'tags_raw': 'Soto Ayam, Kopi',
        'contact_phone': '081234567890',
        'image_url': '/uploads/catalogs/warung_soto.jpg',
      });

      expect(relativeWarung.name, equals('Warung Soto Bedengan'));
      expect(
        relativeWarung.imageUrl,
        equals('${ApiConfig.baseImageUrl}/uploads/catalogs/warung_soto.jpg'),
      );
      expect(relativeWarung.menus, equals(['Soto Ayam', 'Kopi']));
      expect(relativeWarung.waLink, contains('https://wa.me/6281234567890'));

      final cloudinaryWarung = WarungModel.fromJson({
        'name': 'Warung Barokah',
        'image_url': 'https://res.cloudinary.com/demo/warung.jpg',
      });
      expect(
        cloudinaryWarung.imageUrl,
        equals('https://res.cloudinary.com/demo/warung.jpg'),
      );

      final emptyImageWarung = WarungModel.fromJson({
        'name': 'Warung Tanpa Foto',
        'image_url': null,
      });
      expect(emptyImageWarung.imageUrl, isEmpty);
    });
  });

  group('RentalModel.fromJson', () {
    test('mem-parsing array items List beserta image_url Cloudinary & metadata',
        () {
      final json = {
        'name': 'Bedengan Camp Rental',
        'description': 'Rental lengkap',
        'price_text': 'Rp 50.000',
        'contact_phone': '081234567890',
        'banner_url': 'https://res.cloudinary.com/demo/banner.jpg',
        'items': [
          {
            'name': 'Tenda Dome 4P',
            'price': 'Rp 60.000',
            'unit': '/mlm',
            'availability': 'Ready',
            'image_url': 'https://res.cloudinary.com/demo/tenda.jpg',
          },
          {
            'name': 'Matras Foil',
            'image_url': '/uploads/matras.png',
          },
        ],
      };

      final rental = RentalModel.fromJson(json);
      expect(rental.name, equals('Bedengan Camp Rental'));
      expect(rental.bannerUrl, equals('https://res.cloudinary.com/demo/banner.jpg'));
      expect(rental.waLink, contains('https://wa.me/6281234567890'));
      expect(rental.items.length, equals(2));
      expect(rental.items[0].name, equals('Tenda Dome 4P'));
      expect(rental.items[0].price, equals('Rp 60.000'));
      expect(rental.items[0].unit, equals('/mlm'));
      expect(rental.items[0].availability, equals('Ready'));
      expect(
        rental.items[0].imageUrl,
        equals('https://res.cloudinary.com/demo/tenda.jpg'),
      );
      expect(rental.items[1].price, equals('Rp 50.000'));
      expect(
        rental.items[1].imageUrl,
        equals('${ApiConfig.baseImageUrl}/uploads/matras.png'),
      );
    });

    test('mem-parsing items yang dikirim sebagai JSON string', () {
      final json = {
        'name': 'Outdoor Rental',
        'items': jsonEncode([
          {
            'name': 'Kompor Portable',
            'price': 'Rp 25.000',
            'image_url': 'https://res.cloudinary.com/demo/kompor.jpg',
          }
        ]),
      };

      final rental = RentalModel.fromJson(json);
      expect(rental.items.length, equals(1));
      expect(rental.items.first.name, equals('Kompor Portable'));
      expect(
        rental.items.first.imageUrl,
        equals('https://res.cloudinary.com/demo/kompor.jpg'),
      );
    });

    test('fallback ke tags/tags_raw bila items kosong atau null', () {
      final json = {
        'name': 'Rental Lama',
        'price_text': 'Mulai Rp 20.000',
        'items': null,
        'tags_raw': 'Tenda, Matras, Sleeping Bag',
      };

      final rental = RentalModel.fromJson(json);
      expect(rental.items.length, equals(3));
      expect(rental.items.map((e) => e.name).toList(),
          equals(['Tenda', 'Matras', 'Sleeping Bag']));
      expect(rental.items.first.price, equals('Mulai Rp 20.000'));
      expect(rental.items.first.imageUrl, isEmpty);
    });

    test('memprioritaskan image_url sebagai banner utama dan mengabaikan string kosong',
        () {
      final prioritized = RentalModel.fromJson({
        'name': 'Bedengan Camp Rental',
        'image_url': '/uploads/catalogs/banner_baru.jpg',
        'banner_url': 'https://res.cloudinary.com/demo/banner_lama.jpg',
      });
      expect(
        prioritized.bannerUrl,
        equals('${ApiConfig.baseImageUrl}/uploads/catalogs/banner_baru.jpg'),
      );

      final fallbackToBanner = RentalModel.fromJson({
        'name': 'Bedengan Camp Rental',
        'image_url': '   ',
        'banner_url': 'https://res.cloudinary.com/demo/banner_valid.jpg',
      });
      expect(
        fallbackToBanner.bannerUrl,
        equals('https://res.cloudinary.com/demo/banner_valid.jpg'),
      );
    });
  });

  group('ChatMessageModel.fromHistoryLogJson', () {
    test('mengonversi sanitized_prompt & ai_response menjadi 2 bubble chat', () {
      final log = {
        'id': 42,
        'sanitized_prompt': 'Berapa tiket camping? WA saya [REDACTED]',
        'ai_response': 'Tiket camping Bedengan Rp 25.000 per orang per malam.',
        'topic': 'tiket',
        'source': 'gemini_rag',
        'pii_masked': true,
        'flagged_injection': false,
        'created_at': '2026-11-30T10:00:00.000Z',
      };

      final pair = ChatMessageModel.fromHistoryLogJson(log);
      expect(pair.length, equals(2));
      expect(pair[0].isUser, isTrue);
      expect(pair[0].text, contains('[REDACTED]'));
      expect(pair[1].isUser, isFalse);
      expect(pair[1].topic, equals('tiket'));
      expect(pair[1].source, equals('gemini_rag'));
      expect(pair[1].piiMasked, isTrue);
      expect(pair[1].flaggedInjection, isFalse);
    });
  });

  group('GroundModel.fromJson', () {
    test('mem-parsing JSON ground dengan specs nested, tema warna, & Cloudinary',
        () {
      final json = {
        'code': 'C',
        'name': 'GROUND C',
        'capacity_badge': '±18 Tenda',
        'image_url': 'https://res.cloudinary.com/demo/ground_c.jpg',
        'description': 'Tepi sungai jernih',
        'highlight_text': 'Riverside Camp',
        'highlight_theme': 'blue',
        'specs': {
          'area_size': '±450 m²',
          'terrain_feature': 'Bibir Sungai Berbatu',
          'nearby_facility': 'Dekat Warung Kopi',
          'toilet_distance': 'Toilet ±45 meter',
        },
      };

      final ground = GroundModel.fromJson(json);
      expect(ground.id, equals('C'));
      expect(ground.name, equals('GROUND C'));
      expect(ground.capacity, equals('Kapasitas: ±18 Tenda'));
      expect(ground.areaSize, equals('Luas: ±450 m²'));
      expect(ground.terrainType, equals('Bibir Sungai Berbatu'));
      expect(ground.highlightBadgeColor, equals(const Color(0xFF2563EB)));
      expect(
        ground.imageUrl,
        equals('https://res.cloudinary.com/demo/ground_c.jpg'),
      );
    });
  });

  group('VisitorReviewItem & RuleModel parsing', () {
    test('VisitorReviewItem.fromJson membaca visitor_name dan batas rating', () {
      final review = VisitorReviewItem.fromJson({
        'visitor_name': 'Siti Aminah',
        'rating': 7,
        'comment': 'Tempatnya sejuk banget!',
        'visit_date': 'Hari ini',
      });
      expect(review.initials, equals('SA'));
      expect(review.rating, equals(5));
      expect(review.quote, contains('Tempatnya sejuk banget!'));
    });

    test('RuleModel.fromJson membaca display_order dan title', () {
      final rule = RuleModel.fromJson({
        'display_order': 3,
        'title': 'Jam Tenang',
        'description': 'Pukul 22.00 WIB.',
      });
      expect(rule.number, equals(3));
      expect(rule.title, equals('Jam Tenang'));
    });
  });

  group('GoogleMapsRatingInfo.fromConfigs', () {
    test('mem-parsing gmaps_rating, gmaps_total_reviews, & gmaps_place_url valid',
        () {
      final info = GoogleMapsRatingInfo.fromConfigs({
        'gmaps_rating': '4.7',
        'gmaps_total_reviews': '12450',
        'gmaps_place_url': 'https://maps.google.com/?cid=123456',
      });

      expect(info.rating, equals(4.7));
      expect(info.formattedRating, equals('4.7'));
      expect(info.totalReviews, equals(12450));
      expect(info.formattedTotalReviews, equals('12.450'));
      expect(info.placeUrl, equals('https://maps.google.com/?cid=123456'));
    });

    test('menggunakan fallback aman saat configs null, kosong, atau tidak valid',
        () {
      final fromNull = GoogleMapsRatingInfo.fromConfigs(null);
      expect(fromNull.rating, equals(GoogleMapsRatingInfo.defaultRating));
      expect(fromNull.formattedRating, equals('4.6'));
      expect(
        fromNull.totalReviews,
        equals(GoogleMapsRatingInfo.defaultTotalReviews),
      );
      expect(fromNull.formattedTotalReviews, equals('6.800'));
      expect(fromNull.placeUrl, equals(GoogleMapsRatingInfo.defaultPlaceUrl));

      final fromInvalid = GoogleMapsRatingInfo.fromConfigs({
        'gmaps_rating': '',
        'gmaps_total_reviews': null,
        'gmaps_place_url': '   ',
      });
      expect(fromInvalid.rating, equals(4.6));
      expect(fromInvalid.totalReviews, equals(6800));
      expect(fromInvalid.formattedTotalReviews, equals('6.800'));
      expect(
        fromInvalid.placeUrl,
        equals(GoogleMapsRatingInfo.defaultPlaceUrl),
      );
    });
  });
}
