import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/goal_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../goals/presentation/bloc/goal_state.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';

class StatsPage extends StatelessWidget {
  final UserModel user;

  const StatsPage({Key? key, required this.user}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: BlocBuilder<GoalsBloc, GoalsState>(
          builder: (context, state) {
            final goals =
            state is GoalsLoaded ? state.goals : <GoalModel>[];
            final completed =
            goals.where((g) => g.status == GoalStatus.completed).toList();
            final active =
            goals.where((g) => g.status == GoalStatus.active).toList();
            final overdue = goals.where((g) => g.isOverdue).toList();

            final completionRate = goals.isEmpty
                ? 0.0
                : completed.length / goals.length;

            // Category breakdown
            final Map<GoalCategory, int> categoryCount = {};
            for (final g in completed) {
              categoryCount[g.category] =
                  (categoryCount[g.category] ?? 0) + 1;
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Text(
                      'STATISTICS',
                      style: GoogleFonts.orbitron(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _buildOverview(completed, active, overdue)),
                SliverToBoxAdapter(
                    child: _buildCompletionCard(completionRate, completed.length, goals.length)),
                SliverToBoxAdapter(child: _buildXpCard()),
                SliverToBoxAdapter(
                    child: _buildCategoryBreakdown(categoryCount)),
                SliverToBoxAdapter(child: _buildRecentCompleted(completed)),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildOverview(
      List<GoalModel> completed, List<GoalModel> active, List<GoalModel> overdue) {
    final items = [
      {'label': 'COMPLETED', 'value': '${completed.length}', 'color': AppColors.neon},
      {'label': 'ACTIVE', 'value': '${active.length}', 'color': const Color(0xFF54A0FF)},
      {'label': 'OVERDUE', 'value': '${overdue.length}', 'color': AppColors.danger},
      {'label': 'LEVEL', 'value': '${user.level}', 'color': const Color(0xFFFF9F43)},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: items.map((item) {
          final color = item['color'] as Color;
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2), width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    item['value'] as String,
                    style: GoogleFonts.orbitron(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['label'] as String,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      fontSize: 8,
                      color: AppColors.muted,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCompletionCard(
      double rate, int completed, int total) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'COMPLETION RATE',
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                '${(rate * 100).toInt()}%',
                style: GoogleFonts.orbitron(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.neon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Stack(
            children: [
              Container(
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.bg2,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              LayoutBuilder(
                builder: (_, c) => AnimatedContainer(
                  duration: const Duration(milliseconds: 800),
                  height: 12,
                  width: c.maxWidth * rate.clamp(0.0, 1.0),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.neon, AppColors.neon2],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neon.withOpacity(0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$completed of $total quests completed',
            style: GoogleFonts.rajdhani(
              fontSize: 13,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildXpCard() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neon.withOpacity(0.1),
            AppColors.neon2.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.2), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL XP EARNED',
                  style: GoogleFonts.orbitron(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neon,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${user.totalXp}',
                  style: GoogleFonts.orbitron(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    foreground: Paint()
                      ..shader = const LinearGradient(
                        colors: [AppColors.neon, AppColors.neon2],
                      ).createShader(const Rect.fromLTWH(0, 0, 200, 40)),
                  ),
                ),
                Text(
                  'XP earned across all quests',
                  style: GoogleFonts.rajdhani(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.neon, AppColors.neon2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neon.withOpacity(0.3),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'LVL',
                  style: GoogleFonts.orbitron(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.black54,
                  ),
                ),
                Text(
                  '${user.level}',
                  style: GoogleFonts.orbitron(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown(Map<GoalCategory, int> categoryCount) {
    if (categoryCount.isEmpty) return const SizedBox();

    final total = categoryCount.values.fold(0, (a, b) => a + b);
    const colors = {
      GoalCategory.health:   Color(0xFF00F5A0),
      GoalCategory.career:   Color(0xFF7B61FF),
      GoalCategory.finance:  Color(0xFFFF9F43),
      GoalCategory.learning: Color(0xFF54A0FF),
      GoalCategory.personal: Color(0xFFFF6B9D),
    };
    const labels = {
      GoalCategory.health:   'Health',
      GoalCategory.career:   'Career',
      GoalCategory.finance:  'Finance',
      GoalCategory.learning: 'Learning',
      GoalCategory.personal: 'Personal',
    };

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CATEGORY BREAKDOWN',
            style: GoogleFonts.orbitron(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ...categoryCount.entries.map((entry) {
            final color  = colors[entry.key] ?? AppColors.neon;
            final label  = labels[entry.key] ?? '';
            final rate   = total > 0 ? entry.value / total : 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.rajdhani(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                      Text(
                        '${entry.value} quests',
                        style: GoogleFonts.rajdhani(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.bg2,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      LayoutBuilder(
                        builder: (_, c) => Container(
                          height: 8,
                          width: c.maxWidth * rate,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.3),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildRecentCompleted(List<GoalModel> completed) {
    if (completed.isEmpty) return const SizedBox();
    final recent = completed.take(5).toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.1), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'RECENTLY COMPLETED',
            style: GoogleFonts.orbitron(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ...recent.map((goal) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.neon.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      color: AppColors.neon, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        style: GoogleFonts.rajdhani(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        goal.completedAt != null
                            ? DateFormat('MMM d, yyyy')
                            .format(goal.completedAt!)
                            : 'Completed',
                        style: GoogleFonts.rajdhani(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.neon.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '+${goal.xpReward} XP',
                    style: GoogleFonts.orbitron(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neon,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }
}
