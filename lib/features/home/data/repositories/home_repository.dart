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

class HomeRepository {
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

  List<VisitorReviewItem> getVisitorReviews() {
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

  HomeLocationInfo getLocationInfo() {
    return const HomeLocationInfo(
      latitude: -7.9572,
      longitude: 112.5298,
      areaName: 'Dau, Selorejo, Malang',
      address: 'Jl. Raya Selorejo, Dusun Selokerto, Dau, Kabupaten Malang',
      accessibilityNote:
          '± 45 menit dari Pusat Kota Malang (Akses Mobil & Motor Aman)',
    );
  }

  String getAboutDescription() {
    return 'Bumi Perkemahan Bedengan adalah destinasi wisata alam dan camping ground favorit di lereng Gunung Kawi, Dau, Malang. Dikelilingi hutan pinus yang asri, udara pegunungan yang sejuk, serta aliran sungai jernih berbatu alami, Bedengan menjadi tempat sempurna untuk melepas penat, berkemah bersama keluarga, dan menikmati keindahan alam terbuka.';
  }
}
