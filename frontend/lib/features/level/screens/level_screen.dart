import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';
import '../../../services/storage/storage_service.dart';

class LevelModel {
  final int id;
  final String title;
  final String operation;
  final String emoji;
  final String description;
  final Color color;
  final int requiredLevel;

  const LevelModel({
    required this.id,
    required this.title,
    required this.operation,
    required this.emoji,
    required this.description,
    required this.color,
    required this.requiredLevel,
  });
}

const _levels = [
  LevelModel(
    id: 1,
    title: 'Penjumlahan Dasar',
    operation: 'addition',
    emoji: '➕',
    description: 'Belajar menjumlahkan angka',
    color: AppColors.addition,
    requiredLevel: 1,
  ),
  LevelModel(
    id: 2,
    title: 'Pengurangan Dasar',
    operation: 'subtraction',
    emoji: '➖',
    description: 'Belajar mengurangi angka',
    color: AppColors.subtraction,
    requiredLevel: 2,
  ),
  LevelModel(
    id: 3,
    title: 'Perkalian Dasar',
    operation: 'multiplication',
    emoji: '✖️',
    description: 'Belajar perkalian angka',
    color: AppColors.multiplication,
    requiredLevel: 3,
  ),
  LevelModel(
    id: 4,
    title: 'Pembagian Dasar',
    operation: 'division',
    emoji: '➗',
    description: 'Belajar membagi angka',
    color: AppColors.division,
    requiredLevel: 4,
  ),
  LevelModel(
    id: 5,
    title: 'Operasi Campuran',
    operation: 'mixed',
    emoji: '🌟',
    description: 'Semua operasi matematika',
    color: AppColors.mixed,
    requiredLevel: 5,
  ),
];

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  int _maxUnlockedLevel = 1;
  late final StorageService _storage;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _loadUnlockedLevel();
  }

  Future<void> _loadUnlockedLevel() async {
    await _storage.init();
    if (mounted) {
      setState(() {
        _maxUnlockedLevel = _storage.getMaxUnlockedLevel();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 160,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Pilih Level',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.primaryGradient,
                ),
                child: const Center(
                  child: Text('🎮', style: TextStyle(fontSize: 60)),
                ),
              ),
            ),
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.go(AppRouter.home),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final level = _levels[i];
                  final isUnlocked = level.id <= _maxUnlockedLevel;
                  return _LevelCard(
                    level: level,
                    isUnlocked: isUnlocked,
                    delay: i * 100,
                    onTap: isUnlocked
                        ? () => context.push(
                              AppRouter.operationSelect,
                              extra: {'levelId': level.id},
                            )
                        : () => _showLockedDialog(level),
                  );
                },
                childCount: _levels.length,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLockedDialog(LevelModel level) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('🔒 Level Terkunci'),
        content: Text(
          'Selesaikan Level ${level.id - 1} terlebih dahulu untuk membuka "${level.title}"!',
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK, Mengerti!'),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatefulWidget {
  final LevelModel level;
  final bool isUnlocked;
  final VoidCallback onTap;
  final int delay;

  const _LevelCard({
    required this.level,
    required this.isUnlocked,
    required this.onTap,
    this.delay = 0,
  });

  @override
  State<_LevelCard> createState() => _LevelCardState();
}

class _LevelCardState extends State<_LevelCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final level = widget.level;
    final isUnlocked = widget.isUnlocked;
    
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: isUnlocked ? Colors.white : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(24),
            boxShadow: isUnlocked
                ? [
                    BoxShadow(
                      color: level.color.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
            border: Border.all(
              color: isUnlocked ? level.color.withValues(alpha: 0.2) : Colors.grey.shade200,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: isUnlocked
                        ? level.color.withValues(alpha: 0.15)
                        : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      isUnlocked ? level.emoji : '🔒',
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Level ${level.id}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isUnlocked ? level.color : Colors.grey,
                              fontFamily: 'Nunito',
                            ),
                          ),
                          const SizedBox(width: 6),
                          if (isUnlocked)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: level.color.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'TERBUKA',
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: level.color,
                                  fontFamily: 'Nunito',
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        level.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Nunito',
                          color: isUnlocked ? AppColors.textPrimary : Colors.grey,
                        ),
                      ),
                      Text(
                        level.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: isUnlocked ? AppColors.textSecondary : Colors.grey.shade400,
                          fontFamily: 'Nunito',
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  isUnlocked ? Icons.arrow_forward_ios_rounded : Icons.lock_rounded,
                  color: isUnlocked ? level.color : Colors.grey.shade300,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.delay)).fadeIn().slideX(begin: 0.2, end: 0);
  }
}
