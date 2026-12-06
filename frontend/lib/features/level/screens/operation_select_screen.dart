import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';

class OperationSelectScreen extends StatelessWidget {
  final int levelId;

  const OperationSelectScreen({super.key, required this.levelId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 140,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Level $levelId - Pilih Operasi',
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              background: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
            ),
            backgroundColor: AppColors.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
              onPressed: () => context.pop(),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  Text(
                    'Pilih operasi yang ingin kamu latih 🎯',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  _buildOperationGrid(context),
                  const SizedBox(height: 28),
                  Text(
                    'Pilih Tingkat Kesulitan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  _buildDifficultyInfo(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationGrid(BuildContext context) {
    final operations = [
      _OperationItem('➕', 'Penjumlahan', 'addition', AppColors.addition),
      _OperationItem('➖', 'Pengurangan', 'subtraction', AppColors.subtraction),
      _OperationItem('✖️', 'Perkalian', 'multiplication', AppColors.multiplication),
      _OperationItem('➗', 'Pembagian', 'division', AppColors.division),
      _OperationItem('🌟', 'Campuran', 'mixed', AppColors.mixed),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.4,
      ),
      itemCount: operations.length,
      itemBuilder: (context, i) {
        final op = operations[i];
        return _OperationCard(
          item: op,
          delay: i * 80,
          onTap: () => _showDifficultySheet(context, op),
        );
      },
    );
  }

  Widget _buildDifficultyInfo(BuildContext context) {
    final difficulties = [
      {'emoji': '😊', 'label': 'Mudah', 'desc': 'Angka kecil, cocok untuk pemula'},
      {'emoji': '😤', 'label': 'Sedang', 'desc': 'Angka sedang, untuk yang sudah bisa'},
      {'emoji': '🔥', 'label': 'Sulit', 'desc': 'Angka besar, tantangan sejati!'},
    ];

    return Column(
      children: difficulties.asMap().entries.map((e) {
        final d = e.value;
        final colors = [AppColors.success, AppColors.warning, AppColors.error];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: colors[e.key].withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors[e.key].withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Text(d['emoji']!, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d['label']!,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: colors[e.key],
                      fontFamily: 'Nunito',
                    ),
                  ),
                  Text(d['desc']!, style: const TextStyle(fontSize: 12, fontFamily: 'Nunito', color: AppColors.textSecondary)),
                ],
              ),
            ],
          ),
        ).animate(delay: Duration(milliseconds: e.key * 100)).fadeIn().slideX(begin: -0.1);
      }).toList(),
    );
  }

  void _showDifficultySheet(BuildContext context, _OperationItem op) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      backgroundColor: Colors.white,
      builder: (ctx) => _DifficultySheet(
        operation: op,
        onSelected: (difficulty) {
          Navigator.pop(ctx);
          context.push(
            AppRouter.game,
            extra: {
              'operation': op.key,
              'difficulty': difficulty,
              'levelId': levelId,
            },
          );
        },
      ),
    );
  }
}

class _OperationItem {
  final String emoji;
  final String label;
  final String key;
  final Color color;

  const _OperationItem(this.emoji, this.label, this.key, this.color);
}

class _OperationCard extends StatefulWidget {
  final _OperationItem item;
  final VoidCallback onTap;
  final int delay;

  const _OperationCard({required this.item, required this.onTap, this.delay = 0});

  @override
  State<_OperationCard> createState() => _OperationCardState();
}

class _OperationCardState extends State<_OperationCard> {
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
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: widget.item.color.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
            border: Border.all(color: widget.item.color.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: widget.item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(widget.item.emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.item.label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: widget.item.color,
                  fontFamily: 'Nunito',
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate(delay: Duration(milliseconds: widget.delay)).fadeIn().scale(begin: const Offset(0.8, 0.8));
  }
}

class _DifficultySheet extends StatelessWidget {
  final _OperationItem operation;
  final void Function(String) onSelected;

  const _DifficultySheet({required this.operation, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(operation.emoji, style: const TextStyle(fontSize: 36)),
              const SizedBox(width: 12),
              Text(
                operation.label,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Pilih tingkat kesulitan:',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ...['easy', 'medium', 'hard'].asMap().entries.map((e) {
            final labels = ['😊 Mudah', '😤 Sedang', '🔥 Sulit'];
            final descriptions = [
              'Angka kecil, cocok untuk berlatih',
              'Angka sedang, tingkatkan kemampuan',
              'Angka besar, tantangan sejati!',
            ];
            final colors = [AppColors.success, AppColors.warning, AppColors.error];
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => onSelected(e.value),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors[e.key],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  minimumSize: const Size(double.infinity, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 2,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      labels[e.key],
                      style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    Text(
                      descriptions[e.key],
                      style: const TextStyle(fontSize: 11, fontFamily: 'Nunito'),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
