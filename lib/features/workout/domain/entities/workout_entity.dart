/// Workout entity - Represents a workout session
/// Matches the FlutterFlow 'workouts' collection schema
class WorkoutEntity {
  final String id;
  final String userId;
  final String workoutName;
  final DateTime startTime;
  final DateTime? endTime;
  final bool isActive;

  const WorkoutEntity({
    required this.id,
    required this.userId,
    required this.workoutName,
    required this.startTime,
    this.endTime,
    this.isActive = true,
  });

  /// Calculate workout duration
  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  /// Format duration as string (e.g., "45 min")
  String get durationString {
    final dur = duration;
    if (dur == null) return 'In progress';
    
    final minutes = dur.inMinutes;
    if (minutes < 60) return '$minutes min';
    
    final hours = dur.inHours;
    final remainingMinutes = minutes % 60;
    return '${hours}h ${remainingMinutes}m';
  }

  WorkoutEntity copyWith({
    String? id,
    String? userId,
    String? workoutName,
    DateTime? startTime,
    DateTime? endTime,
    bool? isActive,
  }) {
    return WorkoutEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      workoutName: workoutName ?? this.workoutName,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isActive: isActive ?? this.isActive,
    );
  }

  @override
  String toString() =>
      'WorkoutEntity(name: $workoutName, isActive: $isActive)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WorkoutEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
