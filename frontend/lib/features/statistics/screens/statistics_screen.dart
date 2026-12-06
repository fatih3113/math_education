import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/statistics_model.dart';
import '../../../models/user_model.dart';
import '../../../repositories/game_repository.dart';
import '../../../services/api_service.dart';
import '../../../services/storage/storage_service.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  StatisticsModel? _stats;
  UserModel? _user;
  bool _isLoading = true;
  late final StorageService _storage;
  late final GameRepository _gameRepo;

  @override
  void initState() {
    super.initState();
    _storage = StorageService();
    _loadData();
  }

  Future<void> _loadData() async {
    await _storage.init();
    _user = await _storage.getUser();
    final apiService = ApiService(storageService: _storage);
    _gameRepo = GameRepository(apiService: apiService, storageService: _storage);

    if (_user != null) {
      _stats = await _gameRepo.getUserStatistics(_user!.id);
    }

    if (_stats == null) {
      // Fallback: build from locally cached user data (no fake numbers)
      final totalWrong = (_user?.totalQuestions ?? 0) - (_user?.totalCorrect ?? 0);
      _stats = StatisticsModel(
        userId: _user?.id ?? '',
        totalQuestions: _user?.totalQuestions ?? 0,
        totalCorrect: _user?.totalCorrect ?? 0,
        totalWrong: totalWrong < 0 ? 0 : totalWrong,
        totalScore: _user?.totalScore ?? 0,
        currentStreak: _user?.streak ?? 0,
        maxStreak: _user?.streak ?? 0,
        operationStats: const {
          'addition': OperationStats(operation: 'addition'),
          'subtraction': OperationStats(operation: 'subtraction'),
          'multiplication': OperationStats(operation: 'multiplication'),
          'division': OperationStats(operation: 'division'),
        },
        dailyProgress: List.generate(7, (i) {
          return DailyProgress(
            date: DateTime.now().subtract(Duration(days: 6 - i)),
            questionsAnswered: 0,
            correctAnswers: 0,
            score: 0,
          );
        }),
      );
    }

    if (mounted) setState(() => _isLoading = false);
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
                      _buildOverallStats(),
                      const SizedBox(height: 24),
                      _buildProgressChart(),
                      const SizedBox(height: 24),
                      _buildOperationBreakdown(),
                      const SizedBox(height: 24),
                      _buildStreakInfo(),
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
        title: const Text(
          'Statistik Saya',
          style: TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w800),
        ),
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
          child: const Center(child: Text('📊', style: TextStyle(fontSize: 50))),
        ),
      ),
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        onPressed: () => context.go('/home'),
      ),
    );
  }

  Widget _buildOverallStats() {
    final s = _stats!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ringkasan', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.7,
          children: [
            _buildStatTile('📚', 'Total Soal', '${s.totalQuestions}', AppColors.primary),
            _buildStatTile('✅', 'Soal Benar', '${s.totalCorrect}', AppColors.success),
            _buildStatTile('❌', 'Soal Salah', '${s.totalWrong}', AppColors.error),
            _buildStatTile('🎯', 'Akurasi', '${s.accuracy.round()}%', AppColors.accent),
            _buildStatTile('⭐', 'Total Poin', '${s.totalScore}', AppColors.secondary),
            _buildStatTile('🔥', 'Streak', '${s.currentStreak}', const Color(0xFFFF5722)),
          ],
        ),
      ],
    );
  }

  Widget _buildStatTile(String emoji, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color, fontFamily: 'Nunito'),
                ),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, fontFamily: 'Nunito', color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }

  Widget _buildProgressChart() {
    final progress = _stats?.dailyProgress ?? [];
    if (progress.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Perkembangan 7 Hari', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (v) => FlLine(color: AppColors.primary.withValues(alpha: 0.1), strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, getTitlesWidget: (v, _) {
                  return Text('${v.round()}', style: const TextStyle(fontSize: 10, fontFamily: 'Nunito', color: AppColors.textSecondary));
                })),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) {
                  final days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
                  final idx = v.round();
                  if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
                  return Text(days[idx], style: const TextStyle(fontSize: 10, fontFamily: 'Nunito', color: AppColors.textSecondary));
                })),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: progress.asMap().entries.map((e) =>
                    FlSpot(e.key.toDouble(), e.value.correctAnswers.toDouble()),
                  ).toList(),
                  isCurved: true,
                  color: AppColors.primary,
                  barWidth: 3,
                  dotData: FlDotData(show: true, getDotPainter: (spot, percent, bar, index) {
                    return FlDotCirclePainter(radius: 4, color: AppColors.primary, strokeWidth: 2, strokeColor: Colors.white);
                  }),
                  belowBarData: BarAreaData(
                    show: true,
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildOperationBreakdown() {
    final ops = _stats?.operationStats ?? {};
    final operationList = [
      ('Penjumlahan', '➕', 'addition', AppColors.addition),
      ('Pengurangan', '➖', 'subtraction', AppColors.subtraction),
      ('Perkalian', '✖️', 'multiplication', AppColors.multiplication),
      ('Pembagian', '➗', 'division', AppColors.division),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Per Operasi', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 14),
        ...operationList.asMap().entries.map((entry) {
          final op = entry.value;
          final stat = ops[op.$3];
          final accuracy = stat?.accuracy ?? 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: op.$4.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(op.$2, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        op.$1,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Nunito', fontSize: 15),
                      ),
                    ),
                    Text(
                      '${accuracy.round()}%',
                      style: TextStyle(fontWeight: FontWeight.w800, color: op.$4, fontFamily: 'Nunito', fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: accuracy / 100,
                    backgroundColor: op.$4.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(op.$4),
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${stat?.totalCorrect ?? 0} benar dari ${stat?.totalQuestions ?? 0} soal',
                      style: const TextStyle(fontSize: 11, fontFamily: 'Nunito', color: AppColors.textSecondary),
                    ),
                    Text('${stat?.totalScore ?? 0} poin',
                      style: const TextStyle(fontSize: 11, fontFamily: 'Nunito', color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ],
            ),
          ).animate(delay: Duration(milliseconds: entry.key * 100)).fadeIn().slideX(begin: 0.1, end: 0);
        }),
      ],
    );
  }

  Widget _buildStreakInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFF5722), Color(0xFFFF7043)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Text('🔥', style: TextStyle(fontSize: 50)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_stats?.currentStreak ?? 0} Hari Berturut',
                style: const TextStyle(color: Colors.white, fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 20),
              ),
              Text(
                'Max streak: ${_stats?.maxStreak ?? 0} hari',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontFamily: 'Nunito'),
              ),
            ],
          ),
        ],
      ),
    ).animate(delay: 400.ms).fadeIn().slideY(begin: 0.1, end: 0);
  }
}
