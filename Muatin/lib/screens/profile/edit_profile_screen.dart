import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/trip_provider.dart';
import '../../theme/muatin_theme.dart';
import '../../widgets/muatin_motion.dart';
import 'profile_screen.dart';

/// 25 Ubah profil dengan dukungan kamera, galeri/folder, dan avatar bawaan.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;
  final _picker = ImagePicker();

  late int _avatarIndex;
  String? _photoBase64;
  bool _clearPhoto = false;
  late double _bagasiLimit;
  late double _kabinLimit;
  String? _error;

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final tripProvider = context.read<TripProvider>();
    _nameController = TextEditingController(
      text: auth.currentUser?.name ?? '',
    );
    _avatarIndex = auth.currentUser?.avatarIndex ?? 0;
    _photoBase64 = auth.currentUser?.photoBase64;
    _bagasiLimit = tripProvider.defaultBagasiLimit;
    _kabinLimit = tripProvider.defaultKabinLimit;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() {
        _photoBase64 = base64Encode(bytes);
        _clearPhoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat mengakses kamera/galeri pada perangkat ini.'),
        ),
      );
    }
  }

  void _pickAvatar() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Ubah foto profil',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text('Ambil foto dengan Kamera'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Pilih dari Galeri / Folder'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImage(ImageSource.gallery);
                },
              ),
              if (_photoBase64 != null && _photoBase64!.isNotEmpty)
                ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: MuatinColors.adaptiveRedText(ctx),
                  ),
                  title: Text(
                    'Hapus foto kustom',
                    style: TextStyle(
                      color: MuatinColors.adaptiveRedText(ctx),
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      _photoBase64 = null;
                      _clearPhoto = true;
                    });
                    Navigator.pop(ctx);
                  },
                ),
              const Divider(height: 20),
              const Text(
                'Atau pilih avatar bawaan',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(
                  MuatinAvatar.presets.length,
                  (i) => Semantics(
                    button: true,
                    selected: _photoBase64 == null && _avatarIndex == i,
                    label: 'Pilih avatar ${i + 1}',
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _avatarIndex = i;
                          _photoBase64 = null;
                          _clearPhoto = true;
                        });
                        Navigator.pop(ctx);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _photoBase64 == null && _avatarIndex == i
                                ? MuatinColors.mintPrimary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: MuatinAvatar(avatarIndex: i, size: 54),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final auth = context.read<AuthProvider>();
    final tripProvider = context.read<TripProvider>();
    final err = auth.updateProfile(
      name: _nameController.text,
      avatarIndex: _avatarIndex,
      photoBase64: _photoBase64,
      clearPhoto: _clearPhoto && _photoBase64 == null,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    tripProvider.setDefaultBagasiLimit(_bagasiLimit);
    tripProvider.setDefaultKabinLimit(_kabinLimit);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil diperbarui.')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final useLbs = context.watch<TripProvider>().useLbs;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? MuatinColors.darkMuted : MuatinColors.sageMuted;

    return MuatinGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Row(
                  children: [
                    MuatinCircleButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 14),
                    const Text(
                      'Ubah profil',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Hero(
                            tag: 'user_avatar',
                            child: MuatinAvatar(
                              avatarIndex: _avatarIndex,
                              photoBase64: _photoBase64,
                              size: 80,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _pickAvatar,
                            icon: const Icon(
                              Icons.photo_camera_outlined,
                              size: 18,
                              color: MuatinColors.mintPrimary,
                            ),
                            label: const Text(
                              'Ganti foto',
                              style: TextStyle(
                                color: MuatinColors.mintPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    MuatinFadeSlideIn(
                      index: 0,
                      child: MuatinCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Nama',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: isDark
                                    ? MuatinColors.darkBgTop
                                    : Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: MuatinColors.cardBorder,
                                  ),
                                ),
                              ),
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 6),
                              Text(
                                _error!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: MuatinColors.adaptiveRedText(context),
                                ),
                              ),
                            ],
                            const SizedBox(height: 14),
                            const Text(
                              'Email',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? MuatinColors.darkBgBottom
                                    : const Color(0xFFF1ECE0),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isDark
                                      ? MuatinColors.darkCardBorder
                                      : MuatinColors.cardBorder,
                                ),
                              ),
                              child: Text(
                                auth.displayEmail,
                                style: TextStyle(color: muted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    MuatinFadeSlideIn(
                      index: 1,
                      child: MuatinCard(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _LimitRow(
                              label: 'Batas bagasi bawaan',
                              valueText: formatWeight(
                                _bagasiLimit,
                                useLbs: useLbs,
                                decimals: 0,
                              ),
                              onMinus: _bagasiLimit > 5
                                  ? () => setState(() => _bagasiLimit--)
                                  : null,
                              onPlus: _bagasiLimit < 45
                                  ? () => setState(() => _bagasiLimit++)
                                  : null,
                            ),
                            const Divider(height: 22),
                            _LimitRow(
                              label: 'Batas kabin bawaan',
                              valueText: formatWeight(
                                _kabinLimit,
                                useLbs: useLbs,
                                decimals: 0,
                              ),
                              onMinus: _kabinLimit > 2
                                  ? () => setState(() => _kabinLimit--)
                                  : null,
                              onPlus: _kabinLimit < 20
                                  ? () => setState(() => _kabinLimit++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
                    onPressed: _save,
                    child: const Text(
                      'Simpan perubahan',
                      style: TextStyle(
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
    );
  }
}

class _LimitRow extends StatelessWidget {
  final String label;
  final String valueText;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  const _LimitRow({
    required this.label,
    required this.valueText,
    this.onMinus,
    this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        _SmallStepperBtn(
          icon: Icons.remove,
          label: 'Kurangi $label',
          onTap: onMinus,
          isDark: isDark,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            valueText,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
        ),
        _SmallStepperBtn(
          icon: Icons.add,
          label: 'Tambah $label',
          onTap: onPlus,
          isDark: isDark,
        ),
      ],
    );
  }
}

class _SmallStepperBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool isDark;

  const _SmallStepperBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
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
          child: SizedBox(width: 32, height: 32, child: Icon(icon, size: 16)),
        ),
      ),
    );
  }
}
