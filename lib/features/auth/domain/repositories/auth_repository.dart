import 'package:fitness_tracker/features/auth/domain/entities/user_entity.dart';

/// Auth Repository Interface (Contract)
/// 
/// This defines WHAT authentication operations are available,
/// but NOT HOW they work. This is the "contract" or "menu" of auth operations.
/// 
/// Why use an interface?
/// - Easy to switch implementations (Firebase → Supabase → etc.)
/// - Easy to test (mock this interface)
/// - Clear separation: domain layer doesn't know about Firebase
abstract class AuthRepository {
  /// Get the currently logged-in user
  /// Returns null if no user is logged in
  Future<UserEntity?> getCurrentUser();
  
  /// Sign in with email and password
  /// Returns the logged-in user if successful
  /// Throws an exception if login fails
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  });
  
  /// Create a new user account with email and password
  /// Returns the newly created user if successful
  /// Throws an exception if signup fails
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });
  
  /// Sign out the current user
  Future<void> signOut();
  
  /// Send password reset email
  Future<void> sendPasswordResetEmail(String email);
  
  /// Stream of authentication state changes
  /// Emits the current user when logged in, or null when logged out
  /// Useful for real-time auth state tracking
  Stream<UserEntity?> get authStateChanges;
}
