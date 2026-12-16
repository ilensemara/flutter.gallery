import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Setor Sampah sesuai desain Figma node 1:1571
class SetorSampahPage extends StatefulWidget {
  final NasabahModel nasabah;

  const SetorSampahPage({super.key, required this.nasabah});

  @override
  State<SetorSampahPage> createState() => _SetorSampahPageState();
}

class _SetorSampahPageState extends State<SetorSampahPage> {
  final TextEditingController _beratController = TextEditingController();

  @override
  void dispose() {
    _beratController.dispose();
    super.dispose();
  }

  void _simpanSetoran() {
    final raw = _beratController.text.trim().replaceAll(',', '.');
    final double? berat = double.tryParse(raw);

    if (berat == null || berat <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan berat sampah (Kg) yang valid!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    EcoStore.instance.setorSampah(nasabah: widget.nasabah, beratKg: berat);
    _beratController.clear();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Berhasil menyimpan setor sampah ${EcoStore.formatKg(berat)} untuk ${widget.nasabah.nama}!',
        ),
        backgroundColor: AppColors.deepGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final riwayatNasabah = EcoStore.instance.transaksiList
            .where((t) =>
                t.namaNasabah.toLowerCase() ==
                widget.nasabah.nama.toLowerCase())
            .toList();
        final listDitampilkan = riwayatNasabah.isNotEmpty
            ? riwayatNasabah
            : EcoStore.instance.transaksiList.take(5).toList();

        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header putih
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: const Row(
                    children: [
                      EcoBackButton(),
                      SizedBox(width: 24),
                      Text(
                        'Setor Sampah',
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
                    child: Column(
                      children: [
                        // Bagian hijau: Kartu info nasabah + Kartu Timbangan Sampah
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
                          child: Column(
                            children: [
                              // Kartu mint info nasabah sesuai Figma
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.softMintCard,
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.14),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    EcoAvatar(
                                      localAsset: widget.nasabah.localAvatar,
                                      networkUrl: widget.nasabah.networkAvatar,
                                      size: 62,
                                      borderRadius: 31,
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'nasabah',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: AppColors.deepGreen
                                                  .withValues(alpha: 0.65),
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            widget.nasabah.nama,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 21,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.deepGreen,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'total sampah',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: AppColors.deepGreen
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          EcoStore.formatKg(
                                            widget.nasabah.totalSampahKg,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 21,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.deepGreen,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Kartu Timbangan Sampah (Putih)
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
                                    const Text(
                                      'Timbangan Sampah',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textGray,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    EcoTextField(
                                      controller: _beratController,
                                      hintText: 'Berat Sampah (Kg)',
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    const Divider(color: AppColors.border),
                                    const SizedBox(height: 14),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 54,
                                      child: ElevatedButton(
                                        onPressed: _simpanSetoran,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.deepGreen,
                                          foregroundColor: AppColors.white,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(28),
                                          ),
                                        ),
                                        child: const Text(
                                          'SIMPAN',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.8,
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

                        // Bottom sheet Transaksi Nasabah
                        Container(
                          width: double.infinity,
                          constraints: const BoxConstraints(minHeight: 360),
                          padding: const EdgeInsets.fromLTRB(22, 12, 22, 32),
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Container(
                                  width: 24,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade400,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Transaksi',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textDeep
                                      .withValues(alpha: 0.55),
                                ),
                              ),
                              const SizedBox(height: 10),
                              ...listDitampilkan.map(
                                (trx) => Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 42,
                                            height: 42,
                                            decoration: BoxDecoration(
                                              color: AppColors.white,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.receipt_long_rounded,
                                              color: AppColors.deepGreen,
                                              size: 22,
                                            ),
                                          ),
                                          const SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  trx.namaNasabah,
                                                  style: const TextStyle(
                                                    fontSize: 13.5,
                                                    fontWeight: FontWeight.w600,
                                                    color: AppColors.textDeep,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  trx.waktu,
                                                  style: TextStyle(
                                                    fontSize: 10.5,
                                                    color: AppColors.textDeep
                                                        .withValues(alpha: 0.5),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                EcoStore.formatKg(trx.beratKg),
                                                style: const TextStyle(
                                                  fontSize: 13.5,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textDeep,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                trx.keterangan,
                                                style: TextStyle(
                                                  fontSize: 10.5,
                                                  color: AppColors.textDeep
                                                      .withValues(alpha: 0.5),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    Divider(
                                      color: Colors.grey.shade300,
                                      height: 1,
                                    ),
                                  ],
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
