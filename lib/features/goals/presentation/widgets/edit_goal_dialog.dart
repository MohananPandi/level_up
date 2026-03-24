import 'package:flutter/material.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/goal.dart';

class EditGoalDialog extends StatefulWidget {
  final Goal goal;
  final Function(Goal) onGoalUpdated;

  const EditGoalDialog({
    Key? key,
    required this.goal,
    required this.onGoalUpdated,
  }) : super(key: key);

  @override
  _EditGoalDialogState createState() => _EditGoalDialogState();
}

class _EditGoalDialogState extends State<EditGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _tagsController;

  late GoalPriority _selectedPriority;
  late GoalCategory _selectedCategory;
  late DateTime _selectedDate;
  late double _progress;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.goal.title);
    _descriptionController = TextEditingController(text: widget.goal.description);
    _tagsController = TextEditingController(text: widget.goal.tags.join(', '));
    _selectedPriority = widget.goal.priority;
    _selectedCategory = widget.goal.category;
    _selectedDate = widget.goal.targetDate;
    _progress = widget.goal.progress;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: BoxConstraints(maxHeight: 700),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Edit Goal',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),

                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Goal Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: Validators.validateGoalTitle,
                ),
                SizedBox(height: 16),

                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                  validator: Validators.validateGoalDescription,
                ),
                SizedBox(height: 16),

                DropdownButtonFormField<GoalCategory>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                  ),
                  items: GoalCategory.values.map((category) =>
                      DropdownMenuItem(
                        value: category,
                        child: Text(category.name.toUpperCase()),
                      ),
                  ).toList(),
                  onChanged: (value) => setState(() => _selectedCategory = value!),
                ),
                SizedBox(height: 16),

                DropdownButtonFormField<GoalPriority>(
                  value: _selectedPriority,
                  decoration: InputDecoration(
                    labelText: 'Priority',
                    border: OutlineInputBorder(),
                  ),
                  items: GoalPriority.values.map((priority) =>
                      DropdownMenuItem(
                        value: priority,
                        child: Text(priority.name.toUpperCase()),
                      ),
                  ).toList(),
                  onChanged: (value) => setState(() => _selectedPriority = value!),
                ),
                SizedBox(height: 16),

                InkWell(
                  onTap: _selectDate,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Target Date',
                      border: OutlineInputBorder(),
                    ),
                    child: Text(
                      '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                    ),
                  ),
                ),
                SizedBox(height: 16),

                Text('Progress: ${_progress.toInt()}%'),
                Slider(
                  value: _progress,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  onChanged: (value) => setState(() => _progress = value),
                ),
                SizedBox(height: 16),

                TextFormField(
                  controller: _tagsController,
                  decoration: InputDecoration(
                    labelText: 'Tags (comma separated)',
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text('Cancel'),
                    ),
                    ElevatedButton(
                      onPressed: _updateGoal,
                      child: Text('Update Goal'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365 * 5)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _updateGoal() {
    if (_formKey.currentState!.validate()) {
      final tags = _tagsController.text
          .split(',')
          .map((tag) => tag.trim())
          .where((tag) => tag.isNotEmpty)
          .toList();

      final updatedGoal = widget.goal.copyWith(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        priority: _selectedPriority,
        category: _selectedCategory,
        targetDate: _selectedDate,
        progress: _progress,
        isCompleted: _progress >= 100.0,
        tags: tags,
        updatedAt: DateTime.now(),
      );

      widget.onGoalUpdated(updatedGoal);
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    super.dispose();
  }
}
