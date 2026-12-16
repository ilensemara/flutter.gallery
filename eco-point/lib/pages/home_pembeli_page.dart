import 'package:flutter/material.dart';
import '../data/eco_store.dart';
import '../theme/app_colors.dart';
import '../widgets/eco_widgets.dart';

/// Halaman Beranda POV Pembeli sesuai desain Figma MENU PEMBELI
/// Menampilkan Welcome Card (Hartono) + Grid 4 produk (Magot, Pupuk Organik, Pelet, Kompos)
class HomePembeliPage extends StatelessWidget {
  const HomePembeliPage({super.key});

  void _showProductDetail(BuildContext context, ProdukItem produk) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: EcoStore.instance,
          builder: (_, _) {
            final store = EcoStore.instance;
            final qty = store.keranjang[produk.id] ?? 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          produk.assetImage,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 90,
                            height: 90,
                            color: AppColors.softMintCard,
                            child: const Icon(
                              Icons.eco_rounded,
                              color: AppColors.deepGreen,
                              size: 40,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              produk.nama,
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDeep,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${EcoStore.formatRupiahShort(produk.hargaRp, withSpace: true)} / ${produk.satuan}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.deepGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${produk.rating} • ${produk.terjual} terjual',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textGray,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    produk.deskripsi,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (qty > 0) ...[
                        IconButton(
                          onPressed: () => store.kurangiKeranjang(produk.id),
                          icon: const Icon(
                            Icons.remove_circle_outline_rounded,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        Text(
                          '$qty',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        IconButton(
                          onPressed: () => store.tambahKeranjang(produk.id),
                          icon: const Icon(
                            Icons.add_circle_rounded,
                            color: AppColors.deepGreen,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              if (qty == 0) {
                                store.tambahKeranjang(produk.id);
                              }
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${produk.nama} ditambahkan ke keranjang!',
                                  ),
                                  backgroundColor: AppColors.deepGreen,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.deepGreen,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            child: Text(
                              qty == 0
                                  ? 'Tambah ke Keranjang'
                                  : 'Simpan ($qty item)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showCheckoutSheet(BuildContext context, String buyerName) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return AnimatedBuilder(
          animation: EcoStore.instance,
          builder: (_, _) {
            final store = EcoStore.instance;
            final entries = store.keranjang.entries.toList();

            return Padding(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Keranjang Belanja EcoPoin',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDeep,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (entries.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text('Keranjang masih kosong.'),
                      ),
                    )
                  else ...[
                    ...entries.map((entry) {
                      final produk = store.daftarProduk
                          .firstWhere((p) => p.id == entry.key);
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    produk.nama,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${EcoStore.formatRupiahShort(produk.hargaRp, withSpace: true)} x ${entry.value}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGray,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  store.kurangiKeranjang(produk.id),
                              icon: const Icon(
                                Icons.remove_circle_outline,
                                size: 20,
                                color: AppColors.deepGreen,
                              ),
                            ),
                            Text(
                              '${entry.value}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              onPressed: () => store.tambahKeranjang(produk.id),
                              icon: const Icon(
                                Icons.add_circle_rounded,
                                size: 20,
                                color: AppColors.deepGreen,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Bayar',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          EcoStore.formatRupiahShort(
                            store.totalHargaKeranjang,
                            withSpace: true,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.deepGreen,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final total = store.checkoutKeranjang(
                            namaPembeli: buyerName,
                          );
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Pesanan senilai ${EcoStore.formatRupiahShort(total, withSpace: true)} berhasil dibuat!',
                              ),
                              backgroundColor: AppColors.deepGreen,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.deepGreen,
                          foregroundColor: AppColors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        child: const Text(
                          'BELI SEKARANG',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: EcoStore.instance,
      builder: (context, _) {
        final store = EcoStore.instance;
        final session = store.session;
        final displayName =
            session != null && session.fullName.isNotEmpty
                ? session.fullName
                : 'Hartono';
        final cartCount = store.totalItemKeranjang;

        return Scaffold(
          backgroundColor: AppColors.primaryGreen,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header putih dengan Logo Horizontal EcoPoin
                Container(
                  width: double.infinity,
                  color: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: Image.asset(
                      'assets/images/logo_horizontal.png',
                      height: 46,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 115),
                    child: Column(
                      children: [
                        // Welcome Card Pembeli (Hartono) + POV Switcher
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceLight,
                            borderRadius: BorderRadius.circular(30),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.20),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              EcoAvatar(
                                localAsset: 'assets/images/avatar_hartono.png',
                                networkUrl: session?.imageUrl,
                                size: 58,
                                borderRadius: 29,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Welcome',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary
                                            .withValues(alpha: 0.6),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      displayName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const EcoRoleBadgeButton(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Grid 2x2 Produk EcoPoin sesuai Figma MENU PEMBELI
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: store.daftarProduk.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.74,
                          ),
                          itemBuilder: (context, index) {
                            final produk = store.daftarProduk[index];
                            final inCart = store.keranjang[produk.id] ?? 0;

                            return GestureDetector(
                              onTap: () => _showProductDetail(context, produk),
                              child: Container(
                                padding:
                                    const EdgeInsets.fromLTRB(12, 10, 12, 12),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.12),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Baris atas: Rating + ikon keranjang + tombol love
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star_outline_rounded,
                                          size: 16,
                                          color: AppColors.textSecondary,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          produk.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        const Spacer(),
                                        if (inCart > 0)
                                          Container(
                                            margin:
                                                const EdgeInsets.only(right: 6),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.softMintCard,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'x$inCart',
                                              style: const TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.deepGreen,
                                              ),
                                            ),
                                          ),
                                        GestureDetector(
                                          onTap: () =>
                                              store.toggleFavorite(produk.id),
                                          child: Icon(
                                            produk.isFavorite
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 18,
                                            color: produk.isFavorite
                                                ? const Color(0xFFEF4444)
                                                : AppColors.textGray,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),

                                    // Foto produk di tengah
                                    Expanded(
                                      child: Center(
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: Image.asset(
                                            produk.assetImage,
                                            fit: BoxFit.cover,
                                            width: double.infinity,
                                            errorBuilder: (_, _, _) =>
                                                Container(
                                              color: AppColors.softMintCard,
                                              child: const Center(
                                                child: Icon(
                                                  Icons.eco_rounded,
                                                  size: 46,
                                                  color: AppColors.deepGreen,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10),

                                    // Nama produk + Harga + Tombol '+' hijau bulat
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                produk.nama,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.textGray,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                EcoStore.formatRupiahShort(
                                                  produk.hargaRp,
                                                  withSpace: true,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 14.5,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.textDeep,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        GestureDetector(
                                          onTap: () {
                                            store.tambahKeranjang(produk.id);
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  '${produk.nama} ditambahkan ke keranjang',
                                                ),
                                                backgroundColor:
                                                    AppColors.deepGreen,
                                                duration: const Duration(
                                                  milliseconds: 900,
                                                ),
                                              ),
                                            );
                                          },
                                          child: Container(
                                            width: 30,
                                            height: 30,
                                            decoration: const BoxDecoration(
                                              color: AppColors.deepGreen,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.add_rounded,
                                              color: AppColors.white,
                                              size: 19,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),

                        // Banner keranjang jika sudah ada produk dipilih
                        if (cartCount > 0) ...[
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () =>
                                _showCheckoutSheet(context, displayName),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.limeYellow,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.shopping_bag_rounded,
                                    color: AppColors.deepGreen,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      '$cartCount item • ${EcoStore.formatRupiahShort(store.totalHargaKeranjang, withSpace: true)}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.deepGreen,
                                      ),
                                    ),
                                  ),
                                  const Text(
                                    'Checkout →',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.deepGreen,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
