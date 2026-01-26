import 'package:flutter/material.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';

/// Rename Workout Widget - Bottom sheet for renaming a workout
/// Translated from FlutterFlow's RenameWorkout.dart
class RenameWorkoutWidget extends StatefulWidget {
  final String currentName;
  final Function(String newName) onRename;

  const RenameWorkoutWidget({
    super.key,
    required this.currentName,
    required this.onRename,
  });

  @override
  State<RenameWorkoutWidget> createState() => _RenameWorkoutWidgetState();
}

class _RenameWorkoutWidgetState extends State<RenameWorkoutWidget> {
  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Workout name cannot be empty.'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    widget.onRename(newName);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppTheme.textSecondary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            Text(
              'Rename Workout',
              textAlign: TextAlign.center,
              style: AppTheme.headingMedium,
            ),
            const SizedBox(height: 24),
            
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Workout Name',
                filled: true,
                fillColor: AppTheme.backgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
