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
        warungs.add(WarungModel.fromJson(item));
      } else if (cat == 'rental') {
        rentals.add(RentalModel.fromJson(item));
      } else if (cat == 'photographer') {
        photographers.add(PhotographerModel.fromJson(item));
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
}
