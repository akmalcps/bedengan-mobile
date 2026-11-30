import 'package:bedengan_mobile/features/ai_assistant/data/models/chat_message_model.dart';
import 'package:bedengan_mobile/features/ai_assistant/data/repositories/ai_chat_repository.dart';
import 'package:bedengan_mobile/features/ai_assistant/presentation/viewmodels/ai_chat_viewmodel.dart';
import 'package:bedengan_mobile/features/ground_camping/data/models/ground_model.dart';
import 'package:bedengan_mobile/features/ground_camping/data/repositories/ground_repository.dart';
import 'package:bedengan_mobile/features/ground_camping/presentation/viewmodels/ground_viewmodel.dart';
import 'package:bedengan_mobile/features/home/data/repositories/home_repository.dart';
import 'package:bedengan_mobile/features/home/presentation/viewmodels/home_viewmodel.dart';
import 'package:bedengan_mobile/features/katalog/data/models/katalog_models.dart';
import 'package:bedengan_mobile/features/katalog/data/repositories/katalog_repository.dart';
import 'package:bedengan_mobile/features/katalog/presentation/viewmodels/katalog_viewmodel.dart';
import 'package:bedengan_mobile/features/katalog/presentation/viewmodels/register_vendor_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAiChatRepository extends AiChatRepository {
  final AiChatReply nextReply;

  _FakeAiChatRepository({required this.nextReply});

  @override
  Future<List<ChatMessageModel>> fetchHistory(String sessionId) async => [];

  @override
  Future<AiChatReply> sendMessage({
    required String message,
    required String sessionId,
  }) async {
    return nextReply;
  }
}

class _FakeGroundRepository extends GroundRepository {
  final GroundRepositoryResult result;

  _FakeGroundRepository(this.result);

  @override
  Future<GroundRepositoryResult> fetchGrounds() async => result;
}

class _FakeKatalogRepository extends KatalogRepository {
  final KatalogBundle bundle;

  _FakeKatalogRepository(this.bundle);

  @override
  Future<KatalogBundle> fetchApprovedCatalogs({String? category}) async =>
      bundle;
}

class _FakeHomeRepository extends HomeRepository {
  int submitCount = 0;

  @override
  Future<HomeDataResult> fetchHomeData() async {
    return HomeDataResult(
      aboutDescription: 'Deskripsi uji Bedengan',
      locationInfo: getFallbackLocationInfo(),
      feesInfo: getFallbackFeesInfo(),
      reviews: [
        const VisitorReviewItem(
          initials: 'BS',
          avatarBg: Color(0xFFC7E8D2),
          name: 'Budi Santoso',
          role: 'Camper',
          rating: 5,
          quote: '“Mantap sekali!”',
          zone: 'Zona A',
          time: 'Hari ini',
        ),
      ],
      carouselItems: getCarouselItems(),
      isOfflineFallback: false,
    );
  }

  @override
  Future<void> submitReview({
    required String reviewerName,
    required int rating,
    required String comment,
    String visitDate = 'Hari ini',
  }) async {
    submitCount++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiChatViewModel', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('menolak pesan kosong dan pesan melebihi 500 karakter', () async {
      final vm = AiChatViewModel(
        repository: _FakeAiChatRepository(
          nextReply: const AiChatReply(reply: 'OK'),
        ),
      );

      final emptyOk = await vm.sendMessage('   ');
      expect(emptyOk, isFalse);
      expect(vm.errorMessage, isNotNull);

      final longText = 'a' * 501;
      final longOk = await vm.sendMessage(longText);
      expect(longOk, isFalse);
      expect(vm.errorMessage, contains('500'));
    });

    test('mengirim pesan valid, menyimpan metadata piiMasked, & reset sesi',
        () async {
      final vm = AiChatViewModel(
        repository: _FakeAiChatRepository(
          nextReply: const AiChatReply(
            reply: 'Zona C berada di tepi sungai.',
            topic: 'ground',
            source: 'gemini_rag',
            piiMasked: true,
          ),
        ),
      );

      final ok = await vm.sendMessage('Spot dekat sungai?');
      expect(ok, isTrue);
      expect(vm.messages.length, equals(3)); // welcome + user + ai
      expect(vm.messages.last.text, equals('Zona C berada di tepi sungai.'));
      expect(vm.messages.last.piiMasked, isTrue);

      final oldSession = vm.sessionId;
      await vm.startNewSession();
      expect(vm.messages.length, equals(1));
      expect(vm.sessionId, isNot(equals(oldSession)));
    });
  });

  group('GroundViewModel', () {
    test('memuat daftar ground dan memfilter pencarian zona', () async {
      final vm = GroundViewModel(
        repository: _FakeGroundRepository(
          GroundRepositoryResult(
            grounds: dummyGrounds.take(3).toList(),
            isOfflineFallback: false,
          ),
        ),
      );

      await vm.loadGrounds();
      expect(vm.grounds.length, equals(3));
      expect(vm.isOfflineFallback, isFalse);

      vm.setSearchQuery('sungai');
      expect(vm.grounds.length, equals(1));
      expect(vm.grounds.first.id, equals('C'));

      vm.clearSearch();
      expect(vm.grounds.length, equals(3));
    });
  });

  group('KatalogViewModel', () {
    test('memfilter berdasarkan tab kategori dan pencarian kata kunci',
        () async {
      final vm = KatalogViewModel(
        repository: _FakeKatalogRepository(
          const KatalogBundle(
            warungs: [
              WarungModel(
                name: 'Warung Soto Bedengan',
                time: '08.00-20.00',
                description: 'Aneka soto hangat',
                menus: ['Soto Ayam', 'Kopi'],
                waLink: 'https://wa.me/6281234567890',
              ),
            ],
            rentals: [
              RentalModel(
                name: 'Bedengan Camp Rental',
                description: 'Sewa alat outdoor',
                items: [
                  RentalEquipmentItem(name: 'Tenda Dome', price: 'Rp 60.000'),
                ],
                waLink: 'https://wa.me/6281234567891',
              ),
            ],
            photographers: [
              PhotographerModel(
                username: '@alanpicture.id',
                title: 'Alan | Only-MLG',
                imageUrls: [],
                description: 'Foto wedding outdoor',
                igLink: 'https://instagram.com/alanpicture.id',
              ),
            ],
          ),
        ),
      );

      await vm.loadCatalogs();
      expect(vm.showWarung, isTrue);
      expect(vm.showRental, isTrue);
      expect(vm.showPhotographer, isTrue);

      vm.setFilterIndex(3); // Sewa Alat Camping saja
      expect(vm.showWarung, isFalse);
      expect(vm.showPhotographer, isFalse);
      expect(vm.showRental, isTrue);

      vm.setFilterIndex(0);
      vm.setSearchQuery('tenda');
      expect(vm.filteredWarungs, isEmpty);
      expect(vm.filteredPhotographers, isEmpty);
      expect(vm.filteredRentals.length, equals(1));
    });
  });

  group('HomeViewModel & RegisterVendorViewModel validation', () {
    test('HomeViewModel memvalidasi form ulasan dan mengirim ulasan valid',
        () async {
      final fakeRepo = _FakeHomeRepository();
      final vm = HomeViewModel(repository: fakeRepo);

      expect(
        await vm.submitReview(reviewerName: '', rating: 5, comment: 'Bagus'),
        isFalse,
      );
      expect(
        await vm.submitReview(reviewerName: 'Ali', rating: 0, comment: 'Bagus'),
        isFalse,
      );
      expect(
        await vm.submitReview(
          reviewerName: 'Ali',
          rating: 5,
          comment: 'x' * 501,
        ),
        isFalse,
      );

      final ok = await vm.submitReview(
        reviewerName: 'Ali',
        rating: 5,
        comment: 'Pengalaman camping terbaik!',
      );
      expect(ok, isTrue);
      expect(fakeRepo.submitCount, equals(1));
    });

    test('RegisterVendorViewModel memvalidasi format nomor WhatsApp Indonesia',
        () {
      final vm = RegisterVendorViewModel();
      expect(vm.validateIndonesianWhatsApp('081234567890'), isNull);
      expect(vm.validateIndonesianWhatsApp('6281234567890'), isNull);
      expect(vm.validateIndonesianWhatsApp('08123'), isNotNull);
      expect(vm.validateIndonesianWhatsApp('12345678901'), isNotNull);
      expect(vm.validateIndonesianWhatsApp('0812abc67890'), isNotNull);
    });
  });
}
