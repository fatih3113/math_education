import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/app_router.dart';

class GameResultScreen extends StatelessWidget {
  final int score;
  final int correct;
  final int wrong;
  final int totalTime;
  final int hintsUsed;
  final int bestCombo;
  final String operation;
  final String difficulty;
  final int levelId;

  const GameResultScreen({
    super.key,
    required this.score,
    required this.correct,
    required this.wrong,
    required this.totalTime,
    required this.hintsUsed,
    required this.bestCombo,
    required this.operation,
    required this.difficulty,
    required this.levelId,
  });

  int get total => correct + wrong;
  double get accuracy => total == 0 ? 0 : (correct / total) * 100;

  String get _formattedTime {
    if (totalTime <= 0) return '-';
    final minutes = totalTime ~/ 60;
    final seconds = totalTime % 60;
    if (minutes > 0) {
      return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
    }
    return '${seconds}s';
  }

  String get _grade {
    if (accuracy >= 90) return 'A+ 🏆';
    if (accuracy >= 80) return 'A 🌟';
    if (accuracy >= 70) return 'B+ ⭐';
    if (accuracy >= 60) return 'B 👍';
    return 'C 💪';
  }

  String get _gradeMessage {
    if (accuracy >= 90) return 'Luar biasa! Kamu sangat hebat!';
    if (accuracy >= 80) return 'Bagus sekali! Terus berlatih!';
    if (accuracy >= 70) return 'Kerja bagus! Tingkatkan lagi!';
    if (accuracy >= 60) return 'Sudah cukup baik! Coba lagi!';
    return 'Jangan menyerah! Terus belajar!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gameGradient),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(child: _buildScoreCard(context)),
              SliverToBoxAdapter(child: _buildDetailsCard(context)),
              SliverToBoxAdapter(child: _buildButtons(context)),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
      child: Column(
        children: [
          const Text('🎉', style: TextStyle(fontSize: 70))
              .animate()
              .scale(duration: 600.ms, curve: Curves.bounceOut)
              .then()
              .shimmer(duration: 1000.ms),
          const SizedBox(height: 12),
          Text(
            'Permainan Selesai!',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.3, end: 0),
          const SizedBox(height: 6),
          Text(
            _gradeMessage,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontFamily: 'Nunito',
              fontSize: 16,
            ),
          ).animate().fadeIn(delay: 500.ms),
        ],
      ),
    );
  }

  Widget _buildScoreCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Grade badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                _grade,
                style: const TextStyle(
                  color: Colors.white,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ).animate(delay: 400.ms).scale(curve: Curves.bounceOut),
            const SizedBox(height: 20),
            // Score
            Text(
              '$score',
              style: const TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w800,
                fontFamily: 'Nunito',
                color: AppColors.primary,
              ),
            ).animate(delay: 500.ms).fadeIn().slideY(begin: 0.2, end: 0),
            Text(
              'Poin',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
                fontFamily: 'Nunito',
              ),
            ),
            const SizedBox(height: 20),
            // Stats row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('✅', 'Benar', '$correct', AppColors.success),
                _buildDivider(),
                _buildStatItem('❌', 'Salah', '$wrong', AppColors.error),
                _buildDivider(),
                _buildStatItem('🎯', 'Akurasi', '${accuracy.round()}%', AppColors.primary),
              ],
            ),
          ],
        ),
      ).animate(delay: 300.ms).fadeIn().slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildStatItem(String emoji, String label, String value, Color color) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
            fontFamily: 'Nunito',
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            fontFamily: 'Nunito',
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 50,
      width: 1,
      color: AppColors.textSecondary.withValues(alpha: 0.2),
    );
  }

  Widget _buildDetailsCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            _buildDetailRow('🔥 Best Combo', '$bestCombo kali berturut-turut'),
            const Divider(color: Colors.white24, height: 16),
            _buildDetailRow('💡 Bantuan Dipakai', '$hintsUsed kali'),
            const Divider(color: Colors.white24, height: 16),
            _buildDetailRow('📚 Total Soal', '$total soal'),
            const Divider(color: Colors.white24, height: 16),
            _buildDetailRow('⏱️ Waktu Bermain', _formattedTime),
            const Divider(color: Colors.white24, height: 16),
            _buildDetailRow('⚡ Tingkat Kesulitan', difficulty == 'easy' ? 'Mudah' : difficulty == 'medium' ? 'Sedang' : 'Sulit'),
          ],
        ),
      ).animate(delay: 600.ms).fadeIn().slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontFamily: 'Nunito', fontWeight: FontWeight.w600),
        ),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => context.pushReplacement(
                AppRouter.game,
                extra: {
                  'operation': operation,
                  'difficulty': difficulty,
                  'levelId': levelId,
                },
              ),
              icon: const Icon(Icons.replay_rounded),
              label: const Text(
                'Main Lagi! 🎮',
                style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 17),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                elevation: 4,
                shadowColor: AppColors.accent.withValues(alpha: 0.5),
              ),
            ),
          ).animate(delay: 700.ms).fadeIn().scale(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go(AppRouter.home),
              icon: const Icon(Icons.home_rounded),
              label: const Text(
                'Kembali ke Home',
                style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 16),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
            ),
          ).animate(delay: 800.ms).fadeIn(),
        ],
      ),
    );
  }
}
