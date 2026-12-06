import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../models/user_model.dart';
import '../../../repositories/auth_repository.dart';
import '../../../services/api_service.dart';
import '../../../services/storage/storage_service.dart';
import '../../../widgets/gradient_button.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _isLoading = true;
  bool _isEditing = false;
  final _nameController = TextEditingController();
  late final StorageService _storage;
  late final AuthRepository _authRepo;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _loadUser();
  }

  Future<void> _loadUser() async {
    await _storage.init();
    _user = await _storage.getUser();
    if (_user != null) _nameController.text = _user!.name;
    final apiService = ApiService(storageService: _storage);
    _authRepo = AuthRepository(apiService: apiService, storageService: _storage);
    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Keluar? 👋'),
        content: const Text('Apakah kamu yakin ingin keluar dari Math Buddy?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _authRepo.logout();
      if (mounted) context.go(AppRouter.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _buildUserCard(),
                      const SizedBox(height: 20),
                      _buildStatsCard(),
                      const SizedBox(height: 20),
                      _buildMenuItems(),
                      const SizedBox(height: 24),
                      _buildLogoutButton(),
                      const SizedBox(height: 40),
                    ]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: const Text('Profil Saya',
          style: TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        background: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
      ),
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => context.go(AppRouter.home),
      ),
      actions: [
        IconButton(
          icon: Icon(_isEditing ? Icons.check_rounded : Icons.edit_rounded, color: Colors.white),
          onPressed: () {
            if (_isEditing && _nameController.text.trim().isNotEmpty) {
              setState(() {
                _user = _user?.copyWith(name: _nameController.text.trim());
                _isEditing = false;
              });
              if (_user != null) _storage.saveUser(_user!);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Profil tersimpan! ✅')),
              );
            } else {
              setState(() => _isEditing = !_isEditing);
            }
          },
        ),
      ],
    );
  }

  Widget _buildUserCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          // Avatar
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, spreadRadius: 2)],
            ),
            child: Center(
              child: Text(
                _user?.name.isNotEmpty == true ? _user!.name[0].toUpperCase() : '👦',
                style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.w800),
              ),
            ),
          ).animate().scale(duration: 500.ms, curve: Curves.bounceOut),
          const SizedBox(height: 16),
          // Name
          if (_isEditing)
            TextField(
              controller: _nameController,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'Nunito',
              ),
              decoration: InputDecoration(
                hintText: 'Nama kamu',
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            )
          else
            Text(
              _user?.name ?? 'Nama Pengguna',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          const SizedBox(height: 6),
          Text(
            _user?.email ?? '',
            style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'Nunito', fontSize: 14),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '🎯 Level ${_user?.currentLevel ?? 1}',
              style: const TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.08), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Statistik', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildProfileStat('⭐', 'Total Poin', '${_user?.totalScore ?? 0}', AppColors.accent)),
              const SizedBox(width: 12),
              Expanded(child: _buildProfileStat('✅', 'Soal Benar', '${_user?.totalCorrect ?? 0}', AppColors.success)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildProfileStat('📚', 'Total Soal', '${_user?.totalQuestions ?? 0}', AppColors.primary)),
              const SizedBox(width: 12),
              Expanded(child: _buildProfileStat('🎯', 'Akurasi', '${_user?.accuracy.round() ?? 0}%', AppColors.secondary)),
            ],
          ),
        ],
      ),
    ).animate(delay: 200.ms).fadeIn().slideY(begin: 0.1, end: 0);
  }

  Widget _buildProfileStat(String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color, fontFamily: 'Nunito')),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontFamily: 'Nunito')),
        ],
      ),
    );
  }

  Widget _buildMenuItems() {
    final items = [
      ('🏆', 'Achievement', () => context.go(AppRouter.achievement)),
      ('📊', 'Statistik', () => context.go(AppRouter.statistics)),
      ('❓', 'Bantuan', () => _showHelp()),
      ('ℹ️', 'Tentang Aplikasi', () => _showAbout()),
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.06), blurRadius: 8)],
      ),
      child: Column(
        children: items.asMap().entries.map((e) {
          final item = e.value;
          return Column(
            children: [
              ListTile(
                onTap: item.$3,
                leading: Text(item.$1, style: const TextStyle(fontSize: 24)),
                title: Text(item.$2, style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textSecondary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              if (e.key < items.length - 1) const Divider(height: 1, indent: 70),
            ],
          );
        }).toList(),
      ),
    ).animate(delay: 300.ms).fadeIn();
  }

  Widget _buildLogoutButton() {
    return GradientButton(
      label: 'Keluar 👋',
      onPressed: _logout,
      gradientColors: [AppColors.error, AppColors.errorLight],
      icon: Icons.logout_rounded,
    ).animate(delay: 400.ms).fadeIn();
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Bantuan ❓'),
        content: const Text(
          '• Pilih level dan operasi matematika\n'
          '• Tulis jawaban dengan jari di layar\n'
          '• Tekan "Jawab" untuk mengecek\n'
          '• Tekan "Butuh Bantuan" untuk tanya Math Buddy\n'
          '• Kumpulkan poin dan achievement!',
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Mengerti!')),
        ],
      ),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Math Buddy 🧮'),
        content: const Text(
          'Versi: 1.0.0\n\n'
          'Math Buddy adalah aplikasi game edukasi matematika untuk anak sekolah.\n\n'
          'Belajar penjumlahan, pengurangan, perkalian, dan pembagian dengan cara yang menyenangkan!',
        ),
        actions: [
          ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Keren!')),
        ],
      ),
    );
  }
}
