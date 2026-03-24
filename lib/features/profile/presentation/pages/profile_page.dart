import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/goal_model.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/sevices/firebase_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/screens/login_page.dart';
import '../../../goals/presentation/bloc/goal_state.dart';
import '../../../goals/presentation/bloc/goals_bloc.dart';

class ProfilePage extends StatefulWidget {
  final UserModel user;
  const ProfilePage({Key? key, required this.user}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isEditingName = false;
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context)),
              SliverToBoxAdapter(child: _buildProfileCard(context)),
              SliverToBoxAdapter(child: _buildStatsRow()),
              SliverToBoxAdapter(child: _buildAchievements()),
              SliverToBoxAdapter(child: _buildSettings(context)),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Header ─────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'PROFILE',
            style: GoogleFonts.orbitron(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.text,
              letterSpacing: 3,
            ),
          ),
          GestureDetector(
            onTap: () => _confirmLogout(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: AppColors.danger.withOpacity(0.3), width: 1),
              ),
              child: Row(
                children: [
                  const Icon(Icons.logout_rounded,
                      color: AppColors.danger, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'LOGOUT',
                    style: GoogleFonts.orbitron(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Profile Card ────────────────────────────────────────────────
  Widget _buildProfileCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.neon.withOpacity(0.1),
            AppColors.neon2.withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.neon.withOpacity(0.2), width: 1),
      ),
      child: Column(
        children: [
          // Avatar circle with initial
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.neon, AppColors.neon2],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.neon.withOpacity(0.35),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                widget.user.name.isNotEmpty
                    ? widget.user.name[0].toUpperCase()
                    : 'U',
                style: GoogleFonts.orbitron(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Colors.black,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Editable name
          if (_isEditingName)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 170,
                  child: TextField(
                    controller: _nameController,
                    autofocus: true,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.orbitron(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: AppColors.bg2,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                            color: AppColors.neon.withOpacity(0.4)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                            color: AppColors.neon, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    final name = _nameController.text.trim();
                    if (name.isNotEmpty && name != widget.user.name) {
                      await context.read<FirebaseService>().updateUserName(
                        widget.user.id,
                        name,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Name updated!',
                              style: GoogleFonts.rajdhani(
                                  fontSize: 14, color: AppColors.text),
                            ),
                            backgroundColor: AppColors.card,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                  color: AppColors.neon.withOpacity(0.3)),
                            ),
                          ),
                        );
                      }
                    }
                    setState(() => _isEditingName = false);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.neon.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.neon.withOpacity(0.3)),
                    ),
                    child: const Icon(Icons.check_rounded,
                        color: AppColors.neon, size: 18),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () {
                    _nameController.text = widget.user.name;
                    setState(() => _isEditingName = false);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.close_rounded,
                        color: AppColors.danger, size: 18),
                  ),
                ),
              ],
            )
          else
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    widget.user.name,
                    style: GoogleFonts.orbitron(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() => _isEditingName = true),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit_rounded,
                        color: AppColors.muted, size: 14),
                  ),
                ),
              ],
            ),

          const SizedBox(height: 6),
          Text(
            widget.user.email,
            style: GoogleFonts.rajdhani(
              fontSize: 14,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Member since ${DateFormat('MMMM yyyy').format(widget.user.createdAt)}',
            style: GoogleFonts.rajdhani(
              fontSize: 12,
              color: AppColors.muted.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 20),

          // Level + XP Row
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.neon, AppColors.neon2],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neon.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'LEVEL ${widget.user.level}',
                        style: GoogleFonts.orbitron(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: Colors.black,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Current rank',
                        style: GoogleFonts.rajdhani(
                          fontSize: 11,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.bg2,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.neon.withOpacity(0.15)),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${widget.user.totalXp} XP',
                        style: GoogleFonts.orbitron(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.neon,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Total earned',
                        style: GoogleFonts.rajdhani(
                          fontSize: 11,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // XP progress bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'XP TO NEXT LEVEL',
                    style: GoogleFonts.orbitron(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.neon,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    '${widget.user.currentXp} / ${widget.user.maxXpForLevel}',
                    style: GoogleFonts.rajdhani(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                    builder: (_, c) => AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      height: 8,
                      width: c.maxWidth *
                          widget.user.xpProgress.clamp(0.0, 1.0),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.neon, AppColors.neon2],
                        ),
                        borderRadius: BorderRadius.circular(4),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.neon.withOpacity(0.4),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Stats Row ───────────────────────────────────────────────────
  Widget _buildStatsRow() {
    return BlocBuilder<GoalsBloc, GoalsState>(
      builder: (context, state) {
        final goals =
        state is GoalsLoaded ? state.goals : [];
        final completed =
            goals.where((g) => g.status == GoalStatus.completed).length;
        final active =
            goals.where((g) => g.status == GoalStatus.active).length;

        final stats = [
          {
            'label': 'COMPLETED',
            'value': '$completed',
            'color': AppColors.neon
          },
          {
            'label': 'ACTIVE',
            'value': '$active',
            'color': const Color(0xFF54A0FF)
          },
          {
            'label': 'STREAK',
            'value': '${widget.user.streakDays}d',
            'color': const Color(0xFFFF9F43)
          },
          {
            'label': 'TOTAL',
            'value': '${widget.user.totalGoals}',
            'color': const Color(0xFFFF6B9D)
          },
        ];

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Row(
            children: stats.map((stat) {
              final color = stat['color'] as Color;
              return Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: color.withOpacity(0.15), width: 1),
                  ),
                  child: Column(
                    children: [
                      Text(
                        stat['value'] as String,
                        style: GoogleFonts.orbitron(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        stat['label'] as String,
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
      },
    );
  }

  // ─── Achievements ────────────────────────────────────────────────
  Widget _buildAchievements() {
    final achievements = _getAchievements();

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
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
            'ACHIEVEMENTS',
            style: GoogleFonts.orbitron(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: achievements
                .map((a) => _AchievementBadge(
              label: a['label'] as String,
              icon: a['icon'] as IconData,
              unlocked: a['unlocked'] as bool,
              color: a['color'] as Color,
            ))
                .toList(),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getAchievements() {
    final completed = widget.user.goalsCompleted;
    final level     = widget.user.level;
    return [
      {
        'label': 'First Quest',
        'icon': Icons.flag_rounded,
        'unlocked': completed >= 1,
        'color': AppColors.neon,
      },
      {
        'label': '5 Quests',
        'icon': Icons.star_rounded,
        'unlocked': completed >= 5,
        'color': const Color(0xFFFF9F43),
      },
      {
        'label': '10 Quests',
        'icon': Icons.military_tech_rounded,
        'unlocked': completed >= 10,
        'color': const Color(0xFF7B61FF),
      },
      {
        'label': 'Level 5',
        'icon': Icons.bolt_rounded,
        'unlocked': level >= 5,
        'color': const Color(0xFF54A0FF),
      },
      {
        'label': 'Level 10',
        'icon': Icons.diamond_rounded,
        'unlocked': level >= 10,
        'color': const Color(0xFFFF6B9D),
      },
      {
        'label': 'XP Master',
        'icon': Icons.workspace_premium_rounded,
        'unlocked': widget.user.totalXp >= 5000,
        'color': const Color(0xFFFF9F43),
      },
    ];
  }

  // ─── Settings ────────────────────────────────────────────────────
  Widget _buildSettings(BuildContext context) {
    final items = [
      {
        'icon': Icons.person_outline_rounded,
        'label': 'Edit Name',
        'subtitle': 'Change your display name',
        'onTap': () => setState(() => _isEditingName = true),
        'color': AppColors.neon,
      },
      {
        'icon': Icons.notifications_outlined,
        'label': 'Notifications',
        'subtitle': 'Goal reminders & alerts',
        'onTap': () => _showComingSoon(context),
        'color': const Color(0xFFFF9F43),
      },
      {
        'icon': Icons.shield_outlined,
        'label': 'Privacy',
        'subtitle': 'Manage your data',
        'onTap': () => _showComingSoon(context),
        'color': const Color(0xFF54A0FF),
      },
      {
        'icon': Icons.help_outline_rounded,
        'label': 'Help & Support',
        'subtitle': 'Get assistance',
        'onTap': () => _showComingSoon(context),
        'color': const Color(0xFF7B61FF),
      },
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.neon.withOpacity(0.1), width: 1),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item  = entry.value;
          final color = item['color'] as Color;
          final isLast = index == items.length - 1;

          return GestureDetector(
            onTap: item['onTap'] as VoidCallback,
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                border: isLast
                    ? null
                    : Border(
                    bottom: BorderSide(
                        color: AppColors.neon.withOpacity(0.06))),
              ),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(item['icon'] as IconData,
                        color: color, size: 18),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['label'] as String,
                          style: GoogleFonts.rajdhani(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        Text(
                          item['subtitle'] as String,
                          style: GoogleFonts.rajdhani(
                            fontSize: 12,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: AppColors.muted, size: 14),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────
  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text(
          'LOG OUT?',
          style: GoogleFonts.orbitron(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        content: Text(
          'Your progress is saved. See you next time!',
          style: GoogleFonts.rajdhani(
              fontSize: 15, color: AppColors.muted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.rajdhani(color: AppColors.muted),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              context
                  .read<AuthBloc>()
                  .add(AuthLogoutRequested());
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.danger.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                    color: AppColors.danger.withOpacity(0.4)),
              ),
              child: Text(
                'LOG OUT',
                style: GoogleFonts.orbitron(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.construction_rounded,
                color: Color(0xFFFF9F43), size: 18),
            const SizedBox(width: 8),
            Text(
              'Coming soon!',
              style: GoogleFonts.rajdhani(
                  fontSize: 14, color: AppColors.text),
            ),
          ],
        ),
        backgroundColor: AppColors.card,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFFF9F43), width: 0.5),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ─── Achievement Badge Widget ────────────────────────────────────
class _AchievementBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool unlocked;
  final Color color;

  const _AchievementBadge({
    required this.label,
    required this.icon,
    required this.unlocked,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: unlocked ? color.withOpacity(0.12) : AppColors.bg2,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: unlocked ? color.withOpacity(0.4) : AppColors.muted.withOpacity(0.15),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: unlocked ? color : AppColors.muted.withOpacity(0.4),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.rajdhani(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: unlocked ? color : AppColors.muted.withOpacity(0.4),
              letterSpacing: 0.5,
            ),
          ),
          if (!unlocked) ...[
            const SizedBox(width: 4),
            Icon(
              Icons.lock_rounded,
              size: 10,
              color: AppColors.muted.withOpacity(0.4),
            ),
          ],
        ],
      ),
    );
  }
}
