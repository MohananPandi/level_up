import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/goal.dart';

class GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const GoalCard({
    Key? key,
    required this.goal,
    required this.onTap,
    required this.onComplete,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        decoration: goal.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: goal.isCompleted
                            ? Colors.grey
                            : null,
                      ),
                    ),
                  ),
                  _buildPriorityChip(),
                  PopupMenuButton<String>(
                    onSelected: _handleMenuAction,
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'complete',
                        child: Row(
                          children: [
                            Icon(goal.isCompleted
                                ? Icons.radio_button_unchecked
                                : Icons.check_circle),
                            SizedBox(width: 8),
                            Text(goal.isCompleted
                                ? 'Mark Incomplete'
                                : 'Mark Complete'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 8),
              Text(
                goal.description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: goal.isCompleted ? Colors.grey : null,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 12),

              // Progress Bar
              LinearProgressIndicator(
                value: goal.progress / 100,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  goal.isCompleted ? Colors.green : Colors.blue,
                ),
              ),
              SizedBox(height: 8),

              Row(
                children: [
                  Text(
                    '${goal.progress.toInt()}% Complete',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Spacer(),
                  Text(
                    'Due: ${DateFormat('MMM dd, yyyy').format(goal.targetDate)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: _getDueDateColor(),
                    ),
                  ),
                ],
              ),

              if (goal.tags.isNotEmpty) ...[
                SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  children: goal.tags.take(3).map((tag) => Chip(
                    label: Text(tag, style: TextStyle(fontSize: 10)),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip() {
    Color color;
    switch (goal.priority) {
      case GoalPriority.urgent:
        color = Colors.red;
        break;
      case GoalPriority.high:
        color = Colors.orange;
        break;
      case GoalPriority.medium:
        color = Colors.yellow;
        break;
      case GoalPriority.low:
        color = Colors.green;
        break;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        goal.priority.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Color _getDueDateColor() {
    final now = DateTime.now();
    final difference = goal.targetDate.difference(now).inDays;

    if (difference < 0) return Colors.red;
    if (difference <= 3) return Colors.orange;
    return Colors.grey;
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'complete':
        onComplete();
        break;
      case 'edit':
        onEdit();
        break;
      case 'delete':
        onDelete();
        break;
    }
  }
}
