import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:fitness_tracker/features/auth/presentation/providers/auth_provider.dart';
import 'package:fitness_tracker/features/auth/presentation/screens/authentication_screen.dart';
import 'package:fitness_tracker/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:fitness_tracker/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fitness_tracker/features/workout/data/repositories/firestore_exercise_repository.dart';
import 'package:fitness_tracker/features/workout/data/repositories/firestore_workout_repository.dart';
import 'package:fitness_tracker/features/workout/presentation/providers/exercise_provider.dart';
import 'package:fitness_tracker/features/workout/presentation/providers/workout_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create repositories
    final authRepository = FirebaseAuthRepository();
    final exerciseRepository = FirestoreExerciseRepository();
    final workoutRepository = FirestoreWorkoutRepository();

    return MultiProvider(
      providers: [
        // Auth provider
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: authRepository),
        ),
        // Exercise provider
        ChangeNotifierProvider(
          create: (_) => ExerciseProvider(exerciseRepository: exerciseRepository),
        ),
        // Workout provider
        ChangeNotifierProvider(
          create: (_) => WorkoutProvider(workoutRepository: workoutRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Fitness Tracker',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

/// AuthWrapper handles navigation based on authentication state
/// Shows loading, authentication, onboarding, or dashboard based on user status
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    // Initialize data when user is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  void _initializeData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.currentUser != null) {
      final userId = authProvider.currentUser!.id;
      
      // Load exercises and workouts
      final exerciseProvider = Provider.of<ExerciseProvider>(context, listen: false);
      final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
      
      exerciseProvider.loadExercises(userId);
      workoutProvider.loadWorkouts(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show loading while checking auth state
        if (authProvider.isLoading) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            ),
          );
        }

        // Check if user is logged in
        if (authProvider.currentUser == null) {
          return const AuthenticationScreen();
        }

        // User is logged in - initialize data if needed
        final userId = authProvider.currentUser!.id;
        
        final exerciseProvider = Provider.of<ExerciseProvider>(context, listen: false);
        final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
        
        if (exerciseProvider.exercises.isEmpty && !exerciseProvider.isLoading) {
          exerciseProvider.loadExercises(userId);
        }
        if (workoutProvider.workouts.isEmpty && !workoutProvider.isLoading) {
          workoutProvider.loadWorkouts(userId);
        }

        // Check if user has completed onboarding
        if (!authProvider.currentUser!.hasCompletedOnboarding) {
          return const OnboardingScreen();
        }

        return const DashboardScreen();
      },
    );
  }
}
