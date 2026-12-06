import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../models/user_model.dart';
import '../../../services/storage/storage_service.dart';
import '../../../repositories/auth_repository.dart';
import '../../../services/api_service.dart';
import '../../../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  UserModel? _user;
  bool _isLoading = true;
  late final StorageService _storage;
  late AuthRepository _authRepo;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _loadUser();
  }

  Future<void> _loadUser() async {
    await _storage.init();
    // Load from local cache first for fast display
    final cachedUser = await _storage.getUser();
    if (mounted) {
      setState(() {
        _user = cachedUser;
        _isLoading = false;
      });
    }

    // Then refresh from backend in background
    _authRepo = AuthRepository(
      apiService: ApiService(storageService: _storage),
      storageService: _storage,
    );
    if (cachedUser != null) {
      final refreshed = await _authRepo.refreshUser(cachedUser.id);
      if (refreshed != null && mounted) {
        setState(() => _user = refreshed);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomePage();
      case 1:
        return _buildGamePageRedirect();
      case 2:
        return _buildStatsRedirect();
      case 3:
        return _buildProfileRedirect();
      default:
        return _buildHomePage();
    }
  }

  Widget _buildHomePage() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    return CustomScrollView(
      slivers: [
        // Header
        SliverToBoxAdapter(child: _buildHeader()),
        // Quick stats
        SliverToBoxAdapter(child: _buildQuickStats()),
        // Main action cards
        SliverToBoxAdapter(child: _buildActionCards()),
        // Recent activity
        SliverToBoxAdapter(child: _buildMotivationalBanner()),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, ${_user?.name.split(' ').first ?? 'Teman'}! 👋',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Nunito',
                    ),
                  ).animate().fadeIn().slideX(begin: -0.2, end: 0),
                  const SizedBox(height: 4),
                  Text(
                    'Yuk belajar matematika hari ini! 🎯',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 14,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: 200.ms),
                ],
              ),
              // Avatar
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.4), width: 2),
                ),
                child: Center(
                  child: Text(
                    (_user?.name.isNotEmpty == true)
                        ? _user!.name[0].toUpperCase()
                        : '👦',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ).animate().scale(delay: 300.ms),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Statistik Kamu',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            childAspectRatio: 0.82,
            children: [
              StatCard(
                emoji: '⭐',
                label: 'Total Poin',
                value: '${_user?.totalScore ?? 0}',
                color: AppColors.accent,
                animationDelay: 0,
              ),
              StatCard(
                emoji: '🔥',
                label: 'Streak',
                value: '${_user?.streak ?? 0}',
                color: AppColors.secondary,
                animationDelay: 100,
              ),
              StatCard(
                emoji: '🎯',
                label: 'Level',
                value: '${_user?.currentLevel ?? 1}',
                color: AppColors.primary,
                animationDelay: 200,
              ),
              StatCard(
                emoji: '✅',
                label: 'Benar',
                value: '${_user?.totalCorrect ?? 0}',
                color: AppColors.success,
                animationDelay: 300,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionCards() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Ayo Mulai! 🚀', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          _ActionCard(
            emoji: '🎮',
            title: 'Mulai Bermain',
            subtitle: 'Pilih level dan mainkan soal matematika',
            gradient: AppColors.primaryGradient,
            onTap: () => context.go(AppRouter.level),
            delay: 0,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionCard(
                  emoji: '📊',
                  title: 'Statistik',
                  subtitle: 'Lihat perkembanganmu',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF42A5F5), Color(0xFF1E88E5)],
                  ),
                  onTap: () => context.go(AppRouter.statistics),
                  delay: 100,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionCard(
                  emoji: '🏆',
                  title: 'Achievement',
                  subtitle: 'Koleksi penghargaan',
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD700), Color(0xFFFFA000)],
                  ),
                  onTap: () => context.go(AppRouter.achievement),
                  delay: 200,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalBanner() {
    final messages = [
      '💪 Terus belajar! Kamu hebat!',
      '🌟 Setiap soal = langkah maju!',
      '🎉 Belajar itu menyenangkan!',
      '🧠 Otakmu semakin kuat!',
    ];
    final msg = messages[DateTime.now().hour % messages.length];
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF66BB6A)],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.success.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('🤖', style: TextStyle(fontSize: 40)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Math Buddy bilang:',
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    msg,
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.2, end: 0),
    );
  }

  Widget _buildGamePageRedirect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRouter.level);
    });
    return const SizedBox.shrink();
  }

  Widget _buildStatsRedirect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRouter.statistics);
    });
    return const SizedBox.shrink();
  }

  Widget _buildProfileRedirect() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.go(AppRouter.profile);
    });
    return const SizedBox.shrink();
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          selectedLabelStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w500,
            fontSize: 12,
          ),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.games_rounded), label: 'Game'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Statistik'),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatefulWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final int delay;

  const _ActionCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.gradient,
    required this.onTap,
    this.delay = 0,
  });

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: widget.gradient.colors.first.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Text(widget.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Nunito',
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 12,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withValues(alpha: 0.7), size: 18),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.delay)).fadeIn().slideX(begin: 0.2, end: 0);
  }
}
