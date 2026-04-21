import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/api_service.dart';
import '../../widgets/common_widgets.dart';
import '../home_shell.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  bool _isLogin = true;
  bool _loading = false;
  bool _obscure = true;

  late final AnimationController _anim;
  late final Animation<double> _fade;

  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _userCtrl  = TextEditingController();

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _anim, curve: Curves.easeOut);
    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _userCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email    = _emailCtrl.text.trim();
    final password = _passCtrl.text;
    final username = _userCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Email aur password required hai');
      return;
    }

    setState(() => _loading = true);
    try {
      if (!_isLogin) {
        if (username.isEmpty) {
          _showError('Username required hai');
          return;
        }
        await ApiService.register(email, password, username);
      }
      await ApiService.login(email, password);
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeShell()),
        );
      }
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg.replaceAll('Exception: ', '')),
      backgroundColor: AppTheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.3, -0.5),
            radius: 1.2,
            colors: [Color(0xFF1A1040), AppTheme.bg],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fade,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // ── Logo ──
                  Row(
                    children: [
                      const NexusLogo(size: 44),
                      const SizedBox(width: 12),
                      const Text(
                        'Nexus AI',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 56),

                  Text(
                    _isLogin ? 'Welcome back' : 'Create account',
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isLogin
                        ? 'Apne Nexus workspace mein sign in karo'
                        : 'Aaj se apna AI journey shuru karo',
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 15),
                  ),

                  const SizedBox(height: 40),

                  // ── Fields ──
                  if (!_isLogin) ...[
                    _label('Username'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _userCtrl,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: const InputDecoration(
                        hintText: 'Apna naam',
                        prefixIcon: Icon(Icons.person_outline_rounded,
                            color: AppTheme.textMuted),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  _label('Email'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'you@example.com',
                      prefixIcon: Icon(Icons.mail_outline_rounded,
                          color: AppTheme.textMuted),
                    ),
                  ),

                  const SizedBox(height: 20),
                  _label('Password'),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _passCtrl,
                    obscureText: _obscure,
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: '••••••••',
                      prefixIcon: const Icon(Icons.lock_outline_rounded,
                          color: AppTheme.textMuted),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: AppTheme.textMuted,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    onSubmitted: (_) => _submit(),
                  ),

                  const SizedBox(height: 32),

                  LoadingButton(
                    loading: _loading,
                    label: _isLogin ? 'Sign In' : 'Account Banao',
                    onPressed: _submit,
                  ),

                  const SizedBox(height: 24),

                  Center(
                    child: GestureDetector(
                      onTap: () => setState(() => _isLogin = !_isLogin),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 15),
                          children: [
                            TextSpan(
                              text: _isLogin
                                  ? 'Account nahi hai? '
                                  : 'Pehle se account hai? ',
                            ),
                            TextSpan(
                              text: _isLogin ? 'Sign up karo' : 'Sign in karo',
                              style: const TextStyle(
                                color: AppTheme.accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      color: AppTheme.textSecondary,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.3,
    ),
  );
}