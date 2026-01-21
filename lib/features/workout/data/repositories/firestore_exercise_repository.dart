import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_tracker/features/workout/domain/entities/exercise_entity.dart';
import 'package:fitness_tracker/features/workout/domain/repositories/exercise_repository.dart';

/// Firestore implementation of ExerciseRepository
class FirestoreExerciseRepository implements ExerciseRepository {
  final FirebaseFirestore _firestore;
  
  FirestoreExerciseRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection('exercises');

  @override
  Stream<List<ExerciseEntity>> getExercises(String userId) {
    return _collection
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => _fromFirestore(doc))
              .where((exercise) =>
                  // Show built-in exercises OR user's custom exercises
                  !exercise.isCustom || exercise.createdBy == userId)
              .toList();
        });
  }

  @override
  Future<ExerciseEntity?> getExerciseById(String id) async {
    final doc = await _collection.doc(id).get();
    if (!doc.exists) return null;
    return _fromFirestore(doc);
  }

  @override
  Future<ExerciseEntity> createExercise({
    required String name,
    required String muscleGroup,
    String? previewImage,
    required String userId,
  }) async {
    final docRef = _collection.doc();
    
    final data = {
      'name': name,
      'muscleGroup': muscleGroup,
      'previewImage': previewImage,
      'isCustom': true,
      'createdBy': userId,
    };
    
    await docRef.set(data);
    
    return ExerciseEntity(
      id: docRef.id,
      name: name,
      muscleGroup: muscleGroup,
      previewImage: previewImage,
      isCustom: true,
      createdBy: userId,
    );
  }

  @override
  Future<void> deleteExercise(String id) async {
    await _collection.doc(id).delete();
  }

  /// Convert Firestore document to ExerciseEntity
  ExerciseEntity _fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ExerciseEntity(
      id: doc.id,
      name: data['name'] ?? '',
      muscleGroup: data['muscleGroup'],
      previewImage: data['previewImage'],
      isCustom: data['isCustom'] ?? false,
      createdBy: data['createdBy'],
    );
  }
}
