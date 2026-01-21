import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_entity.dart';
import 'package:fitness_tracker/features/workout/presentation/providers/workout_provider.dart';
import 'package:fitness_tracker/features/workout/presentation/widgets/exercise_selector.dart';
import 'package:fitness_tracker/features/dashboard/presentation/screens/dashboard_screen.dart';

/// Active Workout Screen - Current workout session
/// Translated from FlutterFlow's ActiveWorkout.dart
class ActiveWorkoutScreen extends StatelessWidget {
  final String workoutId;

  const ActiveWorkoutScreen({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    return Consumer<WorkoutProvider>(
      builder: (context, workoutProvider, child) {
        final workout = workoutProvider.activeWorkout;
        
        if (workout == null) {
          return Scaffold(
            backgroundColor: AppTheme.backgroundColor,
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return _ActiveWorkoutContent(
          workout: workout,
          workoutProvider: workoutProvider,
        );
      },
    );
  }
}

class _ActiveWorkoutContent extends StatelessWidget {
  final WorkoutEntity workout;
  final WorkoutProvider workoutProvider;

  const _ActiveWorkoutContent({
    required this.workout,
    required this.workoutProvider,
  });

  void _showExerciseSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: MediaQuery.of(context).viewInsets,
        child: ExerciseSelector(
          onExerciseSelected: (exercise) async {
            final success = await workoutProvider.addExercise(
              exerciseId: exercise.id,
              exerciseName: exercise.name,
            );
            if (context.mounted && success) {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
    );
  }

  Future<void> _finishWorkout(BuildContext context) async {
    await workoutProvider.endWorkout();
    if (context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: const Text('Active Workout', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with workout name and finish button
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    workout.workoutName,
                    style: AppTheme.headingSmall,
                  ),
                  ElevatedButton(
                    onPressed: () => _finishWorkout(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.errorColor,
                    ),
                    child: const Text('Finish'),
                  ),
                ],
              ),
            ),
            
            // Exercises list
            Expanded(
              child: workoutProvider.activeWorkoutExercises.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.fitness_center,
                            size: 64,
                            color: AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No exercises added yet',
                            style: AppTheme.bodyLarge.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: workoutProvider.activeWorkoutExercises.length,
                      itemBuilder: (context, index) {
                        final exercise = workoutProvider.activeWorkoutExercises[index];
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          height: 100,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 16),
                                  child: Text(
                                    exercise.exerciseName,
                                    style: AppTheme.bodyLarge.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(right: 16),
                                child: Text(
                                  '${exercise.totalSets} Sets',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            
            // Add exercise button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () => _showExerciseSelector(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Exercise'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
