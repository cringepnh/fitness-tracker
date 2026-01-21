/// Firebase collection and field name constants
/// This keeps all Firestore paths in one place for easy maintenance
class FirebaseConstants {
  // Collection names
  static const String usersCollection = 'users';
  static const String workoutsCollection = 'workouts';
  static const String exercisesCollection = 'exercises';
  
  // Common field names
  static const String userId = 'userId';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';
  
  // Workout fields
  static const String workoutDate = 'date';
  static const String workoutNotes = 'notes';
  static const String workoutExercises = 'exercises';
  
  // Exercise fields
  static const String exerciseName = 'name';
  static const String exerciseSets = 'sets';
  static const String exerciseReps = 'reps';
  static const String exerciseWeight = 'weight';
}
