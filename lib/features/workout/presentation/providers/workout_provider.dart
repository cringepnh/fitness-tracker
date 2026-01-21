import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_entity.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_exercise_entity.dart';
import 'package:fitness_tracker/features/workout/domain/repositories/workout_repository.dart';

/// Workout Provider - Manages workout state
class WorkoutProvider extends ChangeNotifier {
  final WorkoutRepository _workoutRepository;

  List<WorkoutEntity> _workouts = [];
  WorkoutEntity? _activeWorkout;
  List<WorkoutExerciseEntity> _activeWorkoutExercises = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _userId;
  StreamSubscription? _exercisesSubscription;

  WorkoutProvider({required WorkoutRepository workoutRepository})
      : _workoutRepository = workoutRepository;

  // Getters
  List<WorkoutEntity> get workouts => _workouts;
  WorkoutEntity? get activeWorkout => _activeWorkout;
  List<WorkoutExerciseEntity> get activeWorkoutExercises => _activeWorkoutExercises;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasActiveWorkout => _activeWorkout != null;

  /// Get recent workouts (last 5)
  List<WorkoutEntity> get recentWorkouts => 
      _workouts.take(5).toList();

  /// Initialize workout data
  void loadWorkouts(String userId) {
    _userId = userId;
    _isLoading = true;
    notifyListeners();

    _workoutRepository.getWorkouts(userId).listen(
      (workouts) {
        _workouts = workouts;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = 'Failed to load workouts: $error';
        _isLoading = false;
        notifyListeners();
      },
    );

    // Check for active workout
    _checkActiveWorkout();
  }

  Future<void> _checkActiveWorkout() async {
    if (_userId == null) return;
    
    try {
      _activeWorkout = await _workoutRepository.getActiveWorkout(_userId!);
      if (_activeWorkout != null) {
        _listenToWorkoutExercises(_activeWorkout!.id);
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error checking active workout: $e');
    }
  }

  void _listenToWorkoutExercises(String workoutId) {
    _exercisesSubscription?.cancel();
    _exercisesSubscription = _workoutRepository
        .getWorkoutExercises(workoutId)
        .listen((exercises) {
      _activeWorkoutExercises = exercises;
      notifyListeners();
    });
  }

  /// Start a new workout
  Future<WorkoutEntity?> startWorkout({String workoutName = 'Workout Session'}) async {
    if (_userId == null) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _activeWorkout = await _workoutRepository.createWorkout(
        userId: _userId!,
        workoutName: workoutName,
      );
      _activeWorkoutExercises = [];
      _listenToWorkoutExercises(_activeWorkout!.id);
      _isLoading = false;
      notifyListeners();
      return _activeWorkout;
    } catch (e) {
      _errorMessage = 'Failed to start workout: $e';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// End the current workout
  Future<void> endWorkout() async {
    if (_activeWorkout == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      await _workoutRepository.endWorkout(_activeWorkout!.id);
      _exercisesSubscription?.cancel();
      _activeWorkout = null;
      _activeWorkoutExercises = [];
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to end workout: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add exercise to active workout
  Future<bool> addExercise({
    required String exerciseId,
    required String exerciseName,
  }) async {
    if (_activeWorkout == null) return false;

    try {
      await _workoutRepository.addExerciseToWorkout(
        workoutId: _activeWorkout!.id,
        exerciseId: exerciseId,
        exerciseName: exerciseName,
        orderIndex: _activeWorkoutExercises.length,
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add exercise: $e';
      notifyListeners();
      return false;
    }
  }

  /// Update sets for an exercise
  Future<void> updateSets({
    required String workoutExerciseId,
    required List<SetData> sets,
  }) async {
    if (_activeWorkout == null) return;

    try {
      await _workoutRepository.updateSets(
        workoutId: _activeWorkout!.id,
        workoutExerciseId: workoutExerciseId,
        sets: sets,
      );
    } catch (e) {
      _errorMessage = 'Failed to update sets: $e';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _exercisesSubscription?.cancel();
    super.dispose();
  }
}
