import 'package:fitness_tracker/features/workout/domain/entities/exercise_entity.dart';

/// Exercise Repository Interface
/// Defines operations for the exercises collection
abstract class ExerciseRepository {
  /// Get all exercises (built-in + user's custom)
  Stream<List<ExerciseEntity>> getExercises(String userId);
  
  /// Get exercise by ID
  Future<ExerciseEntity?> getExerciseById(String id);
  
  /// Create a custom exercise
  Future<ExerciseEntity> createExercise({
    required String name,
    required String muscleGroup,
    String? previewImage,
    required String userId,
  });
  
  /// Delete a custom exercise
  Future<void> deleteExercise(String id);
}
