import 'package:flutter/material.dart';

import '../models/item.dart';
import '../theme/muatin_theme.dart';

/// Kartu item bawaan / rencana beli sesuai desain Figma 06 Detail koper.
class ItemTile extends StatelessWidget {
  final Item item;
  final String? bagLabel;
  final bool useLbs;
  final bool highlightRemoval;
  final ValueChanged<bool?>? onTogglePacked;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ItemTile({
    super.key,
    required this.item,
    this.bagLabel,
    this.useLbs = false,
    this.highlightRemoval = false,
    this.onTogglePacked,
    this.onTap,
    this.onDelete,
  });

  IconData _iconForName(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('sepatu') || lower.contains('sandal')) {
      return Icons.hiking_rounded;
    }
    if (lower.contains('pakaian') ||
        lower.contains('baju') ||
        lower.contains('kaus') ||
        lower.contains('jaket') ||
        lower.contains('celana')) {
      return Icons.checkroom_rounded;
    }
    if (lower.contains('skincare') ||
        lower.contains('sabun') ||
        lower.contains('tabir')) {
      return Icons.spa_outlined;
    }
    if (lower.contains('oleh') ||
        lower.contains('mochi') ||
        lower.contains('kue')) {
      return Icons.card_giftcard_rounded;
    }
    if (lower.contains('payung') || lower.contains('hujan')) {
      return Icons.umbrella_rounded;
    }
    if (lower.contains('charger') ||
        lower.contains('adaptor') ||
        lower.contains('laptop')) {
      return Icons.electrical_services_rounded;
    }
    return Icons.inventory_2_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('item_${item.id ?? item.name}_${item.weightKg}'),
        direction: onDelete != null
            ? DismissDirection.endToStart
            : DismissDirection.none,
        confirmDismiss: (_) async {
          onDelete?.call();
          return false;
        },
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: MuatinColors.redText,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline, color: Colors.white),
              SizedBox(height: 2),
              Text(
                'Hapus',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        child: MuatinCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          color: highlightRemoval
              ? MuatinColors.redBg.withValues(alpha: 0.7)
              : null,
          borderColor: highlightRemoval ? MuatinColors.redBar : null,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isDark
                      ? MuatinColors.darkBgTop
                      : MuatinColors.bgTop.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _iconForName(item.name),
                  size: 20,
                  color: isDark
                      ? MuatinColors.mintPrimary
                      : MuatinColors.forestDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        decoration: item.isPacked
                            ? TextDecoration.lineThrough
                            : null,
                        color: item.isPacked ? muted : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: item.isPlannedBuy
                                ? MuatinColors.amberBg
                                : MuatinColors.greenBg,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Text(
                            item.kindLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: item.isPlannedBuy
                                  ? MuatinColors.amberText
                                  : MuatinColors.greenText,
                            ),
                          ),
                        ),
                        Text(
                          bagLabel != null
                              ? '${item.priorityLabel} • $bagLabel'
                              : item.priorityLabel,
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                formatWeight(item.weightKg, useLbs: useLbs),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                toggled: item.isPacked,
                label: 'Tandai ${item.name} sudah dikemas',
                child: GestureDetector(
                  onTap: () => onTogglePacked?.call(!item.isPacked),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: item.isPacked
                          ? MuatinColors.mintPrimary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: item.isPacked
                            ? MuatinColors.mintPrimary
                            : MuatinColors.cardBorder,
                        width: 1.5,
                      ),
                    ),
                    child: item.isPacked
                        ? const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
