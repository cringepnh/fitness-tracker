import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';

/// Exercise History Widget - Shows past performance for an exercise
/// Translated from FlutterFlow's ExerciseHistory.dart
class ExerciseHistoryWidget extends StatelessWidget {
  final String exerciseId;
  final String exerciseName;
  final String userId;

  const ExerciseHistoryWidget({
    super.key,
    required this.exerciseId,
    required this.exerciseName,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: AppTheme.textSecondary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(exerciseName, style: AppTheme.headingMedium),
                const SizedBox(height: 4),
                Text(
                  'History',
                  style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1),
          
          // History list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('workouts')
                  .where('userRef', isEqualTo: FirebaseFirestore.instance.doc('users/$userId'))
                  .orderBy('startTime', descending: true)
                  .limit(20)
                  .snapshots(),
              builder: (context, workoutsSnapshot) {
                if (workoutsSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!workoutsSnapshot.hasData || workoutsSnapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Text(
                      'No history found',
                      style: AppTheme.bodyLarge.copyWith(color: AppTheme.textSecondary),
                    ),
                  );
                }

                return FutureBuilder<List<_HistoryEntry>>(
                  future: _fetchHistory(workoutsSnapshot.data!.docs),
                  builder: (context, historySnapshot) {
                    if (!historySnapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final history = historySnapshot.data!;
                    if (history.isEmpty) {
                      return Center(
                        child: Text(
                          'No history for this exercise',
                          style: AppTheme.bodyLarge.copyWith(color: AppTheme.textSecondary),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final entry = history[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatDate(entry.date),
                                  style: AppTheme.bodySmall.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                ...entry.sets.map((set) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('Set ${entry.sets.indexOf(set) + 1}'),
                                      Text('${set['weight']} kg × ${set['reps']} reps'),
                                    ],
                                  ),
                                )),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<List<_HistoryEntry>> _fetchHistory(List<QueryDocumentSnapshot> workouts) async {
    final List<_HistoryEntry> history = [];

    for (final workout in workouts) {
      final exercisesSnapshot = await workout.reference
          .collection('workout_exercises')
          .where('exerciseRef', isEqualTo: FirebaseFirestore.instance.doc('exercises/$exerciseId'))
          .get();

      for (final exerciseDoc in exercisesSnapshot.docs) {
        final data = exerciseDoc.data();
        final sets = (data['sets'] as List<dynamic>?) ?? [];
        if (sets.isNotEmpty) {
          final workoutData = workout.data() as Map<String, dynamic>;
          history.add(_HistoryEntry(
            date: (workoutData['startTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
            sets: sets.cast<Map<String, dynamic>>(),
          ));
        }
      }
    }

    return history;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _HistoryEntry {
  final DateTime date;
  final List<Map<String, dynamic>> sets;

  _HistoryEntry({required this.date, required this.sets});
}
