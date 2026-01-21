/// Exercise entity - Represents an exercise in the library
/// Can be a built-in or custom (user-created) exercise
class ExerciseEntity {
  final String id;
  final String name;
  final String? muscleGroup; // 'Chest', 'Back', 'Legs', 'Shoulders', 'Arms', 'Core'
  final String? previewImage; // URL to exercise image
  final bool isCustom; // true if user-created
  final String? createdBy; // userId if custom exercise

  const ExerciseEntity({
    required this.id,
    required this.name,
    this.muscleGroup,
    this.previewImage,
    this.isCustom = false,
    this.createdBy,
  });

  ExerciseEntity copyWith({
    String? id,
    String? name,
    String? muscleGroup,
    String? previewImage,
    bool? isCustom,
    String? createdBy,
  }) {
    return ExerciseEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      muscleGroup: muscleGroup ?? this.muscleGroup,
      previewImage: previewImage ?? this.previewImage,
      isCustom: isCustom ?? this.isCustom,
      createdBy: createdBy ?? this.createdBy,
    );
  }

  /// Default preview image if none provided
  String get displayImage =>
      previewImage ?? 'https://cdn-icons-png.flaticon.com/512/38/38464.png';

  @override
  String toString() => 'ExerciseEntity(name: $name, muscleGroup: $muscleGroup)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ExerciseEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
