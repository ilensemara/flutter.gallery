import 'package:flutter/material.dart';

/// Palet warna dan tema resmi Muatin sesuai desain Figma.
class MuatinColors {
  static const Color bgTop = Color(0xFFD6EFF8);
  static const Color bgBottom = Color(0xFFFBF7EC);
  static const Color cardBg = Color(0xFFFBF7EC);
  static const Color cardBorder = Color(0xFFE5E0D0);
  static const Color forestDark = Color(0xFF14342B);
  static const Color sageMuted = Color(0xFF5B6B64);
  static const Color mintPrimary = Color(0xFF1FBF8F);

  static const Color greenBar = Color(0xFF2EAF6B);
  static const Color greenBg = Color(0xFFDDF3E6);
  static const Color greenText = Color(0xFF17623F);

  static const Color amberBar = Color(0xFFF5A524);
  static const Color amberBg = Color(0xFFFDF0D3);
  static const Color amberText = Color(0xFF7A4B05);

  static const Color redBar = Color(0xFFE5484D);
  static const Color redBg = Color(0xFFFCE3E3);
  static const Color redText = Color(0xFF8E2424);
  static const Color darkRedText = Color(0xFFFF8A8A);

  static Color adaptiveRedText(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkRedText : redText;

  // Dark mode equivalents
  static const Color darkBgTop = Color(0xFF0E201C);
  static const Color darkBgBottom = Color(0xFF152924);
  static const Color darkCardBg = Color(0xFF1A332C);
  static const Color darkCardBorder = Color(0xFF2A4A41);
  static const Color darkText = Color(0xFFF3F7F4);
  static const Color darkMuted = Color(0xFFA7BDB4);
}

class MuatinTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: MuatinColors.mintPrimary,
        primary: MuatinColors.mintPrimary,
        onPrimary: MuatinColors.forestDark,
        surface: MuatinColors.cardBg,
        onSurface: MuatinColors.forestDark,
      ),
      scaffoldBackgroundColor: Colors.transparent,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: MuatinColors.forestDark,
        displayColor: MuatinColors.forestDark,
      ),
    );
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: MuatinColors.mintPrimary,
        brightness: Brightness.dark,
        primary: MuatinColors.mintPrimary,
        onPrimary: MuatinColors.forestDark,
        surface: MuatinColors.darkCardBg,
        onSurface: MuatinColors.darkText,
      ),
      scaffoldBackgroundColor: Colors.transparent,
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: MuatinColors.darkText,
        displayColor: MuatinColors.darkText,
      ),
    );
  }
}

/// Latar belakang gradasi khas Muatin (#D6EFF8 -> #FBF7EC).
class MuatinGradientBackground extends StatelessWidget {
  final Widget child;

  const MuatinGradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [MuatinColors.darkBgTop, MuatinColors.darkBgBottom]
              : const [MuatinColors.bgTop, MuatinColors.bgBottom],
        ),
      ),
      child: child,
    );
  }
}

/// Kartu standar Muatin dengan radius 24, border tipis, bayangan lembut,
/// dan efek tekan spring-scale jika interaktif.
class MuatinCard extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  const MuatinCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(17),
    this.color,
    this.borderColor,
    this.onTap,
  });

  @override
  State<MuatinCard> createState() => _MuatinCardState();
}

class _MuatinCardState extends State<MuatinCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg =
        widget.color ?? (isDark ? MuatinColors.darkCardBg : MuatinColors.cardBg);
    final border =
        widget.borderColor ??
        (isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder);

    final box = AnimatedScale(
      scale: (_pressed && widget.onTap != null) ? 0.975 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: border),
          boxShadow: isDark
              ? null
              : [
                  BoxShadow(
                    color: MuatinColors.forestDark.withValues(alpha: 0.06),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                    spreadRadius: -4,
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: widget.onTap != null
                ? (_) => setState(() => _pressed = true)
                : null,
            onTapUp: widget.onTap != null
                ? (_) => setState(() => _pressed = false)
                : null,
            onTapCancel: widget.onTap != null
                ? () => setState(() => _pressed = false)
                : null,
            borderRadius: BorderRadius.circular(24),
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
    return box;
  }
}

/// Tombol ikon melingkar 44x44 (kembali / pengaturan).
class MuatinCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;

  const MuatinCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final btn = Semantics(
      button: true,
      label: tooltip ?? (icon == Icons.arrow_back_rounded ? 'Kembali' : 'Tombol'),
      child: Material(
        color: isDark ? MuatinColors.darkCardBg : Colors.white,
        shape: CircleBorder(
          side: BorderSide(
            color:
                isDark ? MuatinColors.darkCardBorder : MuatinColors.cardBorder,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: isDark ? MuatinColors.darkText : MuatinColors.forestDark,
            ),
          ),
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: btn) : btn;
  }
}

/// Badge status Aman / Hampir penuh / Kelebihan sesuai Figma.
class MuatinStatusPill extends StatelessWidget {
  final String status;

  const MuatinStatusPill({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final IconData icon;
    final String label;

    switch (status) {
      case 'kelebihan':
        bg = MuatinColors.redBg;
        fg = MuatinColors.redText;
        icon = Icons.error_outline_rounded;
        label = 'Kelebihan';
        break;
      case 'hampir penuh':
        bg = MuatinColors.amberBg;
        fg = MuatinColors.amberText;
        icon = Icons.warning_amber_rounded;
        label = 'Hampir penuh';
        break;
      case 'aman':
      default:
        bg = MuatinColors.greenBg;
        fg = MuatinColors.greenText;
        icon = Icons.check_circle_outline_rounded;
        label = 'Aman';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              height: 1.33,
            ),
          ),
        ],
      ),
    );
  }
}

/// Format angka berat dengan koma ala Indonesia (misal: 4,2 kg atau 9,3 lb).
String formatWeight(double kg, {bool useLbs = false, int decimals = 1}) {
  final value = useLbs ? kg * 2.20462 : kg;
  final effectiveDecimals = useLbs && decimals == 0 ? 1 : decimals;
  final unit = useLbs ? 'lb' : 'kg';
  final formatted =
      value.toStringAsFixed(effectiveDecimals).replaceAll('.', ',');
  return '$formatted $unit';
}

const List<String> _idMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agt',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

const List<String> _idDays = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

String formatIndonesianDate(DateTime date) =>
    '${date.day} ${_idMonths[date.month - 1]} ${date.year}';

String formatIndonesianDateRange(DateTime start, DateTime end) =>
    '${formatIndonesianDate(start)} – ${formatIndonesianDate(end)}';

String formatIndonesianDay(DateTime date) => _idDays[date.weekday - 1];

/// Helper memilih ilustrasi tujuan berdasarkan nama kota.
String? destinationAssetFor(String destination) {
  final lower = destination.toLowerCase();
  if (lower.contains('osaka') ||
      lower.contains('tokyo') ||
      lower.contains('jepang') ||
      lower.contains('japan')) {
    return 'assets/images/trip_osaka.png';
  }
  if (lower.contains('bali') ||
      lower.contains('denpasar') ||
      lower.contains('ubud')) {
    return 'assets/images/trip_bali.png';
  }
  if (lower.contains('singap')) {
    return 'assets/images/trip_singapore.png';
  }
  return null;
}

/// Banner foto destinasi: memakai foto real-time dari Wikipedia jika ada,
/// aset lokal sebagai fallback kota populer, atau gradasi dengan nama kota.
class DestinationBanner extends StatelessWidget {
  final String destination;
  final String? imageUrl;
  final double height;

  const DestinationBanner({
    super.key,
    required this.destination,
    this.imageUrl,
    this.height = 120,
  });

  Widget _fallback() {
    final asset = destinationAssetFor(destination);
    if (asset != null) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: Image.asset(asset, fit: BoxFit.cover),
      );
    }
    return Container(
      height: height,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFCDEEF9), Color(0xFFE0F5EC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.public_rounded,
              size: 36,
              color: MuatinColors.mintPrimary,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                destination,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: MuatinColors.forestDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url != null && url.isNotEmpty) {
      return SizedBox(
        height: height,
        width: double.infinity,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(),
        ),
      );
    }
    return _fallback();
  }
}
