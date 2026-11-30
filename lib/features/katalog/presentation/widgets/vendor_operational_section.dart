import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../viewmodels/register_vendor_viewmodel.dart';
import 'vendor_form_fields.dart';

class VendorOperationalSection extends StatelessWidget {
  final RegisterVendorViewModel vm;
  final TextEditingController jamOperasionalController;
  final TextEditingController itemInputController;
  final TextEditingController deskripsiController;
  final VoidCallback onAddItem;

  const VendorOperationalSection({
    super.key,
    required this.vm,
    required this.jamOperasionalController,
    required this.itemInputController,
    required this.deskripsiController,
    required this.onAddItem,
  });

  @override
  Widget build(BuildContext context) {
    return VendorSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const VendorSectionLabel('3. Jam Operasional & Layanan'),
          const SizedBox(height: 14),
          const VendorFieldLabel(
            'Jam Operasional Warung / Layanan',
            required: true,
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: vm.isSubmitting
                      ? null
                      : () {
                          final next = !vm.is24Hours;
                          vm.set24Hours(next);
                          jamOperasionalController.text =
                              next ? '00.00 - 24.00' : '07.00 - 22.00';
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.sageBorder),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: vm.is24Hours,
                            onChanged: vm.isSubmitting
                                ? null
                                : (val) {
                                    final next = val ?? false;
                                    vm.set24Hours(next);
                                    jamOperasionalController.text = next
                                        ? '00.00 - 24.00'
                                        : '07.00 - 22.00';
                                  },
                            activeColor: AppColors.primary,
                            checkColor: AppColors.forest,
                            side: const BorderSide(color: AppColors.sageBorder),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Buka 24 Jam',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VendorTextField(
                  controller: jamOperasionalController,
                  hint: 'Atau: 07.00 - 22.00',
                  enabled: !vm.is24Hours && !vm.isSubmitting,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const VendorFieldLabel('Tambah Item Menu / Peralatan Unggulan'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: VendorTextField(
                  controller: itemInputController,
                  hint: 'Contoh: Soto Ayam / Tenda Dome 4P',
                  maxLength: RegisterVendorViewModel.maxItemNameLength,
                  enabled: !vm.isSubmitting,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                height: 46,
                child: ElevatedButton(
                  onPressed: vm.isSubmitting ? null : onAddItem,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.sageLight,
                    foregroundColor: AppColors.forest,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '+ Tambah',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (vm.serviceItems.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: vm.serviceItems.asMap().entries.map((entry) {
                return Chip(
                  label: Text(
                    entry.value,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.forest,
                    ),
                  ),
                  backgroundColor: AppColors.sageLight,
                  side: BorderSide.none,
                  deleteIcon: const Icon(
                    Icons.close_rounded,
                    size: 15,
                    color: AppColors.forestMuted,
                  ),
                  onDeleted: vm.isSubmitting
                      ? null
                      : () => vm.removeServiceItem(entry.key),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 14),
          const VendorFieldLabel(
            'Deskripsi Usaha / Daftar Menu Tambahan',
          ),
          VendorTextField(
            controller: deskripsiController,
            hint:
                'Contoh:\n• Soto Ayam & Mie Rebus Spesial\n• Aneka Gorengan Hangat & Teh Tarik\n• Rental Tenda Dome 4P + Matras',
            multiline: true,
            maxLength: RegisterVendorViewModel.maxDescriptionLength,
            enabled: !vm.isSubmitting,
            helperText:
                'Maksimal 500 karakter. Ditampilkan pada kartu katalog usaha Anda.',
          ),
        ],
      ),
    );
  }
}
