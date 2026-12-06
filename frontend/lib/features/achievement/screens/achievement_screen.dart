import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/achievement_model.dart';
import '../../../repositories/achievement_repository.dart';
import '../../../services/api_service.dart';
import '../../../services/storage/storage_service.dart';
import '../../../models/user_model.dart';

class AchievementScreen extends StatefulWidget {
  const AchievementScreen({super.key});

  @override
  State<AchievementScreen> createState() => _AchievementScreenState();
}

class _AchievementScreenState extends State<AchievementScreen> {
  List<AchievementModel> _achievements = [];
  bool _isLoading = true;
  late final StorageService _storage;
  UserModel? _user;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _loadAchievements();
  }

  Future<void> _loadAchievements() async {
    await _storage.init();
    _user = await _storage.getUser();
    final apiService = ApiService(storageService: _storage);
    final repo = AchievementRepository(apiService: apiService, storageService: _storage);

    if (_user != null) {
      _achievements = await repo.getUserAchievements(_user!.id);
    } else {
      _achievements = DefaultAchievements.all;
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final unlocked = _achievements.where((a) => a.isUnlocked).length;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildAppBar(unlocked),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => _buildAchievementCard(_achievements[i], i),
                      childCount: _achievements.length,
                    ),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.9,
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
    );
  }

  Widget _buildAppBar(int unlocked) {
    return SliverAppBar(
      expandedHeight: 160,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Achievement ($unlocked/${_achievements.length})',
          style: const TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 15),
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🏆', style: TextStyle(fontSize: 50)),
                const SizedBox(height: 8),
                Text(
                  '$unlocked dari ${_achievements.length} terbuka',
                  style: const TextStyle(color: Colors.white70, fontFamily: 'Nunito', fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => context.go('/home'),
      ),
    );
  }

  Widget _buildAchievementCard(AchievementModel achievement, int index) {
    final isUnlocked = achievement.isUnlocked;
    return GestureDetector(
      onTap: () => _showAchievementDetail(achievement),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isUnlocked
              ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 10, offset: const Offset(0, 4))]
              : [],
          border: Border.all(
            color: isUnlocked ? AppColors.accent.withValues(alpha: 0.4) : Colors.grey.shade200,
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? AppColors.accent.withValues(alpha: 0.15)
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Text(
                    isUnlocked ? achievement.icon : '🔒',
                    style: const TextStyle(fontSize: 32),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                achievement.name,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  fontFamily: 'Nunito',
                  color: isUnlocked ? AppColors.textPrimary : Colors.grey,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
              const SizedBox(height: 4),
              Text(
                isUnlocked ? '✅ Terbuka!' : 'Belum terbuka',
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'Nunito',
                  color: isUnlocked ? AppColors.success : Colors.grey.shade400,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (isUnlocked && achievement.unlockedAt != null) ...[
                const SizedBox(height: 2),
                Text(
                  _formatDate(achievement.unlockedAt!),
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade400, fontFamily: 'Nunito'),
                ),
              ],
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: index * 60)).fadeIn().scale(begin: const Offset(0.8, 0.8));
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showAchievementDetail(AchievementModel achievement) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(achievement.isUnlocked ? achievement.icon : '🔒', style: const TextStyle(fontSize: 60)),
            const SizedBox(height: 12),
            Text(achievement.name, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              achievement.description,
              style: const TextStyle(color: AppColors.textSecondary, fontFamily: 'Nunito', fontSize: 15),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: achievement.isUnlocked
                    ? AppColors.success.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                achievement.isUnlocked
                    ? '🏆 Achievement Terbuka!'
                    : '🎯 Targetkan ${achievement.requiredCount} pencapaian',
                style: TextStyle(
                  color: achievement.isUnlocked ? AppColors.success : Colors.grey,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Tutup'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
