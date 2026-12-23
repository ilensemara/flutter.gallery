import 'package:flutter/material.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../providers/trip_provider.dart';
import '../theme/muatin_theme.dart';

/// Bar progres kapasitas bagasi dengan animasi halus saat berat berubah.
class BagProgress extends StatelessWidget {
  final Bag bag;
  final List<Item> items;
  final double simulatedExtraKg;
  final bool useLbs;
  final double barHeight;

  const BagProgress({
    super.key,
    required this.bag,
    required this.items,
    this.simulatedExtraKg = 0.0,
    this.useLbs = false,
    this.barHeight = 10,
  });

  static Color colorForStatus(String status) {
    switch (status) {
      case 'kelebihan':
        return MuatinColors.redBar;
      case 'hampir penuh':
        return MuatinColors.amberBar;
      case 'aman':
      default:
        return MuatinColors.greenBar;
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = TripProvider.totalBerat(items) + simulatedExtraKg;
    final status = TripProvider.statusSetelahBeli(bag, items, simulatedExtraKg);
    final color = colorForStatus(status);
    final targetProgress = bag.limitKg > 0
        ? (total / bag.limitKg).clamp(0.0, 1.0)
        : 1.0;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: targetProgress),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(9999),
          child: SizedBox(
            height: barHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? MuatinColors.darkCardBorder
                      : MuatinColors.cardBorder,
                ),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: animatedValue,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(9999),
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
