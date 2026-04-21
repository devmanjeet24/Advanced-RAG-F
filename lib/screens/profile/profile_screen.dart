import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../config/constants.dart';
import '../../models/user_profile.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import '../auth/auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final p = await ApiService.getProfile();
      if (mounted) setState(() => _profile = p);
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _logout() async {
    await ApiService.clearToken();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const AuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.accent))
          : _buildContent(),
    );
  }

  Widget _buildContent() => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      children: [
        const SizedBox(height: 16),

        // ── Avatar ──
        _avatar(),
        const SizedBox(height: 20),

        Text(
          _profile?.username ?? 'User',
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _profile?.email ?? '',
          style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 36),

        // ── User info ──
        const SectionLabel('Account'),
        const SizedBox(height: 12),
        InfoCard(
          icon: Icons.mail_outline_rounded,
          label: 'Email',
          value: _profile?.email ?? '—',
        ),
        InfoCard(
          icon: Icons.person_outline_rounded,
          label: 'Username',
          value: _profile?.username ?? '—',
        ),

        const SizedBox(height: 24),

        // ── System info ──
        const SectionLabel('System'),
        const SizedBox(height: 12),
        _systemCard(),

        const SizedBox(height: 32),

        // ── Logout ──
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded, color: AppTheme.error, size: 18),
            label: const Text('Sign Out',
                style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.error, width: 1.2),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    ),
  );

  Widget _avatar() => Container(
    width: 88,
    height: 88,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppTheme.accent, Color(0xFF9C27B0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(26),
      boxShadow: [
        BoxShadow(
          color: AppTheme.accentGlow, blurRadius: 30,
          offset: const Offset(0, 8)),
      ],
    ),
    child: Center(
      child: Text(
        _profile?.initials ?? 'U',
        style: const TextStyle(
          color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800),
      ),
    ),
  );

  Widget _systemCard() => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: AppTheme.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppTheme.border),
    ),
    child: Column(
      children: [
        _row('LLM Model',   AppConfig.modelName),
        _row('Embeddings',  AppConfig.embedModel),
        _row('Vector DB',   AppConfig.vectorDB),
        _row('Database',    AppConfig.database),
        _row('Framework',   'FastAPI + Groq'),
      ],
    ),
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.textMuted, fontSize: 13)),
        Text(value,
            style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600)),
      ],
    ),
  );
}