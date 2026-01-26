import 'package:flutter/material.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';

/// Set Entry Widget - Bottom sheet for logging weight and reps
/// Translated from FlutterFlow's SetEntry.dart
class SetEntryWidget extends StatefulWidget {
  final String exerciseId;
  final String exerciseName;
  final Function(double weight, int reps) onSave;

  const SetEntryWidget({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    required this.onSave,
  });

  @override
  State<SetEntryWidget> createState() => _SetEntryWidgetState();
}

class _SetEntryWidgetState extends State<SetEntryWidget> {
  final _weightController = TextEditingController();
  final _repsController = TextEditingController();

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _saveSet() {
    final weightText = _weightController.text.trim();
    final repsText = _repsController.text.trim();

    if (weightText.isEmpty || repsText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Weight/Reps cannot be empty.'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    final weight = double.tryParse(weightText);
    final reps = int.tryParse(repsText);

    if (weight == null || reps == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter valid numbers.'),
          backgroundColor: AppTheme.errorColor,
          duration: const Duration(milliseconds: 1500),
        ),
      );
      return;
    }

    widget.onSave(weight, reps);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 350,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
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
            
            // Title
            Text(
              'Log Set',
              textAlign: TextAlign.center,
              style: AppTheme.headingMedium,
            ),
            const SizedBox(height: 8),
            Text(
              widget.exerciseName,
              textAlign: TextAlign.center,
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            
            // Weight and Reps inputs
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Weight (kg)',
                      filled: true,
                      fillColor: AppTheme.backgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _repsController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Reps',
                      filled: true,
                      fillColor: AppTheme.backgroundColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Save button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saveSet,
                child: const Text('Save Set'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
