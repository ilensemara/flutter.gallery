import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Pengaturan Harga sesuai desain Figma (3 kartu mint + Edit/Delete + Form Ubah/Tambah Harga)
class PengaturanHargaPage extends StatefulWidget {
  const PengaturanHargaPage({super.key});

  @override
  State<PengaturanHargaPage> createState() => _PengaturanHargaPageState();
}

class _PengaturanHargaPageState extends State<PengaturanHargaPage> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  String? _editingId;

  @override
  void dispose() {
    _namaController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  void _mulaiEdit(HargaItem item) {
    setState(() {
      _editingId = item.id;
      _namaController.text = item.nama;
      _hargaController.text = item.hargaPerKg.toString();
    });
  }

  void _batalEdit() {
    setState(() {
      _editingId = null;
      _namaController.clear();
      _hargaController.clear();
    });
  }

  void _simpanAtauTambah() {
    final nama = _namaController.text.trim();
    final harga = int.tryParse(
      _hargaController.text.trim().replaceAll('.', '').replaceAll(',', ''),
    );

    if (nama.isEmpty || harga == null || harga < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan Nama/Kategori dan Harga (Rp.) yang valid!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_editingId != null) {
      EcoStore.instance.updateHarga(
        id: _editingId!,
        nama: nama,
        hargaPerKg: harga,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Harga "$nama" diperbarui menjadi ${EcoStore.formatRupiahShort(harga, withSpace: true)}/kg',
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );
    } else {
      EcoStore.instance.tambahHarga(nama: nama, hargaPerKg: harga);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Tarif "$nama" (${EcoStore.formatRupiahShort(harga, withSpace: true)}/kg) ditambahkan!',
          ),
          backgroundColor: AppColors.deepGreen,
        ),
      );
    }
    _batalEdit();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            child: Column(
              children: [
                // Header putih sesuai Figma
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: const Row(
                    children: [
                      EcoBackButton(),
                      SizedBox(width: 24),
                      Text(
                        'Pengaturan Harga',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    child: Column(
                      children: [
                        // Daftar kartu harga mint-green sesuai Figma (Edit + Delete)
                        ...store.daftarHarga.map((item) {
                          final isEditing = _editingId == item.id;
                          final priceText = item.hargaPerKg == 0
                              ? 'Rp. 0'
                              : '${EcoStore.formatRupiahShort(item.hargaPerKg, withSpace: true)}/kg';

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.softMintCard,
                              borderRadius: BorderRadius.circular(18),
                              border: isEditing
                                  ? Border.all(
                                      color: AppColors.limeYellow,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.deepGreen
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.payments_outlined,
                                    color: AppColors.deepGreen,
                                    size: 26,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.nama,
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.deepGreen
                                              .withValues(alpha: 0.8),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        priceText,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.deepGreen,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Ikon Edit biru sesuai Figma
                                IconButton(
                                  tooltip: 'Edit Harga',
                                  onPressed: () => _mulaiEdit(item),
                                  icon: const Icon(
                                    Icons.edit_note_rounded,
                                    color: Color(0xFF2563EB),
                                    size: 26,
                                  ),
                                ),
                                // Ikon Hapus merah sesuai Figma
                                IconButton(
                                  tooltip: 'Hapus Harga',
                                  onPressed: () {
                                    if (_editingId == item.id) _batalEdit();
                                    store.hapusHarga(item.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Tarif "${item.nama}" dihapus.',
                                        ),
                                        backgroundColor: Colors.red.shade700,
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Color(0xFFEF4444),
                                    size: 25,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const SizedBox(height: 10),

                        // Form Putih Ubah / Tambah Harga sesuai Figma
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _editingId != null
                                        ? 'Edit Harga'
                                        : 'Ubah Harga',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textGray,
                                    ),
                                  ),
                                  if (_editingId != null)
                                    GestureDetector(
                                      onTap: _batalEdit,
                                      child: const Text(
                                        'Batal',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              EcoTextField(
                                controller: _namaController,
                                hintText: 'Nama Kategori (cth: Harga Umum)',
                              ),
                              const SizedBox(height: 14),
                              EcoTextField(
                                controller: _hargaController,
                                hintText: 'Harga (Rp./kg)',
                                keyboardType: TextInputType.number,
                              ),
                              const SizedBox(height: 22),
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: _simpanAtauTambah,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.deepGreen,
                                    foregroundColor: AppColors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(28),
                                    ),
                                  ),
                                  child: Text(
                                    _editingId != null ? 'SIMPAN' : 'TAMBAH',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
