import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/models/goal_model.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/goal_event.dart';
import '../bloc/goal_state.dart';
import '../bloc/goals_bloc.dart';

class AddGoalPage extends StatefulWidget {
  final String userId;
  const AddGoalPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<AddGoalPage> createState() => _AddGoalPageState();
}

class _AddGoalPageState extends State<AddGoalPage> {
  final _titleController = TextEditingController();
  final _descController  = TextEditingController();

  GoalCategory _selectedCategory = GoalCategory.health;
  GoalPriority _selectedPriority = GoalPriority.medium;
  DateTime?    _targetDate;

  Map<String, String> _fieldErrors = {};

  final _categories = [
    {'cat': GoalCategory.health,   'label': 'Health',   'color': const Color(0xFF00F5A0)},
    {'cat': GoalCategory.career,   'label': 'Career',   'color': const Color(0xFF7B61FF)},
    {'cat': GoalCategory.finance,  'label': 'Finance',  'color': const Color(0xFFFF9F43)},
    {'cat': GoalCategory.learning, 'label': 'Learning', 'color': const Color(0xFF54A0FF)},
    {'cat': GoalCategory.personal, 'label': 'Personal', 'color': const Color(0xFFFF6B9D)},
  ];

  final _priorities = [
    {'pri': GoalPriority.low,    'label': 'Low',    'color': AppColors.neon},
    {'pri': GoalPriority.medium, 'label': 'Medium', 'color': const Color(0xFF54A0FF)},
    {'pri': GoalPriority.high,   'label': 'High',   'color': const Color(0xFFFF9F43)},
    {'pri': GoalPriority.urgent, 'label': 'Urgent', 'color': AppColors.danger},
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  int get _calculatedXp {
    int xp = 100;
    switch (_selectedPriority) {
      case GoalPriority.low:    xp = 100; break;
      case GoalPriority.medium: xp = 200; break;
      case GoalPriority.high:   xp = 300; break;
      case GoalPriority.urgent: xp = 400; break;
    }
    switch (_selectedCategory) {
      case GoalCategory.health:
      case GoalCategory.learning: xp += 50;  break;
      case GoalCategory.career:
      case GoalCategory.finance:  xp += 100; break;
      default:                    xp += 25;  break;
    }
    return xp;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: BlocListener<GoalsBloc, GoalsState>(
        listener: (context, state) {
          if (state is GoalAddSuccess) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Row(
                  children: [
                    const Icon(Icons.bolt_rounded,
                        color: AppColors.neon, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Quest launched! +$_calculatedXp XP on completion',
                      style: GoogleFonts.rajdhani(
                          fontSize: 14, color: AppColors.text),
                    ),
                  ],
                ),
                backgroundColor: AppColors.card,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: AppColors.neon.withOpacity(0.4)),
                ),
              ),
            );
          }
          if (state is GoalsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message,
                    style: GoogleFonts.rajdhani(
                        fontSize: 14, color: AppColors.text)),
                backgroundColor: AppColors.danger,
              ),
            );
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              // ── Top Bar ─────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppColors.neon.withOpacity(0.15)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: AppColors.text, size: 16),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'NEW QUEST',
                          style: GoogleFonts.orbitron(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                            letterSpacing: 3,
                          ),
                        ),
                        Text(
                          'Define your next goal',
                          style: GoogleFonts.rajdhani(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.neon.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.neon.withOpacity(0.3)),
                      ),
                      child: Text(
                        '+$_calculatedXp XP',
                        style: GoogleFonts.orbitron(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.neon,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Scrollable Form ──────────────────────────────
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),

                      // Title
                      _buildLabel('Quest Title *'),
                      _buildTextField(
                        controller: _titleController,
                        hint: 'What is your goal?',
                        errorKey: 'title',
                        onChanged: (_) =>
                            setState(() => _fieldErrors.remove('title')),
                      ),
                      const SizedBox(height: 18),

                      // Description
                      _buildLabel('Description'),
                      _buildTextField(
                        controller: _descController,
                        hint: 'What does success look like?',
                        maxLines: 3,
                        errorKey: 'desc',
                      ),
                      const SizedBox(height: 18),

                      // Category
                      _buildLabel('Category'),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _categories.map((item) {
                          final cat   = item['cat'] as GoalCategory;
                          final color = item['color'] as Color;
                          final active = _selectedCategory == cat;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 9),
                              decoration: BoxDecoration(
                                color: active
                                    ? color.withOpacity(0.15)
                                    : AppColors.card,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: active
                                      ? color.withOpacity(0.6)
                                      : AppColors.neon.withOpacity(0.1),
                                ),
                              ),
                              child: Text(
                                item['label'] as String,
                                style: GoogleFonts.rajdhani(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: active ? color : AppColors.muted,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Priority
                      _buildLabel('Priority Level'),
                      Row(
                        children: _priorities.asMap().entries.map((entry) {
                          final i     = entry.key;
                          final item  = entry.value;
                          final pri   = item['pri'] as GoalPriority;
                          final color = item['color'] as Color;
                          final active = _selectedPriority == pri;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedPriority = pri),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: EdgeInsets.only(
                                  left: i == 0 ? 0 : 4,
                                  right: i == 3 ? 0 : 4,
                                ),
                                padding:
                                const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: active
                                      ? color.withOpacity(0.15)
                                      : AppColors.card,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: active
                                        ? color.withOpacity(0.6)
                                        : AppColors.neon.withOpacity(0.1),
                                  ),
                                ),
                                child: Text(
                                  item['label'] as String,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.rajdhani(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: active ? color : AppColors.muted,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),

                      // Target Date
                      _buildLabel('Target Date *'),
                      GestureDetector(
                        onTap: _pickDate,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _fieldErrors.containsKey('date')
                                  ? AppColors.danger.withOpacity(0.6)
                                  : _targetDate != null
                                  ? AppColors.neon.withOpacity(0.4)
                                  : AppColors.neon.withOpacity(0.12),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                color: _targetDate != null
                                    ? AppColors.neon
                                    : AppColors.muted,
                                size: 18,
                              ),
                              const SizedBox(width: 12),
                              Text(
                                _targetDate != null
                                    ? '${_targetDate!.day}/${_targetDate!.month}/${_targetDate!.year}'
                                    : 'Pick a deadline...',
                                style: GoogleFonts.rajdhani(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _targetDate != null
                                      ? AppColors.neon
                                      : AppColors.muted,
                                ),
                              ),
                              const Spacer(),
                              if (_targetDate != null)
                                Text(
                                  '${_targetDate!.difference(DateTime.now()).inDays}d',
                                  style: GoogleFonts.orbitron(
                                    fontSize: 11,
                                    color: AppColors.neon,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (_fieldErrors.containsKey('date'))
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline_rounded,
                                  color: AppColors.danger, size: 13),
                              const SizedBox(width: 4),
                              Text(
                                _fieldErrors['date']!,
                                style: GoogleFonts.rajdhani(
                                  fontSize: 12,
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 32),

                      // Submit Button
                      BlocBuilder<GoalsBloc, GoalsState>(
                        builder: (context, state) {
                          final isLoading = state is GoalsLoaded &&
                              state.isAdding;
                          return GestureDetector(
                            onTap: isLoading ? null : _launchQuest,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: double.infinity,
                              padding:
                              const EdgeInsets.symmetric(vertical: 18),
                              decoration: BoxDecoration(
                                gradient: isLoading
                                    ? null
                                    : const LinearGradient(
                                  colors: [
                                    AppColors.neon,
                                    AppColors.neon2,
                                  ],
                                ),
                                color: isLoading ? AppColors.card : null,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: isLoading
                                    ? []
                                    : [
                                  BoxShadow(
                                    color: AppColors.neon
                                        .withOpacity(0.35),
                                    blurRadius: 20,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: isLoading
                                  ? const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: AppColors.neon,
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                                  : Text(
                                'LAUNCH QUEST',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.orbitron(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black,
                                  letterSpacing: 3,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Launch quest ──────────────────────────────────────────────
  void _launchQuest() {
    final errors = <String, String>{};

    if (_titleController.text.trim().isEmpty) {
      errors['title'] = 'Quest title is required';
    } else if (_titleController.text.trim().length < 3) {
      errors['title'] = 'Title must be at least 3 characters';
    }

    if (_targetDate == null) {
      errors['date'] = 'Please select a target date';
    }

    if (errors.isNotEmpty) {
      setState(() => _fieldErrors = errors);
      return;
    }

    context.read<GoalsBloc>().add(
      GoalsAddRequested(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
        targetDate: _targetDate!,
        userId: widget.userId,
      ),
    );
  }

  Future<void> _pickDate() async {
    setState(() => _fieldErrors.remove('date'));
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 14)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.neon,
            surface: AppColors.card,
            onSurface: AppColors.text,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _targetDate = picked);
  }

  // ─── Helpers ──────────────────────────────────────────────────
  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.rajdhani(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.neon,
          letterSpacing: 2.5,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required String errorKey,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    final hasError = _fieldErrors.containsKey(errorKey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          maxLines: maxLines,
          onChanged: onChanged,
          style: GoogleFonts.rajdhani(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppColors.text,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
            GoogleFonts.rajdhani(fontSize: 15, color: AppColors.muted),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(
                horizontal: 18, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: hasError
                    ? AppColors.danger.withOpacity(0.6)
                    : AppColors.neon.withOpacity(0.12),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: hasError
                    ? AppColors.danger
                    : AppColors.neon.withOpacity(0.5),
                width: 1.5,
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: AppColors.danger, size: 13),
                const SizedBox(width: 4),
                Text(
                  _fieldErrors[errorKey]!,
                  style: GoogleFonts.rajdhani(
                    fontSize: 12,
                    color: AppColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
