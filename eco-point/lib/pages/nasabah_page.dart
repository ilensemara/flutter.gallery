import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';
import 'setor_sampah_page.dart';

/// Halaman Daftar Nasabah sesuai desain Figma node 1:655
/// Terintegrasi juga dengan API ReqRes (https://reqres.in/api/users) seperti di flutter_application_1
class NasabahPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const NasabahPage({super.key, this.onBackToHome});

  @override
  State<NasabahPage> createState() => _NasabahPageState();
}

class _NasabahPageState extends State<NasabahPage> {
  bool _showApiUsers = false;
  bool _isLoadingApi = false;

  Future<void> _loadApiUsers() async {
    setState(() => _isLoadingApi = true);
    final res = await EcoApiService.fetchNasabahFromApi();
    if (!mounted) return;
    EcoStore.instance.setApiNasabah(res.users, res.sourceLabel);
    setState(() => _isLoadingApi = false);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final List<NasabahModel> daftar =
            _showApiUsers && store.nasabahApi.isNotEmpty
                ? store.nasabahApi
                : store.nasabahLokal;

        return Scaffold(
          backgroundColor: AppColors.surfaceLight,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // AppBar Putih sesuai Figma
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
                  child: Row(
                    children: [
                      EcoBackButton(
                        onTap: widget.onBackToHome ??
                            () => Navigator.maybePop(context),
                      ),
                      const SizedBox(width: 24),
                      const Expanded(
                        child: Text(
                          'Nasabah',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sinkronkan API Nasabah',
                        onPressed: () {
                          setState(() => _showApiUsers = true);
                          _loadApiUsers();
                        },
                        icon: const Icon(
                          Icons.cloud_download_outlined,
                          color: AppColors.deepGreen,
                        ),
                      ),
                    ],
                  ),
                ),

                // Toggle sumber data: EcoPoin Lokal vs API ReqRes/DummyJSON
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: Row(
                    children: [
                      _sourceChip(
                        label: 'Nasabah Mitra',
                        selected: !_showApiUsers,
                        onTap: () => setState(() => _showApiUsers = false),
                      ),
                      const SizedBox(width: 10),
                      _sourceChip(
                        label: 'API Users (ReqRes)',
                        selected: _showApiUsers,
                        onTap: () {
                          setState(() => _showApiUsers = true);
                          if (store.nasabahApi.isEmpty) {
                            _loadApiUsers();
                          }
                        },
                      ),
                    ],
                  ),
                ),

                // Subheader Total orang
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _showApiUsers
                            ? 'Total ${daftar.length} orang (${store.apiNasabahSource})'
                            : 'Total 59 orang',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textDeep.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),

                // Daftar Nasabah
                Expanded(
                  child: _isLoadingApi
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: AppColors.deepGreen,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Memuat daftar nasabah dari API...',
                                style: TextStyle(
                                  color: AppColors.textGray,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.deepGreen,
                          onRefresh: _showApiUsers
                              ? _loadApiUsers
                              : () async {},
                          child: ListView.separated(
                            padding:
                                const EdgeInsets.fromLTRB(20, 4, 20, 110),
                            itemCount: daftar.length,
                            separatorBuilder: (_, _) => Divider(
                              color: Colors.grey.shade300,
                              height: 1,
                            ),
                            itemBuilder: (context, index) {
                              final nasabah = daftar[index];
                              return InkWell(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SetorSampahPage(nasabah: nasabah),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  child: Row(
                                    children: [
                                      EcoAvatar(
                                        localAsset: nasabah.localAvatar,
                                        networkUrl: nasabah.networkAvatar,
                                        size: 56,
                                        borderRadius: 16,
                                      ),
                                      const SizedBox(width: 18),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              nasabah.nama,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textDeep,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _showApiUsers
                                                  ? '${EcoStore.formatKg(nasabah.totalSampahKg)} • ${nasabah.email}'
                                                  : EcoStore.formatKg(
                                                      nasabah.totalSampahKg,
                                                    ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: AppColors.textDeep
                                                    .withValues(alpha: 0.55),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.textDeep,
                                        size: 22,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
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

  Widget _sourceChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.deepGreen : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            color: selected ? AppColors.deepGreen : AppColors.textGray,
          ),
        ),
      ),
    );
  }
}
