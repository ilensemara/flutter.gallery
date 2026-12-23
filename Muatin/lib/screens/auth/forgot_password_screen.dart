import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/muatin_theme.dart';
import '../../widgets/muatin_motion.dart';

/// 22 Lupa password & 23 Lupa password - terkirim sesuai desain Figma.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  String? _error;
  bool _sent = false;
  int _shakeTrigger = 0;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _sendReset() {
    final err = context.read<AuthProvider>().sendPasswordReset(
          _emailController.text,
        );
    if (err != null) {
      setState(() {
        _error = err;
        _shakeTrigger++;
      });
      return;
    }
    setState(() {
      _error = null;
      _sent = true;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.96, end: 1.0)
                              .animate(anim),
                          child: child,
                        ),
                      ),
                      child: _sent
                          ? _buildSentState(context, muted)
                          : _buildFormState(context, isDark, muted),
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

  Widget _buildFormState(BuildContext context, bool isDark, Color muted) {
    return Column(
      key: const ValueKey('reset_form'),
      children: [
        Container(
          width: 140,
          height: 110,
          decoration: BoxDecoration(
            color: isDark ? MuatinColors.darkCardBg : const Color(0xFFD6EFF8),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.mark_email_read_outlined,
            size: 56,
            color: MuatinColors.mintPrimary,
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Atur ulang password',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Masukkan emailmu untuk menerima tautan pemulihan password.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: muted),
        ),
        const SizedBox(height: 20),
        MuatinShake(
          shakeTrigger: _shakeTrigger,
          child: MuatinCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Email',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'rina@muatin.com',
                    filled: true,
                    fillColor: isDark ? MuatinColors.darkBgTop : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(
                        color: _error != null
                            ? MuatinColors.redBar
                            : MuatinColors.cardBorder,
                      ),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: MuatinColors.redText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  height: 50,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: MuatinColors.mintPrimary,
                      foregroundColor: MuatinColors.forestDark,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _sendReset,
                    child: const Text(
                      'Kirim tautan',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSentState(BuildContext context, Color muted) {
    return Column(
      key: const ValueKey('reset_sent'),
      children: [
        Container(
          width: 140,
          height: 110,
          decoration: BoxDecoration(
            color: const Color(0xFFDDF3E6),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.outgoing_mail,
            size: 56,
            color: MuatinColors.greenText,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: MuatinColors.greenBg,
            borderRadius: BorderRadius.circular(9999),
          ),
          child: const Text(
            '✓ Terkirim',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: MuatinColors.greenText,
            ),
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Tautan terkirim',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Cek kotak masuk atau folder spam emailmu.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: muted),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: MuatinColors.mintPrimary,
              foregroundColor: MuatinColors.forestDark,
              shape: const StadiumBorder(),
            ),
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Kembali ke masuk',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
