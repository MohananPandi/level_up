import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/goal_model.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/goal.dart' hide GoalCategory, GoalPriority;
import '../bloc/goal_event.dart';
import '../bloc/goal_state.dart';
import '../bloc/goals_bloc.dart';
import '../widgets/edit_goal_dialog.dart';
import '../widgets/goal_card.dart';
import '../widgets/add_goal_dialog.dart';
import 'goals_detail_page.dart';

class GoalsPage extends StatefulWidget {
  const GoalsPage({super.key});

  @override
  State<GoalsPage> createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> with TickerProviderStateMixin {
  late TabController _tabController;

  GoalCategory? _selectedCategory;
  GoalPriority? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadGoals();
  }

  void _loadGoals() {
    final authState = context.read<AuthBloc>().state;

    if (authState is AuthAuthenticated) {
      context.read<GoalsBloc>().add(
        GoalsStartListening(userId: authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Goals'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'All'),
            Tab(icon: Icon(Icons.pending), text: 'Active'),
            Tab(icon: Icon(Icons.check_circle), text: 'Completed'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'profile', child: Text('Profile')),
              PopupMenuItem(value: 'logout', child: Text('Logout')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedCategory != null || _selectedPriority != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Wrap(
                spacing: 8,
                children: [
                  if (_selectedCategory != null)
                    Chip(
                      label: Text(_selectedCategory!.name.toUpperCase()),
                      onDeleted: () =>
                          setState(() => _selectedCategory = null),
                    ),
                  if (_selectedPriority != null)
                    Chip(
                      label: Text(_selectedPriority!.name.toUpperCase()),
                      onDeleted: () =>
                          setState(() => _selectedPriority = null),
                    ),
                ],
              ),
            ),
          Expanded(
            child: BlocBuilder<GoalsBloc, GoalsState>(
              builder: (context, state) {
                if (state is GoalsLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is GoalsError) {
                  return _buildErrorView(state.message);
                }

                if (state is GoalsLoaded) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildGoalsList(
                        _filterGoals(state.goals.map((g) => g.toEntity()).toList()),
                      ),
                      _buildGoalsList(
                        _filterGoals(
                            state.goals
                                .map((g) => g.toEntity())
                                .where((g) => !g.isCompleted)
                                .toList()
                        ),
                      ),
                      _buildGoalsList(
                        _filterGoals(
                            state.goals
                                .map((g) => g.toEntity())
                                .where((g) => g.isCompleted)
                                .toList()
                        ),
                      ),
                    ],
                  );
                }

                return _buildEmptyView();
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGoalDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Goal> _filterGoals(List<Goal> goals) {
    var filtered = goals;

    if (_selectedCategory != null) {
      filtered =
          filtered.where((g) => g.category == _selectedCategory).toList();
    }

    if (_selectedPriority != null) {
      filtered =
          filtered.where((g) => g.priority == _selectedPriority).toList();
    }

    return filtered;
  }

  Widget _buildGoalsList(List<Goal> goals) {
    if (goals.isEmpty) {
      return _buildEmptyView();
    }

    return RefreshIndicator(
      onRefresh: () async => _loadGoals(),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: goals.length,
        itemBuilder: (context, index) {
          final goal = goals[index];

          return GoalCard(
            goal: goal,
            onTap: () => _showGoalDetails(goal),
            onComplete: () => _toggleGoalCompletion(goal),
            onEdit: () => _editGoal(goal),
            onDelete: () => _deleteGoal(goal),
          );
        },
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.track_changes, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No goals yet',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create your first goal',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $message'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadGoals,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog() {
    showDialog(
      context: context,
      builder: (context) => AddGoalDialog(
        onGoalCreated: (goal) {
          final authState = context.read<AuthBloc>().state;

          if (authState is AuthAuthenticated) {
            context.read<GoalsBloc>().add(
              GoalsAddRequested(
                title: goal['title'],
                description: goal['description'],
                category: goal['category'],
                priority: goal['priority'],
                targetDate: goal['targetDate'],
                userId: authState.user.id,
              ),
            );
          }
        },
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Filter Goals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<GoalCategory>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem(
                    value: null, child: Text('All Categories')),
                ...GoalCategory.values.map(
                      (c) => DropdownMenuItem(
                    value: c,
                    child: Text(c.name.toUpperCase()),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _selectedCategory = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<GoalPriority>(
              value: _selectedPriority,
              decoration: const InputDecoration(labelText: 'Priority'),
              items: [
                const DropdownMenuItem(
                    value: null, child: Text('All Priorities')),
                ...GoalPriority.values.map(
                      (p) => DropdownMenuItem(
                    value: p,
                    child: Text(p.name.toUpperCase()),
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _selectedPriority = v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Search Goals'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Search goals',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }

  void _showGoalDetails(Goal goal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalDetailsPage(goal: goal),
      ),
    );
  }

  void _toggleGoalCompletion(Goal goal) {
    final goalModel = GoalModel(
      id: goal.id,
      title: goal.title,
      description: goal.description,
      category: GoalCategory.values[goal.category.index],
      priority: GoalPriority.values[goal.priority.index],
      status: goal.isCompleted ? GoalStatus.completed : GoalStatus.active,
      createdAt: goal.createdAt,
      targetDate: goal.targetDate,
      progress: goal.progress,
      xpReward: 100,
      userId: goal.userId,
    );

    context.read<GoalsBloc>().add(
      GoalsCompleteRequested(goal: goalModel),
    );
  }
  void _editGoal(Goal goal) {
    showDialog(
      context: context,
      builder: (_) => EditGoalDialog(
        goal: goal,
        onGoalUpdated: (updatedGoal) {
          context.read<GoalsBloc>().add(
            GoalsUpdateProgressRequested(
              goalId: updatedGoal.id,
              progress: updatedGoal.progress,
            ),
          );
        },
      ),
    );
  }

  void _deleteGoal(Goal goal) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Goal'),
        content: Text('Are you sure you want to delete "${goal.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              context.read<GoalsBloc>().add(
                GoalsDeleteRequested(goalId: goal.id, userId: goal.userId),
              );
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    if (action == 'logout') {
      context.read<AuthBloc>().add(AuthLogoutRequested());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}