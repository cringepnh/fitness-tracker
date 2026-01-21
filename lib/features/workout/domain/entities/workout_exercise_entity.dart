/// WorkoutExercise entity - An exercise within a workout session
/// Stored as a subcollection under workouts in Firestore
class WorkoutExerciseEntity {
  final String id;
  final String workoutId;
  final String exerciseId;
  final String exerciseName;
  final int orderIndex;
  final List<SetData> sets;

  const WorkoutExerciseEntity({
    required this.id,
    required this.workoutId,
    required this.exerciseId,
    required this.exerciseName,
    required this.orderIndex,
    this.sets = const [],
  });

  int get totalSets => sets.length;
  
  double get totalVolume {
    return sets.fold(0, (sum, set) => sum + (set.reps * set.weight));
  }

  WorkoutExerciseEntity copyWith({
    String? id,
    String? workoutId,
    String? exerciseId,
    String? exerciseName,
    int? orderIndex,
    List<SetData>? sets,
  }) {
    return WorkoutExerciseEntity(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      exerciseId: exerciseId ?? this.exerciseId,
      exerciseName: exerciseName ?? this.exerciseName,
      orderIndex: orderIndex ?? this.orderIndex,
      sets: sets ?? this.sets,
    );
  }

  @override
  String toString() =>
      'WorkoutExerciseEntity(name: $exerciseName, sets: $totalSets)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutExerciseEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Represents a single set within an exercise
class SetData {
  final int reps;
  final double weight;
  final bool isCompleted;

  const SetData({
    required this.reps,
    required this.weight,
    this.isCompleted = false,
  });

  SetData copyWith({
    int? reps,
    double? weight,
    bool? isCompleted,
  }) {
    return SetData(
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
