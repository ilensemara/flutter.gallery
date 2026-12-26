import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/bag.dart';
import '../models/item.dart';
import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../services/weather_service.dart';
import '../theme/muatin_theme.dart';
import 'trip_form_screen.dart';

/// 13 Cuaca dan saran bawaan & 14 Cuaca - offline sesuai desain Figma.
class WeatherScreen extends StatefulWidget {
  final Trip trip;
  final bool embeddedInTab;

  const WeatherScreen({
    super.key,
    required this.trip,
    this.embeddedInTab = false,
  });

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final _weatherService = WeatherService();
  bool _isLoading = false;
  String? _error;
  CurrentWeather? _current;
  List<DailyWeather> _forecasts = [];
  List<WeatherSuggestion> _suggestions = [];
  final Map<String, Item> _addedByName = {};

  @override
  void initState() {
    super.initState();
    if (widget.trip.hasCoordinates) {
      _loadWeather();
    }
  }

  @override
  void didUpdateWidget(covariant WeatherScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trip.id != widget.trip.id ||
        oldWidget.trip.latitude != widget.trip.latitude) {
      _current = null;
      _forecasts = [];
      _suggestions = [];
      _error = null;
      if (widget.trip.hasCoordinates) {
        _loadWeather();
      }
    }
  }

  Future<void> _loadWeather() async {
    if (!widget.trip.hasCoordinates) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final bundle = await _weatherService.getWeatherBundle(
        widget.trip.latitude!,
        widget.trip.longitude!,
      );
      if (!mounted) return;
      setState(() {
        _current = bundle.current;
        _forecasts = bundle.daily;
        _suggestions = WeatherService.buildSuggestions(bundle.daily);
      });
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _toggleSuggestion(WeatherSuggestion suggestion) async {
    final provider = context.read<TripProvider>();
    final existing = _addedByName[suggestion.itemName];
    if (existing != null) {
      await provider.deleteItem(existing);
      if (mounted) {
        setState(() => _addedByName.remove(suggestion.itemName));
      }
      return;
    }

    final bags = provider.bagsForTrip(widget.trip.id!);
    if (bags.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada tas di perjalanan ini. Buat tas dulu.'),
        ),
      );
      return;
    }

    Bag? targetBag = bags.first;
    if (bags.length > 1) {
      targetBag = await showModalBottomSheet<Bag>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Masukkan "${suggestion.itemName}" ke tas mana?',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              ...bags.map(
                (b) => ListTile(
                  leading: Icon(
                    b.type == Bag.typeKabin
                        ? Icons.backpack_outlined
                        : Icons.luggage,
                  ),
                  title: Text(b.name),
                  subtitle: Text('${b.typeLabel} · ${b.limitKg.toInt()} kg'),
                  onTap: () => Navigator.pop(ctx, b),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (targetBag == null || targetBag.id == null || !mounted) return;

    final saved = await provider.addItem(
      Item(
        bagId: targetBag.id!,
        name: suggestion.itemName,
        weightKg: suggestion.estimatedWeightKg,
        priority: suggestion.recommendedPriority,
      ),
    );
    if (!mounted) return;
    setState(() => _addedByName[suggestion.itemName] = saved);
  }

  String _formatDateRange(Trip trip) =>
      formatIndonesianDateRange(trip.startDate, trip.endDate);

  @override
  Widget build(BuildContext context) {
    final useLbs = context.watch<TripProvider>().useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    final body = ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        // Header
        Row(
          children: [
            if (!widget.embeddedInTab) ...[
              MuatinCircleButton(
                icon: Icons.arrow_back_rounded,
                onTap: () => Navigator.pop(context),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cuaca dan saran bawaan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  Text(
                    '${widget.trip.name} • ${_formatDateRange(widget.trip)}',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        if (!widget.trip.hasCoordinates)
          MuatinCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Icon(
                  Icons.location_off_outlined,
                  size: 54,
                  color: MuatinColors.mintPrimary,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Koordinat kota belum dipilih',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Edit perjalanan dan pilih kota tujuan agar prakiraan cuaca Open-Meteo dapat dimuat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: MuatinColors.mintPrimary,
                    foregroundColor: MuatinColors.forestDark,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TripFormScreen(trip: widget.trip),
                      ),
                    );
                  },
                  child: const Text(
                    'Pilih kota tujuan',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          )
        else if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 64),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_error != null)
          // 14 Cuaca - offline
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 150,
                    height: 116,
                    decoration: BoxDecoration(
                      color: isDark
                          ? MuatinColors.darkCardBg
                          : const Color(0xFFFDF3DF),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: isDark
                            ? MuatinColors.darkCardBorder
                            : MuatinColors.cardBorder,
                      ),
                    ),
                    child: Icon(
                      Icons.cloud_off_rounded,
                      size: 56,
                      color: muted,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Cuaca belum tersedia.\nPeriksa koneksimu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: MuatinColors.mintPrimary,
                      foregroundColor: MuatinColors.forestDark,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                    ),
                    onPressed: _loadWeather,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(
                      'Coba lagi',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_forecasts.isNotEmpty) ...[
          // Top Weather Card (13 Cuaca)
          MuatinCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.trip.destination,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            _current != null
                                ? '${_current!.conditionLabel} • Kelembapan ${_current!.humidityPercent}% • Angin ${_current!.windSpeedKmh.round()} km/j'
                                : 'Peluang hujan ${_forecasts.first.maxRainProb}%',
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          _current != null
                              ? (_current!.weatherCode == 0
                                  ? Icons.wb_sunny_rounded
                                  : _current!.weatherCode <= 48
                                      ? Icons.cloud_queue_rounded
                                      : Icons.umbrella_rounded)
                              : (_forecasts.first.maxRainProb >= 60
                                  ? Icons.umbrella_rounded
                                  : _forecasts.first.maxTempC >= 30
                                      ? Icons.wb_sunny_rounded
                                      : Icons.cloud_queue_rounded),
                          size: 30,
                          color: MuatinColors.mintPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(_current?.temperatureC ?? _forecasts.first.minTempC).round()}°',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _forecasts.take(5).map((day) {
                    return Column(
                      children: [
                        Text(
                          formatIndonesianDay(day.date),
                          style: TextStyle(fontSize: 11, color: muted),
                        ),
                        const SizedBox(height: 6),
                        Icon(
                          day.maxRainProb >= 60
                              ? Icons.grain_rounded
                              : day.maxTempC >= 30
                                  ? Icons.wb_sunny_outlined
                                  : Icons.cloud_outlined,
                          size: 20,
                          color: MuatinColors.mintPrimary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${day.maxTempC.round()}°',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text(
            'Saran bawaan',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (_suggestions.isEmpty)
            MuatinCard(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Cuaca terlihat bersahabat (tidak terlalu dingin, tidak terlalu panas, peluang hujan rendah).',
                style: TextStyle(color: muted),
              ),
            )
          else
            ..._suggestions.map((s) {
              final added = _addedByName.containsKey(s.itemName);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MuatinCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isDark
                              ? MuatinColors.darkBgTop
                              : MuatinColors.bgTop,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          s.itemName.toLowerCase().contains('payung')
                              ? Icons.umbrella_rounded
                              : s.itemName.toLowerCase().contains('jaket')
                                  ? Icons.checkroom_rounded
                                  : Icons.wb_sunny_outlined,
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
                              s.itemName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${formatWeight(s.estimatedWeightKg, useLbs: useLbs)} • ${s.reason}',
                              style: TextStyle(fontSize: 12, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (added)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: MuatinColors.greenBg,
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: const Text(
                                '✓ Ditambahkan',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: MuatinColors.greenText,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            GestureDetector(
                              onTap: () => _toggleSuggestion(s),
                              child: Text(
                                'Urungkan',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: muted,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: MuatinColors.mintPrimary,
                            foregroundColor: MuatinColors.forestDark,
                            shape: const StadiumBorder(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                          ),
                          onPressed: () => _toggleSuggestion(s),
                          child: const Text(
                            'Tambah',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ],
    );

    if (widget.embeddedInTab) return body;

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(child: body),
      ),
    );
  }
}
