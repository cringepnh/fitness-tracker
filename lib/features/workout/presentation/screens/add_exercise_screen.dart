import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/features/workout/presentation/providers/exercise_provider.dart';

/// Add Exercise Screen - Create custom exercise
/// Translated from FlutterFlow's AddExercise.dart
class AddExerciseScreen extends StatefulWidget {
  const AddExerciseScreen({super.key});

  @override
  State<AddExerciseScreen> createState() => _AddExerciseScreenState();
}

class _AddExerciseScreenState extends State<AddExerciseScreen> {
  final _nameController = TextEditingController();
  final _imageController = TextEditingController();
  String? _selectedMuscleGroup;
  
  final List<String> _muscleGroups = [
    'Chest',
    'Back',
    'Legs',
    'Shoulders',
    'Arms',
    'Core',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  Future<void> _createExercise() async {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter exercise name')),
      );
      return;
    }

    if (_selectedMuscleGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a muscle group')),
      );
      return;
    }

    final exerciseProvider = Provider.of<ExerciseProvider>(context, listen: false);
    
    final success = await exerciseProvider.createExercise(
      name: _nameController.text,
      muscleGroup: _selectedMuscleGroup!,
      previewImage: _imageController.text.isNotEmpty ? _imageController.text : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(exerciseProvider.errorMessage ?? 'Failed to create exercise'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: const Text('Add Exercise', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pop(),
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Exercise', style: AppTheme.headingLarge),
              const SizedBox(height: 24),
              
              // Exercise name
              SizedBox(
                width: 250,
                child: TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Exercise Name',
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Muscle group dropdown
              Container(
                width: 250,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedMuscleGroup,
                    hint: const Text('Muscle Group'),
                    isExpanded: true,
                    items: _muscleGroups.map((group) {
                      return DropdownMenuItem(value: group, child: Text(group));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedMuscleGroup = val),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Image URL
              SizedBox(
                width: 250,
                child: TextField(
                  controller: _imageController,
                  decoration: InputDecoration(
                    labelText: 'Image Link (URL)',
                    hintText: 'Paste a link to a generic image',
                    filled: true,
                    fillColor: AppTheme.surfaceColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Create button
              Consumer<ExerciseProvider>(
                builder: (context, provider, _) {
                  return SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isLoading ? null : _createExercise,
                      child: provider.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Create Exercise'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
