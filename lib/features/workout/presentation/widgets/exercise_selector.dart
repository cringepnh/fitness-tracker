import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/features/auth/presentation/providers/auth_provider.dart';
import 'package:fitness_tracker/features/workout/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/workout/presentation/providers/exercise_provider.dart';

/// Exercise Selector - Bottom sheet for selecting exercises
/// Translated from FlutterFlow's ExerciseSelector.dart
class ExerciseSelector extends StatelessWidget {
  final Function(ExerciseEntity) onExerciseSelected;

  const ExerciseSelector({
    super.key,
    required this.onExerciseSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Ensure exercises are loaded
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final exerciseProvider = Provider.of<ExerciseProvider>(context, listen: false);
      
      if (authProvider.currentUser != null && exerciseProvider.exercises.isEmpty) {
        exerciseProvider.loadExercises(authProvider.currentUser!.id);
      }
    });

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          // Title
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Select Exercise',
              style: AppTheme.headingMedium,
            ),
          ),
          
          const Divider(height: 1),
          
          // Exercise list
          Expanded(
            child: Consumer<ExerciseProvider>(
              builder: (context, exerciseProvider, child) {
                if (exerciseProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (exerciseProvider.exercises.isEmpty) {
                  return Center(
                    child: Text(
                      'No exercises available',
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: exerciseProvider.exercises.length,
                  itemBuilder: (context, index) {
                    final exercise = exerciseProvider.exercises[index];
                    
                    return ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          exercise.displayImage,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 50,
                            height: 50,
                            color: AppTheme.backgroundColor,
                            child: const Icon(Icons.fitness_center, size: 24),
                          ),
                        ),
                      ),
                      title: Text(exercise.name),
                      subtitle: exercise.muscleGroup != null
                          ? Text(
                              exercise.muscleGroup!,
                              style: TextStyle(color: AppTheme.textSecondary),
                            )
                          : null,
                      onTap: () => onExerciseSelected(exercise),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
