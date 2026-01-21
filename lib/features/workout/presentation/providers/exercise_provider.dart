import 'package:flutter/foundation.dart';
import 'package:fitness_tracker/features/workout/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/workout/domain/repositories/exercise_repository.dart';

/// Exercise Provider - Manages exercise library state
class ExerciseProvider extends ChangeNotifier {
  final ExerciseRepository _exerciseRepository;
  
  List<ExerciseEntity> _exercises = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;

  ExerciseProvider({required ExerciseRepository exerciseRepository})
      : _exerciseRepository = exerciseRepository;

  // Getters
  List<ExerciseEntity> get exercises => _exercises;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Filter exercises by muscle group
  List<ExerciseEntity> getByMuscleGroup(String muscleGroup) {
    return _exercises
        .where((e) => e.muscleGroup == muscleGroup)
        .toList();
  }

  /// Initialize stream listener for exercises
  void loadExercises(String userId) {
    _userId = userId;
    _isLoading = true;
    notifyListeners();

    _exerciseRepository.getExercises(userId).listen(
      (exercises) {
        _exercises = exercises;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load exercises: $error';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  /// Create a new custom exercise
  Future<bool> createExercise({
    required String name,
    required String muscleGroup,
    String? previewImage,
  }) async {
    if (_userId == null) return false;
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _exerciseRepository.createExercise(
        name: name,
        muscleGroup: muscleGroup,
        previewImage: previewImage,
        userId: _userId!,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create exercise: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a custom exercise
  Future<bool> deleteExercise(String id) async {
    try {
      await _exerciseRepository.deleteExercise(id);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete exercise: $e';
      notifyListeners();
      return false;
    }
  }
}
