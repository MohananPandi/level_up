import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:level_up/features/goals/presentation/screens/add_goal_page.dart';
import '../../../../core/models/goal_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/sevices/firebase_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../goals/presentation/bloc/goal_event.dart';
import '../../../goals/presentation/bloc/goal_state.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';
import '../../../goals/presentation/screens/goals_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../stats/presentation/pages/stats_page.dart';

class HomePage extends StatefulWidget {
  final FirebaseService firebaseService;
  const HomePage({Key? key,required this.firebaseService}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return const Scaffold(
            backgroundColor: AppColors.bg,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.neon),
            ),
          );
        }

        // Real-time user stream
        return StreamBuilder<UserModel?>(
          stream: FirebaseService().getUserStream(authState.user.id),
          initialData: authState.user,
          builder: (context, userSnapshot) {
            final user = userSnapshot.data ?? authState.user;

            final pages = [
              _DashboardTab(user: user),
              GoalsPage(),
              StatsPage(user: user),
              ProfilePage(user: user),
            ];

            return Scaffold(
              backgroundColor: AppColors.bg,
              body: IndexedStack(
                index: _selectedIndex,
                children: pages,
              ),
              floatingActionButton: _selectedIndex == 0 || _selectedIndex == 1
                  ? _buildFAB(context, user.id)
                  : null,
              bottomNavigationBar: _buildNavBar(),
            );
          },
        );
      },
    );
  }

  Widget _buildFAB(BuildContext context, String userId) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<GoalsBloc>(),
            child: AddGoalPage(userId: userId),
          ),
        ),
      ),
      child: Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.neon, AppColors.neon2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.neon.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add_rounded, color: Colors.black, size: 28),
      ),
    );
  }

  Widget _buildNavBar() {
    final items = [
      {'icon': Icons.home_rounded, 'label': 'HOME'},
      {'icon': Icons.flag_rounded, 'label': 'QUESTS'},
      {'icon': Icons.bar_chart_rounded, 'label': 'STATS'},
      {'icon': Icons.person_rounded, 'label': 'PROFILE'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        border: Border(
          top: BorderSide(color: AppColors.neon.withOpacity(0.1), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: items.asMap().entries.map((e) {
          final index  = e.key;
          final item   = e.value;
          final active = _selectedIndex == index;

          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: active ? AppColors.neon.withOpacity(0.12) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    item['icon'] as IconData,
                    color: active ? AppColors.neon : AppColors.muted,
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['label'] as String,
                    style: GoogleFonts.orbitron(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.neon : AppColors.muted,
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
}

// ─── Dashboard Tab ───────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  final UserModel user;

  const _DashboardTab({required this.user});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildXpCard()),
          SliverToBoxAdapter(child: _buildStatsRow()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ACTIVE QUESTS',
                    style: GoogleFonts.orbitron(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          BlocBuilder<GoalsBloc, GoalsState>(
            builder: (context, state) {
              if (state is GoalsLoading) {
                return const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(40),
                      child: CircularProgressIndicator(color: AppColors.neon),
                    ),
                  ),
                );
              }
              if (state is GoalsLoaded) {
                final active = state.goals
                    .where((g) => g.status == GoalStatus.active)
                    .toList();
                if (active.isEmpty) {
                  return SliverToBoxAdapter(child: _buildEmptyState(context));
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (ctx, i) => Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 6),
                      child: _GoalCard(goal: active[i]),
                    ),
                    childCount: active.length,
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox());
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12)       greeting = 'Good Morning,';
    else if (hour < 17)  greeting = 'Good Afternoon,';
    else                 greeting = 'Good Evening,';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: GoogleFonts.rajdhani(
                    fontSize: 14,
                    color: AppColors.muted,
                    letterSpacing: 1,
                  ),
                ),
                Text(
                  user.name,                    // ← DYNAMIC user name
                  style: GoogleFonts.orbitron(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Level badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.neon, AppColors.neon2],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.neon.withOpacity(0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: Row(
              children: [
                Text(
                  'LVL',
                  style: GoogleFonts.orbitron(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  '${user.level}',               // ← DYNAMIC level
                  style: GoogleFonts.orbitron(
                    fontSize: 18,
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

  Widget _buildXpCard() {
    final progress = user.xpProgress.clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neon.withOpacity(0.12),
            AppColors.neon2.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'XP PROGRESS',
                style: GoogleFonts.orbitron(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: AppColors.neon,
                  letterSpacing: 2,
                ),
              ),
              Text(
                '${user.currentXp} / ${user.maxXpForLevel} XP',
                style: GoogleFonts.rajdhani(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Stack(
            children: [
              Container(
                height: 10,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.bg2,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              LayoutBuilder(
                builder: (_, constraints) => AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOut,
                  height: 10,
                  width: constraints.maxWidth * progress,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.neon, AppColors.neon2],
                    ),
                    borderRadius: BorderRadius.circular(5),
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
          const SizedBox(height: 10),
          Text(
            '${user.xpToNextLevel} XP to Level ${user.level + 1}',
            style: GoogleFonts.rajdhani(
              fontSize: 12,
              color: AppColors.muted,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    final stats = [
      {'label': 'TOTAL\nQUESTS', 'value': '${user.totalGoals}'},
      {'label': 'COMPLETED', 'value': '${user.goalsCompleted}'},
      {'label': 'STREAK\nDAYS', 'value': '${user.streakDays}'},
      {'label': 'TOTAL\nXP', 'value': '${user.totalXp}'},
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        children: stats.map((stat) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color: AppColors.neon.withOpacity(0.08), width: 1),
              ),
              child: Column(
                children: [
                  Text(
                    stat['value']!,
                    style: GoogleFonts.orbitron(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.neon,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat['label']!,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.rajdhani(
                      fontSize: 9,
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50),
        child: Column(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: AppColors.neon.withOpacity(0.15), width: 1),
              ),
              child: const Icon(Icons.flag_outlined,
                  color: AppColors.muted, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              'NO ACTIVE QUESTS',
              style: GoogleFonts.orbitron(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap + to add your first goal',
              style: GoogleFonts.rajdhani(
                fontSize: 14,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final GoalModel goal;

  const _GoalCard({required this.goal});

  static const Map<GoalCategory, Color> _categoryColors = {
    GoalCategory.health:   Color(0xFF00F5A0),
    GoalCategory.career:   Color(0xFF7B61FF),
    GoalCategory.finance:  Color(0xFFFF9F43),
    GoalCategory.learning: Color(0xFF54A0FF),
    GoalCategory.personal: Color(0xFFFF6B9D),
  };

  static const Map<GoalCategory, String> _categoryLabels = {
    GoalCategory.health:   'Health',
    GoalCategory.career:   'Career',
    GoalCategory.finance:  'Finance',
    GoalCategory.learning: 'Learning',
    GoalCategory.personal: 'Personal',
  };

  @override
  Widget build(BuildContext context) {
    final color = _categoryColors[goal.category] ?? AppColors.neon;
    final progress = goal.progress.clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: goal.isOverdue
              ? AppColors.danger.withOpacity(0.4)
              : color.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Category indicator
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _categoryLabels[goal.category] ?? 'Goal',
                  style: GoogleFonts.rajdhani(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const Spacer(),
              // Days left
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: goal.isOverdue
                      ? AppColors.danger.withOpacity(0.1)
                      : AppColors.neon.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  goal.isOverdue
                      ? 'OVERDUE'
                      : '${goal.daysLeft}d left',
                  style: GoogleFonts.orbitron(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: goal.isOverdue ? AppColors.danger : AppColors.muted,
                    letterSpacing: 1,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // XP Badge
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.neon.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '+${goal.xpReward} XP',
                  style: GoogleFonts.orbitron(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.neon,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            goal.title,
            style: GoogleFonts.rajdhani(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (goal.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              goal.description,
              style: GoogleFonts.rajdhani(
                fontSize: 13,
                color: AppColors.muted,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),
          // Progress bar
          Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.bg2,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (_, c) => Container(
                        height: 6,
                        width: c.maxWidth * progress,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [color, color.withOpacity(0.6)],
                          ),
                          borderRadius: BorderRadius.circular(3),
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
              ),
              const SizedBox(width: 10),
              Text(
                '${(progress * 100).toInt()}%',
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Actions
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _showProgressSheet(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      'UPDATE PROGRESS',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.orbitron(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _confirmComplete(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.neon, AppColors.neon2],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'COMPLETE',
                    style: GoogleFonts.orbitron(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showProgressSheet(BuildContext context) {
    double tempProgress = goal.progress;
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'UPDATE PROGRESS',
                style: GoogleFonts.orbitron(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                goal.title,
                style: GoogleFonts.rajdhani(
                  fontSize: 16,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: GoogleFonts.rajdhani(
                      fontSize: 14,
                      color: AppColors.muted,
                    ),
                  ),
                  Text(
                    '${(tempProgress * 100).toInt()}%',
                    style: GoogleFonts.orbitron(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neon,
                    ),
                  ),
                ],
              ),
              Slider(
                value: tempProgress,
                onChanged: (v) => setModalState(() => tempProgress = v),
                activeColor: AppColors.neon,
                inactiveColor: AppColors.bg2,
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  context.read<GoalsBloc>().add(
                    GoalsUpdateProgressRequested(
                      goalId: goal.id,
                      progress: tempProgress,
                    ),
                  );
                  Navigator.pop(ctx);
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.neon, AppColors.neon2],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'SAVE PROGRESS',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.orbitron(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                      letterSpacing: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmComplete(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {  // Add BuildContext parameter
        return AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Complete Quest?',
            style: GoogleFonts.orbitron(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          content: Text(
            'Mark "${goal.title}" as complete and earn +${goal.xpReward} XP?',
            style: GoogleFonts.rajdhani(
              fontSize: 15,
              color: AppColors.muted,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.rajdhani(
                  color: AppColors.muted,
                  fontSize: 14,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                context.read<GoalsBloc>().add(
                  GoalsCompleteRequested(goal: goal),
                );
                Navigator.pop(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.neon, AppColors.neon2],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'COMPLETE',
                  style: GoogleFonts.orbitron(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
