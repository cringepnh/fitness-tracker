/// User entity - Extended to match FlutterFlow schema
/// Includes profile information for onboarding and AI coaching
class UserEntity {
  final String id;
  final String email;
  final String? displayName;
  final String? gender;
  final int? age;
  final double? height; // in cm
  final double? weight; // in kg
  final String? goal; // 'Strength', 'Hypertrophy', 'Health'
  final String? experienceLevel; // 'Beginner', 'Intermediate', 'Advanced'
  final DateTime createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.gender,
    this.age,
    this.height,
    this.weight,
    this.goal,
    this.experienceLevel,
    required this.createdAt,
  });

  /// Check if user has completed onboarding
  bool get hasCompletedOnboarding =>
      gender != null && age != null && height != null && weight != null;

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    String? gender,
    int? age,
    double? height,
    double? weight,
    String? goal,
    String? experienceLevel,
    DateTime? createdAt,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      gender: gender ?? this.gender,
      age: age ?? this.age,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      goal: goal ?? this.goal,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'UserEntity(id: $id, email: $email, displayName: $displayName)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
