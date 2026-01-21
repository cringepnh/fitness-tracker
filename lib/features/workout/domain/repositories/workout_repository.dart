import 'package:fitness_tracker/features/workout/domain/entities/workout_entity.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_exercise_entity.dart';

/// Workout Repository Interface
/// Defines operations for workouts and workout_exercises collections
abstract class WorkoutRepository {
  /// Get all workouts for a user
  Stream<List<WorkoutEntity>> getWorkouts(String userId);
  
  /// Get active workout (if any)
  Future<WorkoutEntity?> getActiveWorkout(String userId);
  
  /// Create a new workout session
  Future<WorkoutEntity> createWorkout({
    required String userId,
    required String workoutName,
  });
  
  /// End a workout session
  Future<void> endWorkout(String workoutId);
  
  /// Get exercises in a workout
  Stream<List<WorkoutExerciseEntity>> getWorkoutExercises(String workoutId);
  
  /// Add exercise to workout
  Future<WorkoutExerciseEntity> addExerciseToWorkout({
    required String workoutId,
    required String exerciseId,
    required String exerciseName,
    required int orderIndex,
  });
  
  /// Update sets for a workout exercise
  Future<void> updateSets({
    required String workoutId,
    required String workoutExerciseId,
    required List<SetData> sets,
  });
  
  /// Delete workout
  Future<void> deleteWorkout(String workoutId);
}
