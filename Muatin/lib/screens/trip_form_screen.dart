import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/trip.dart';
import '../providers/trip_provider.dart';
import '../services/weather_service.dart';
import '../theme/muatin_theme.dart';

/// 05 Perjalanan baru / Edit perjalanan sesuai desain Figma.
class TripFormScreen extends StatefulWidget {
  final Trip? trip;

  const TripFormScreen({super.key, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weatherService = WeatherService();

  late final TextEditingController _nameController;
  late final TextEditingController _destinationController;

  late DateTime _startDate;
  late DateTime _endDate;
  double? _latitude;
  double? _longitude;
  String? _imageUrl;
  Timer? _debounce;

  late double _bagasiLimit;
  late double _kabinLimit;

  bool _isSearchingCity = false;
  String? _citySearchError;
  List<CitySearchResult> _cityResults = [];
  bool _isSaving = false;

  bool get _isEdit => widget.trip != null;

  static const List<({String label, String display, double lat, double lon})>
      _quickCities = [
    (label: 'Osaka', display: 'Osaka, Jepang', lat: 34.6937, lon: 135.5023),
    (label: 'Tokyo', display: 'Tokyo, Jepang', lat: 35.6762, lon: 139.6503),
    (label: 'Singapura', display: 'Singapura', lat: 1.3521, lon: 103.8198),
    (label: 'Bali', display: 'Bali, Indonesia', lat: -8.3405, lon: 115.0920),
  ];

  @override
  void initState() {
    super.initState();
    final t = widget.trip;
    final provider = context.read<TripProvider>();
    _nameController = TextEditingController(text: t?.name ?? '');
    _destinationController = TextEditingController(text: t?.destination ?? '');
    _startDate = t?.startDate ?? DateTime.now();
    _endDate = t?.endDate ?? DateTime.now().add(const Duration(days: 6));
    _latitude = t?.latitude;
    _longitude = t?.longitude;
    _imageUrl = t?.imageUrl;
    _bagasiLimit = provider.defaultBagasiLimit;
    _kabinLimit = provider.defaultKabinLimit;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameController.dispose();
    _destinationController.dispose();
    super.dispose();
  }

  Future<void> _searchCities() async {
    final query = _destinationController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _citySearchError = 'Ketik nama kota terlebih dahulu.';
        _cityResults = [];
      });
      return;
    }

    setState(() {
      _isSearchingCity = true;
      _citySearchError = null;
      _cityResults = [];
    });

    try {
      final results = await _weatherService.searchCities(query);
      if (!mounted) return;
      setState(() {
        _cityResults = results;
        if (results.isEmpty) {
          _citySearchError =
              'Kota "$query" tidak ditemukan. Anda tetap bisa menyimpan secara manual.';
        }
      });
    } on WeatherException catch (e) {
      if (!mounted) return;
      setState(() => _citySearchError = e.message);
    } finally {
      if (mounted) setState(() => _isSearchingCity = false);
    }
  }

  Future<void> _pickDate({required bool isStart}) async {
    final initial = isStart ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = picked.isBefore(_startDate) ? _startDate : picked;
      }
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final rawDest = _destinationController.text.trim();
      var resolvedDest = rawDest;
      var lat = _latitude;
      var lon = _longitude;
      var imgUrl = _imageUrl;

      // Auto-geocode jika pengguna mengetik kota/negara tanpa memilih dari dropdown
      if (lat == null || lon == null) {
        try {
          final results = await _weatherService.searchCities(rawDest);
          if (results.isNotEmpty) {
            final top = results.first;
            resolvedDest = top.displayName;
            lat = top.latitude;
            lon = top.longitude;
          }
        } catch (_) {}
      }

      // Ambil foto destinasi otomatis jika belum ada aset lokal populer
      if ((imgUrl == null || imgUrl.isEmpty) &&
          destinationAssetFor(resolvedDest) == null) {
        imgUrl = await _weatherService.fetchDestinationImageUrl(resolvedDest);
      }

      if (!mounted) return;
      final provider = context.read<TripProvider>();
      final trip = Trip(
        id: widget.trip?.id,
        name: _nameController.text.trim(),
        destination: resolvedDest,
        latitude: lat,
        longitude: lon,
        imageUrl: imgUrl,
        startDate: _startDate,
        endDate: _endDate,
      );

      if (_isEdit) {
        await provider.updateTrip(trip);
      } else {
        await provider.addTrip(
          trip,
          defaultBagasiLimit: _bagasiLimit,
          defaultKabinLimit: _kabinLimit,
        );
      }
      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Row(
                    children: [
                      MuatinCircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        _isEdit ? 'Edit perjalanan' : 'Perjalanan baru',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      MuatinCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nama perjalanan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _nameController,
                              decoration: _inputDecoration(
                                context,
                                hint: 'Liburan Osaka',
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Isi nama perjalanan dulu'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Kota tujuan',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _destinationController,
                              decoration: _inputDecoration(
                                context,
                                hint: 'Osaka, Jepang',
                                suffixIcon: IconButton(
                                  icon: _isSearchingCity
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.location_on_outlined),
                                  onPressed:
                                      _isSearchingCity ? null : _searchCities,
                                  tooltip: 'Cari koordinat kota',
                                ),
                              ),
                              onChanged: (value) {
                                if (_latitude != null ||
                                    _longitude != null ||
                                    _imageUrl != null) {
                                  setState(() {
                                    _latitude = null;
                                    _longitude = null;
                                    _imageUrl = null;
                                  });
                                }
                                _debounce?.cancel();
                                if (value.trim().length >= 2) {
                                  _debounce = Timer(
                                    const Duration(milliseconds: 500),
                                    _searchCities,
                                  );
                                } else {
                                  setState(() {
                                    _cityResults = [];
                                    _citySearchError = null;
                                  });
                                }
                              },
                              onFieldSubmitted: (_) => _searchCities(),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Isi kota tujuan dulu'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _quickCities.map((c) {
                                final isSelected = _destinationController.text
                                    .toLowerCase()
                                    .contains(c.label.toLowerCase());
                                return GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _destinationController.text = c.display;
                                      _latitude = c.lat;
                                      _longitude = c.lon;
                                      _cityResults = [];
                                      _citySearchError = null;
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? MuatinColors.greenBg
                                          : (isDark
                                              ? MuatinColors.darkBgTop
                                              : Colors.white),
                                      borderRadius: BorderRadius.circular(9999),
                                      border: Border.all(
                                        color: isSelected
                                            ? MuatinColors.mintPrimary
                                            : (isDark
                                                ? MuatinColors.darkCardBorder
                                                : MuatinColors.cardBorder),
                                      ),
                                    ),
                                    child: Text(
                                      c.label,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? MuatinColors.greenText
                                            : muted,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            if (_citySearchError != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                _citySearchError!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: MuatinColors.amberText,
                                ),
                              ),
                            ],
                            if (_cityResults.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? MuatinColors.darkBgTop
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: MuatinColors.cardBorder,
                                  ),
                                ),
                                child: Column(
                                  children: _cityResults.map((city) {
                                    return ListTile(
                                      dense: true,
                                      title: Text(city.displayName),
                                      onTap: () {
                                        setState(() {
                                          _destinationController.text =
                                              city.displayName;
                                          _latitude = city.latitude;
                                          _longitude = city.longitude;
                                          _cityResults = [];
                                        });
                                      },
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Tanggal pergi',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _DateBox(
                                        text: formatIndonesianDate(_startDate),
                                        onTap: () => _pickDate(isStart: true),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Tanggal pulang',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      _DateBox(
                                        text: formatIndonesianDate(_endDate),
                                        onTap: () => _pickDate(isStart: false),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (!_isEdit) ...[
                        const SizedBox(height: 16),
                        MuatinCard(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _StepperRow(
                                title: 'Batas bagasi',
                                subtitle: 'Koper tercatat',
                                valueText: '${_bagasiLimit.toInt()} kg',
                                onMinus: _bagasiLimit > 5
                                    ? () => setState(() => _bagasiLimit -= 1)
                                    : null,
                                onPlus: _bagasiLimit < 45
                                    ? () => setState(() => _bagasiLimit += 1)
                                    : null,
                              ),
                              const Divider(height: 24),
                              _StepperRow(
                                title: 'Batas kabin',
                                subtitle: 'Tas bawa ke pesawat',
                                valueText: '${_kabinLimit.toInt()} kg',
                                onMinus: _kabinLimit > 2
                                    ? () => setState(() => _kabinLimit -= 1)
                                    : null,
                                onPlus: _kabinLimit < 20
                                    ? () => setState(() => _kabinLimit += 1)
                                    : null,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline_rounded,
                                    size: 14,
                                    color: muted,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Cek aturan maskapaimu.',
                                    style: TextStyle(fontSize: 12, color: muted),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Bottom CTA
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: MuatinColors.mintPrimary,
                        foregroundColor: MuatinColors.forestDark,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: _isSaving ? null : _save,
                      child: Text(
                        _isEdit ? 'Simpan perubahan' : 'Buat perjalanan',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(
    BuildContext context, {
    required String hint,
    Widget? suffixIcon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: isDark ? MuatinColors.darkBgTop : Colors.white,
      suffixIcon: suffixIcon,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color:
              isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color:
              isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
        ),
      ),
    );
  }
}

class _DateBox extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _DateBox({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? MuatinColors.darkBgTop : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String valueText;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _StepperRow({
    required this.title,
    required this.subtitle,
    required this.valueText,
    this.onMinus,
    this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(subtitle, style: TextStyle(fontSize: 12, color: muted)),
            ],
          ),
        ),
        _RoundStepperBtn(
          icon: Icons.remove,
          label: 'Kurangi $title',
          onTap: onMinus,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            valueText,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
        ),
        _RoundStepperBtn(
          icon: Icons.add,
          label: 'Tambah $title',
          onTap: onPlus,
        ),
      ],
    );
  }
}

class _RoundStepperBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _RoundStepperBtn({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: isDark ? MuatinColors.darkBgTop : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color:
                isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(width: 34, height: 34, child: Icon(icon, size: 18)),
        ),
      ),
    );
  }
}
