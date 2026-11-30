import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/repositories/katalog_repository.dart';

class RegisterVendorViewModel extends ChangeNotifier {
  static const int maxBusinessNameLength = 100;
  static const int maxOwnerNameLength = 100;
  static const int maxLocationLength = 150;
  static const int maxInstagramLength = 60;
  static const int maxDescriptionLength = 500;
  static const int maxItemNameLength = 80;
  static const int maxPhotoBytes = 5 * 1024 * 1024; // 5 MB
  static const Set<String> allowedExtensions = {'jpg', 'jpeg', 'png', 'webp'};

  final KatalogRepository _repository;
  final ImagePicker _imagePicker;

  RegisterVendorViewModel({
    KatalogRepository? repository,
    ImagePicker? imagePicker,
  })  : _repository = repository ?? KatalogRepository(),
        _imagePicker = imagePicker ?? ImagePicker();

  String? _selectedCategory;
  bool _is24Hours = false;
  bool _isCommitted = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  final List<String> _serviceItems = [];
  String? _photoName;
  String? _photoPath;
  Uint8List? _photoBytes;
  int? _photoSizeBytes;

  String? get selectedCategory => _selectedCategory;
  bool get is24Hours => _is24Hours;
  bool get isCommitted => _isCommitted;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  List<String> get serviceItems => List.unmodifiable(_serviceItems);

  String? get photoName => _photoName;
  String? get photoPath => _photoPath;
  Uint8List? get photoBytes => _photoBytes;
  int? get photoSizeBytes => _photoSizeBytes;
  bool get hasPhoto => _photoBytes != null && _photoBytes!.isNotEmpty;

  bool get showOperationalSection => _selectedCategory != 'Fotografer Prewed';
  bool get canSubmit =>
      _isCommitted && _selectedCategory != null && !_isSubmitting;

  String get formattedPhotoSize {
    final bytes = _photoSizeBytes ?? 0;
    if (bytes <= 0) return '';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(0)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  void selectCategory(String category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    _errorMessage = null;
    notifyListeners();
  }

  void set24Hours(bool value) {
    if (_is24Hours == value) return;
    _is24Hours = value;
    notifyListeners();
  }

  void setCommitted(bool value) {
    if (_isCommitted == value) return;
    _isCommitted = value;
    notifyListeners();
  }

  String? addServiceItem(String rawItem) {
    final trimmed = rawItem.trim();
    if (trimmed.isEmpty) return 'Nama item/menu tidak boleh kosong.';
    if (trimmed.length > maxItemNameLength) {
      return 'Nama item maksimal $maxItemNameLength karakter.';
    }
    if (_serviceItems.any((e) => e.toLowerCase() == trimmed.toLowerCase())) {
      return 'Item "$trimmed" sudah ditambahkan.';
    }
    _serviceItems.add(trimmed);
    notifyListeners();
    return null;
  }

  void removeServiceItem(int index) {
    if (index < 0 || index >= _serviceItems.length) return;
    _serviceItems.removeAt(index);
    notifyListeners();
  }

  Future<String?> pickPrimaryPhoto() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (picked == null) return null;

      final fileName = picked.name.trim();
      final ext = _extractExtension(fileName.isNotEmpty ? fileName : picked.path);
      if (!allowedExtensions.contains(ext)) {
        const msg =
            'Format foto tidak didukung. Gunakan file JPG, JPEG, PNG, atau WEBP.';
        _errorMessage = msg;
        notifyListeners();
        return msg;
      }

      final bytes = await picked.readAsBytes();
      if (bytes.lengthInBytes > maxPhotoBytes) {
        const msg = 'Ukuran foto melebihi batas maksimal 5 MB. Pilih foto lain.';
        _errorMessage = msg;
        notifyListeners();
        return msg;
      }

      _photoName = fileName.isNotEmpty ? fileName : 'foto_usaha.$ext';
      _photoPath = picked.path;
      _photoBytes = bytes;
      _photoSizeBytes = bytes.lengthInBytes;
      _errorMessage = null;
      notifyListeners();
      return null;
    } catch (e) {
      final msg = 'Gagal memilih gambar: $e';
      _errorMessage = msg;
      notifyListeners();
      return msg;
    }
  }

  void removePhoto() {
    _photoName = null;
    _photoPath = null;
    _photoBytes = null;
    _photoSizeBytes = null;
    notifyListeners();
  }

  String _extractExtension(String pathOrName) {
    final cleaned = pathOrName.trim().toLowerCase();
    final dotIndex = cleaned.lastIndexOf('.');
    if (dotIndex == -1 || dotIndex == cleaned.length - 1) return '';
    return cleaned.substring(dotIndex + 1);
  }

  /// Validasi nomor WhatsApp Indonesia (menerima 08..., 628..., atau 8... dari field ber-prefix +62).
  String? validateIndonesianWhatsApp(String raw) {
    final cleaned = raw.trim().replaceAll(RegExp(r'[\s\-()]'), '');
    if (cleaned.isEmpty) return 'Nomor WhatsApp wajib diisi.';
    if (!RegExp(r'^\+?[0-9]+$').hasMatch(cleaned)) {
      return 'Nomor WhatsApp hanya boleh berisi angka.';
    }

    String digits = cleaned.startsWith('+') ? cleaned.substring(1) : cleaned;
    if (digits.startsWith('8')) {
      digits = '62$digits';
    } else if (digits.startsWith('08')) {
      // Tetap valid, cek panjang digit standar 08... (10-15 digit)
      if (digits.length < 10 || digits.length > 15) {
        return 'Nomor WhatsApp Indonesia harus terdiri dari 10–15 digit.';
      }
      return null;
    }

    if (!digits.startsWith('628')) {
      return 'Nomor WhatsApp harus diawali 08 atau 628.';
    }
    if (digits.length < 10 || digits.length > 15) {
      return 'Nomor WhatsApp Indonesia harus terdiri dari 10–15 digit.';
    }
    return null;
  }

  String _normalizeWhatsAppForBackend(String raw) {
    String digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (digits.startsWith('8')) {
      digits = '62$digits';
    }
    return digits;
  }

  String _mapCategoryToBackendKey(String uiCategory) {
    if (uiCategory == 'Fotografer Prewed') return 'photographer';
    if (uiCategory == 'Sewa Alat Camp') return 'rental';
    return 'warung';
  }

  Future<bool> submit({
    required String businessName,
    required String ownerName,
    required String whatsapp,
    required String instagram,
    required String locationNote,
    required String operationalHours,
    required String descriptionOrMenu,
  }) async {
    if (_isSubmitting) return false;

    final validationError = _validateForm(
      businessName: businessName,
      ownerName: ownerName,
      whatsapp: whatsapp,
      locationNote: locationNote,
      descriptionOrMenu: descriptionOrMenu,
    );
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final categoryKey = _mapCategoryToBackendKey(_selectedCategory!);
      final formattedHours = _is24Hours
          ? '00:00 - 23:59 WIB'
          : operationalHours.trim().replaceAll('.', ':');

      final List<String> tags = List<String>.from(_serviceItems);
      if (tags.isEmpty && descriptionOrMenu.trim().isNotEmpty) {
        final splitTags = descriptionOrMenu
            .split(RegExp(r'[,;\n]'))
            .map((t) => t.trim())
            .where((t) => t.isNotEmpty)
            .map(
              (t) => t.length > maxItemNameLength
                  ? t.substring(0, maxItemNameLength)
                  : t,
            );
        tags.addAll(splitTags);
      }

      final mergedDescription = descriptionOrMenu.trim().isNotEmpty
          ? descriptionOrMenu.trim()
          : tags.join(', ');

      await _repository.applyVendor(
        category: categoryKey,
        name: businessName.trim(),
        applicantName: ownerName.trim(),
        whatsapp: _normalizeWhatsAppForBackend(whatsapp),
        instagram: instagram.trim().isNotEmpty ? instagram.trim() : null,
        description: mergedDescription.isNotEmpty ? mergedDescription : null,
        operatingHours: showOperationalSection ? formattedHours : null,
        locationNote:
            locationNote.trim().isNotEmpty ? locationNote.trim() : null,
        tags: tags,
        imagePath: _photoPath,
        imageBytes: _photoBytes,
        imageName: _photoName,
      );

      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  String? _validateForm({
    required String businessName,
    required String ownerName,
    required String whatsapp,
    required String locationNote,
    required String descriptionOrMenu,
  }) {
    if (_selectedCategory == null) {
      return 'Pilih kategori usaha terlebih dahulu.';
    }

    final cleanName = businessName.trim();
    if (cleanName.isEmpty) {
      return 'Nama usaha/layanan wajib diisi.';
    }
    if (cleanName.length > maxBusinessNameLength) {
      return 'Nama usaha maksimal $maxBusinessNameLength karakter.';
    }

    final cleanOwner = ownerName.trim();
    if (cleanOwner.isEmpty) {
      return 'Nama pemilik/penanggung jawab wajib diisi.';
    }
    if (cleanOwner.length > maxOwnerNameLength) {
      return 'Nama pemilik maksimal $maxOwnerNameLength karakter.';
    }

    final waError = validateIndonesianWhatsApp(whatsapp);
    if (waError != null) return waError;

    if (locationNote.trim().length > maxLocationLength) {
      return 'Alamat/lokasi maksimal $maxLocationLength karakter.';
    }

    if (descriptionOrMenu.trim().length > maxDescriptionLength) {
      return 'Deskripsi/menu maksimal $maxDescriptionLength karakter.';
    }

    if (!_isCommitted) {
      return 'Centang komitmen kebersihan alam terlebih dahulu.';
    }

    return null;
  }
}
