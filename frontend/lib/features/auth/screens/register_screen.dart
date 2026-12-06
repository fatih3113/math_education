import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../core/errors/app_exceptions.dart';
import '../../../repositories/auth_repository.dart';
import '../../../services/api_service.dart';
import '../../../services/storage/storage_service.dart';
import '../../../widgets/math_text_field.dart';
import '../../../widgets/gradient_button.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  late final AuthRepository _authRepository;

  @override
  void initState() {
    super.initState();
    _initAndSetup();
  }

  Future<void> _initAndSetup() async {
    final storage = StorageService();
    await storage.init();
    _authRepository = AuthRepository(
      apiService: ApiService(storageService: storage),
      storageService: storage,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authRepository.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) context.go(AppRouter.home);
    } on NetworkException catch (e) {
      setState(() => _errorMessage = e.message);
    } on ServerException catch (e) {
      setState(() => _errorMessage = e.message);
    } catch (e) {
      setState(() => _errorMessage = 'Gagal mendaftar: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context),
                _buildFormCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 16),
      child: Column(
        children: [
          const Text('✏️', style: TextStyle(fontSize: 50))
              .animate()
              .scale(duration: 500.ms, curve: Curves.bounceOut),
          const SizedBox(height: 8),
          Text(
            'Bergabung Sekarang!',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn(delay: 200.ms),
          Text(
            'Buat akun dan mulai petualangan belajar',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontFamily: 'Nunito',
              fontSize: 13,
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  Widget _buildFormCard(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40),
          topRight: Radius.circular(40),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: AppColors.error, fontFamily: 'Nunito'),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn().shake(),

              MathTextField(
                controller: _nameController,
                label: 'Nama Lengkap',
                hint: 'Nama kamu',
                prefixIcon: Icons.person_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama harus diisi' : null,
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 16),

              MathTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'email@kamu.com',
                prefixIcon: Icons.email_rounded,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Email harus diisi';
                  if (!v.contains('@')) return 'Format email tidak valid';
                  return null;
                },
              ).animate().fadeIn(delay: 500.ms),
              const SizedBox(height: 16),

              MathTextField(
                controller: _passwordController,
                label: 'Password',
                hint: 'minimal 6 karakter',
                prefixIcon: Icons.lock_rounded,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Password harus diisi';
                  if (v.length < 6) return 'Password minimal 6 karakter';
                  return null;
                },
              ).animate().fadeIn(delay: 600.ms),
              const SizedBox(height: 16),

              MathTextField(
                controller: _confirmPasswordController,
                label: 'Konfirmasi Password',
                hint: 'ulangi password',
                prefixIcon: Icons.lock_outline_rounded,
                obscureText: _obscureConfirm,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirm ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                ),
                validator: (v) {
                  if (v != _passwordController.text) return 'Password tidak sama';
                  return null;
                },
              ).animate().fadeIn(delay: 700.ms),
              const SizedBox(height: 32),

              GradientButton(
                label: _isLoading ? 'Mendaftar...' : 'Daftar Sekarang! 🎉',
                onPressed: _isLoading ? null : _register,
                isLoading: _isLoading,
              ).animate().fadeIn(delay: 800.ms).scale(delay: 800.ms),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Sudah punya akun? ', style: TextStyle(color: AppColors.textSecondary, fontFamily: 'Nunito')),
                  GestureDetector(
                    onTap: () => context.go(AppRouter.login),
                    child: const Text(
                      'Masuk',
                      style: TextStyle(color: AppColors.primary, fontFamily: 'Nunito', fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 900.ms),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    ).animate().slideY(begin: 0.3, end: 0, delay: 100.ms, duration: 500.ms);
  }
}
