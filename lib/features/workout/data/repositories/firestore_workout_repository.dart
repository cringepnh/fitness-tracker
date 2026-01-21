import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_entity.dart';
import 'package:fitness_tracker/features/workout/domain/entities/workout_exercise_entity.dart';
import 'package:fitness_tracker/features/workout/domain/repositories/workout_repository.dart';

/// Firestore implementation of WorkoutRepository
class FirestoreWorkoutRepository implements WorkoutRepository {
  final FirebaseFirestore _firestore;

  FirestoreWorkoutRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _workoutsCollection =>
      _firestore.collection('workouts');

  @override
  Stream<List<WorkoutEntity>> getWorkouts(String userId) {
    return _workoutsCollection
        .where('userRef', isEqualTo: _firestore.doc('users/$userId'))
        .orderBy('startTime', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => _workoutFromFirestore(doc)).toList());
  }

  @override
  Future<WorkoutEntity?> getActiveWorkout(String userId) async {
    final query = await _workoutsCollection
        .where('userRef', isEqualTo: _firestore.doc('users/$userId'))
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (query.docs.isEmpty) return null;
    return _workoutFromFirestore(query.docs.first);
  }

  @override
  Future<WorkoutEntity> createWorkout({
    required String userId,
    required String workoutName,
  }) async {
    final docRef = _workoutsCollection.doc();
    final now = DateTime.now();

    final data = {
      'userRef': _firestore.doc('users/$userId'),
      'workoutName': workoutName,
      'startTime': Timestamp.fromDate(now),
      'isActive': true,
    };

    await docRef.set(data);

    return WorkoutEntity(
      id: docRef.id,
      userId: userId,
      workoutName: workoutName,
      startTime: now,
      isActive: true,
    );
  }

  @override
  Future<void> endWorkout(String workoutId) async {
    await _workoutsCollection.doc(workoutId).update({
      'endTime': Timestamp.fromDate(DateTime.now()),
      'isActive': false,
    });
  }

  @override
  Stream<List<WorkoutExerciseEntity>> getWorkoutExercises(String workoutId) {
    return _workoutsCollection
        .doc(workoutId)
        .collection('workout_exercises')
        .orderBy('order_index')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => _workoutExerciseFromFirestore(doc, workoutId))
            .toList());
  }

  @override
  Future<WorkoutExerciseEntity> addExerciseToWorkout({
    required String workoutId,
    required String exerciseId,
    required String exerciseName,
    required int orderIndex,
  }) async {
    final docRef =
        _workoutsCollection.doc(workoutId).collection('workout_exercises').doc();

    final data = {
      'exerciseRef': _firestore.doc('exercises/$exerciseId'),
      'exerciseName': exerciseName,
      'order_index': orderIndex,
      'sets': [],
    };

    await docRef.set(data);

    return WorkoutExerciseEntity(
      id: docRef.id,
      workoutId: workoutId,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      orderIndex: orderIndex,
      sets: [],
    );
  }

  @override
  Future<void> updateSets({
    required String workoutId,
    required String workoutExerciseId,
    required List<SetData> sets,
  }) async {
    await _workoutsCollection
        .doc(workoutId)
        .collection('workout_exercises')
        .doc(workoutExerciseId)
        .update({
      'sets': sets
          .map((s) => {
                'reps': s.reps,
                'weight': s.weight,
                'isCompleted': s.isCompleted,
              })
          .toList(),
    });
  }

  @override
  Future<void> deleteWorkout(String workoutId) async {
    // Delete all workout exercises first
    final exercisesSnapshot = await _workoutsCollection
        .doc(workoutId)
        .collection('workout_exercises')
        .get();
    
    for (final doc in exercisesSnapshot.docs) {
      await doc.reference.delete();
    }
    
    // Then delete the workout
    await _workoutsCollection.doc(workoutId).delete();
  }

  WorkoutEntity _workoutFromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    
    // Extract userId from userRef
    final userRef = data['userRef'] as DocumentReference?;
    final userId = userRef?.id ?? '';

    return WorkoutEntity(
      id: doc.id,
      userId: userId,
      workoutName: data['workoutName'] ?? 'Workout',
      startTime: (data['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endTime: (data['endTime'] as Timestamp?)?.toDate(),
      isActive: data['isActive'] ?? false,
    );
  }

  WorkoutExerciseEntity _workoutExerciseFromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc, String workoutId) {
    final data = doc.data()!;
    
    final exerciseRef = data['exerciseRef'] as DocumentReference?;
    final setsData = data['sets'] as List<dynamic>? ?? [];

    return WorkoutExerciseEntity(
      id: doc.id,
      workoutId: workoutId,
      exerciseId: exerciseRef?.id ?? '',
      exerciseName: data['exerciseName'] ?? '',
      orderIndex: data['order_index'] ?? 0,
      sets: setsData
          .map((s) => SetData(
                reps: s['reps'] ?? 0,
                weight: (s['weight'] ?? 0).toDouble(),
                isCompleted: s['isCompleted'] ?? false,
              ))
          .toList(),
    );
  }
}
