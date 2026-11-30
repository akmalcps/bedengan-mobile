import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../viewmodels/register_vendor_viewmodel.dart';
import '../widgets/vendor_form_fields.dart';
import '../widgets/vendor_operational_section.dart';
import '../widgets/vendor_photo_section.dart';
import '../widgets/vendor_success_dialog.dart';

class RegisterVendorScreen extends StatelessWidget {
  const RegisterVendorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RegisterVendorViewModel>(
      create: (_) => RegisterVendorViewModel(),
      child: const _RegisterVendorView(),
    );
  }
}

class _RegisterVendorView extends StatefulWidget {
  const _RegisterVendorView();

  @override
  State<_RegisterVendorView> createState() => _RegisterVendorViewState();
}

class _RegisterVendorViewState extends State<_RegisterVendorView> {
  final TextEditingController _namaUsahaController = TextEditingController();
  final TextEditingController _namaPemilikController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _instagramController = TextEditingController();
  final TextEditingController _itemInputController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final TextEditingController _jamOperasionalController = TextEditingController(
    text: '07.00 - 22.00',
  );

  @override
  void dispose() {
    _namaUsahaController.dispose();
    _namaPemilikController.dispose();
    _whatsappController.dispose();
    _lokasiController.dispose();
    _instagramController.dispose();
    _itemInputController.dispose();
    _deskripsiController.dispose();
    _jamOperasionalController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red.shade700 : AppColors.forest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 13,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Future<void> _handlePickPhoto(RegisterVendorViewModel vm) async {
    final err = await vm.pickPrimaryPhoto();
    if (err != null) {
      _showSnackBar(err, isError: true);
    }
  }

  void _handleAddItem(RegisterVendorViewModel vm) {
    final err = vm.addServiceItem(_itemInputController.text);
    if (err != null) {
      _showSnackBar(err, isError: true);
      return;
    }
    _itemInputController.clear();
  }

  Future<void> _handleSubmit(RegisterVendorViewModel vm) async {
    final success = await vm.submit(
      businessName: _namaUsahaController.text,
      ownerName: _namaPemilikController.text,
      whatsapp: _whatsappController.text,
      instagram: _instagramController.text,
      locationNote: _lokasiController.text,
      operationalHours: _jamOperasionalController.text,
      descriptionOrMenu: _deskripsiController.text,
    );

    if (!mounted) return;

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogCtx) => VendorSuccessDialog(
          onClose: () {
            Navigator.of(dialogCtx).pop();
            Navigator.of(context).pop();
          },
        ),
      );
    } else if (vm.errorMessage != null) {
      _showSnackBar(vm.errorMessage!, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: AppColors.forest,
          ),
        ),
        title: const Text(
          'Daftar Mitra Katalog',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.forest,
          ),
        ),
        centerTitle: false,
      ),
      body: Consumer<RegisterVendorViewModel>(
        builder: (context, vm, _) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildCategorySection(vm),
                      const SizedBox(height: 16),
                      _buildProfileSection(vm),
                      const SizedBox(height: 16),
                      if (vm.showOperationalSection) ...[
                        VendorOperationalSection(
                          vm: vm,
                          jamOperasionalController: _jamOperasionalController,
                          itemInputController: _itemInputController,
                          deskripsiController: _deskripsiController,
                          onAddItem: () => _handleAddItem(vm),
                        ),
                        const SizedBox(height: 16),
                      ],
                      VendorPhotoSection(
                        vm: vm,
                        onPickPhoto: () => _handlePickPhoto(vm),
                      ),
                      const SizedBox(height: 20),
                      _buildCommitmentRow(vm),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
              ),
              _buildSubmitBar(vm),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Daftarkan Usaha & Jasamu',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 26,
            fontWeight: FontWeight.w800,
            color: AppColors.forest,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Hubungkan lapak warung, sewa peralatan kemah, atau jasa dokumentasi foto Anda langsung dengan ribuan pengunjung Bedengan Malang.',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 13,
            color: AppColors.textSecondary,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF2FAF0),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.sageLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: AppColors.forest,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Gratis & Terhubung Langsung ke WhatsApp',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.forest,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Bebas biaya pendaftaran untuk warga lokal kawasan & fotografer mitra. Pengunjung dapat menghubungi kontak Anda dalam 1 klik.',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySection(RegisterVendorViewModel vm) {
    return VendorSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VendorSectionLabel('1. Pilih Kategori'),
          const SizedBox(height: 14),
          VendorCategoryCard(
            title: 'Warung & Kuliner',
            subtitle: 'Makanan, snack, mie instan, & minuman',
            isSelected: vm.selectedCategory == 'Warung & Kuliner',
            onTap: () => vm.selectCategory('Warung & Kuliner'),
          ),
          VendorCategoryCard(
            title: 'Fotografer Prewed',
            subtitle: 'Dokumentasi wedding, video reel & piknik',
            isSelected: vm.selectedCategory == 'Fotografer Prewed',
            onTap: () => vm.selectCategory('Fotografer Prewed'),
          ),
          VendorCategoryCard(
            title: 'Sewa Alat Camp',
            subtitle: 'Tenda, matras, kompor, hammock, kayu',
            isSelected: vm.selectedCategory == 'Sewa Alat Camp',
            onTap: () => vm.selectCategory('Sewa Alat Camp'),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(RegisterVendorViewModel vm) {
    return VendorSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VendorSectionLabel('2. Profil Usaha / Brand'),
          const SizedBox(height: 16),
          const VendorFieldLabel('Nama Usaha atau Nama Jasa', required: true),
          VendorTextField(
            controller: _namaUsahaController,
            hint: 'Contoh: Warung Berkah Mak Siti / @rimba.visuals',
            maxLength: RegisterVendorViewModel.maxBusinessNameLength,
            enabled: !vm.isSubmitting,
          ),
          const SizedBox(height: 12),
          const VendorFieldLabel('Nama Pemilik / Pengelola', required: true),
          VendorTextField(
            controller: _namaPemilikController,
            hint: 'Nama lengkap Anda',
            maxLength: RegisterVendorViewModel.maxOwnerNameLength,
            enabled: !vm.isSubmitting,
          ),
          const SizedBox(height: 12),
          const VendorFieldLabel(
            'Nomor WhatsApp Aktif',
            required: true,
            action: 'Tautan tombol Hubungi WA',
          ),
          VendorTextField(
            controller: _whatsappController,
            hint: '081234567890 atau 6281234567890',
            keyboardType: TextInputType.phone,
            maxLength: 15,
            enabled: !vm.isSubmitting,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            helperText:
                'Masukkan 10–15 digit angka Indonesia (awalan 08 atau 628) yang aktif di WhatsApp.',
          ),
          const SizedBox(height: 12),
          const VendorFieldLabel('Alamat / Lokasi Lapak'),
          VendorTextField(
            controller: _lokasiController,
            hint: 'Contoh: Dekat Pos Registrasi Utama / Area Zona A',
            maxLength: RegisterVendorViewModel.maxLocationLength,
            enabled: !vm.isSubmitting,
          ),
          const SizedBox(height: 12),
          const VendorFieldLabel('Akun Instagram / TikTok'),
          VendorTextField(
            controller: _instagramController,
            hint: 'username.usaha (untuk portofolio / katalog)',
            prefixText: '@  ',
            maxLength: RegisterVendorViewModel.maxInstagramLength,
            enabled: !vm.isSubmitting,
          ),
        ],
      ),
    );
  }

  Widget _buildCommitmentRow(RegisterVendorViewModel vm) {
    return GestureDetector(
      onTap: vm.isSubmitting ? null : () => vm.setCommitted(!vm.isCommitted),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Checkbox(
              value: vm.isCommitted,
              onChanged: vm.isSubmitting
                  ? null
                  : (val) => vm.setCommitted(val ?? false),
              activeColor: AppColors.primary,
              checkColor: AppColors.forest,
              side: const BorderSide(color: AppColors.sageBorder, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Saya berkomitmen menjaga kebersihan alam, tidak membuang sampah sembarangan ke aliran sungai, dan mematuhi tata tertib pengelola Bedengan Xplore.',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitBar(RegisterVendorViewModel vm) {
    final canSubmit = vm.canSubmit;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: canSubmit ? () => _handleSubmit(vm) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: canSubmit
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.45),
              foregroundColor: AppColors.forest,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: vm.isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: AppColors.forest,
                      strokeWidth: 2.5,
                    ),
                  )
                : const Text(
                    'Kirim Pendaftaran',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
