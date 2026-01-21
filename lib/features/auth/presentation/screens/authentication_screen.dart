import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/core/utils/validators.dart';
import 'package:fitness_tracker/features/auth/presentation/providers/auth_provider.dart';
import 'package:fitness_tracker/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:fitness_tracker/features/dashboard/presentation/screens/dashboard_screen.dart';

/// Authentication Screen - Tabbed Login/Signup
/// Translated from FlutterFlow's authentication.dart
class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Create Account controllers
  final _createEmailController = TextEditingController();
  final _createPasswordController = TextEditingController();
  bool _createPasswordVisible = false;
  
  // Login controllers
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  bool _loginPasswordVisible = false;
  
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _createEmailController.dispose();
    _createPasswordController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAccount() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signUp(
      email: _createEmailController.text,
      password: _createPasswordController.text,
    );

    if (!mounted) return;

    if (success) {
      // Navigate to onboarding for new users
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
    } else {
      _showError(authProvider.errorMessage ?? 'Sign up failed');
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final success = await authProvider.signIn(
      email: _loginEmailController.text,
      password: _loginPasswordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
      );
    } else {
      _showError(authProvider.errorMessage ?? 'Login failed');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.errorColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppTheme.surfaceColor,
        body: SafeArea(
          child: Stack(
            children: [
              // Header with app title
              Padding(
                padding: const EdgeInsets.fromLTRB(32, 12, 32, 32),
                child: Container(
                  width: double.infinity,
                  height: 230,
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 72),
                    child: Text(
                      'Training App',
                      style: AppTheme.headingLarge.copyWith(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                ),
              ),
              
              // Auth form card
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 170),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 570),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.backgroundColor,
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 4,
                              color: Colors.black.withValues(alpha: 0.1),
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 12),
                            
                            // Tab bar
                            TabBar(
                              controller: _tabController,
                              isScrollable: true,
                              labelColor: AppTheme.textPrimary,
                              unselectedLabelColor: AppTheme.textSecondary,
                              indicatorColor: AppTheme.primaryColor,
                              indicatorWeight: 3,
                              labelPadding: const EdgeInsets.symmetric(horizontal: 32),
                              tabs: const [
                                Tab(text: 'Create Account'),
                                Tab(text: 'Log In'),
                              ],
                            ),
                            
                            // Tab content
                            SizedBox(
                              height: 450,
                              child: Form(
                                key: _formKey,
                                child: TabBarView(
                                  controller: _tabController,
                                  children: [
                                    _buildCreateAccountTab(),
                                    _buildLoginTab(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateAccountTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Create Account', style: AppTheme.headingMedium),
          const SizedBox(height: 4),
          Text(
            "Let's get started by filling out the form below.",
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          
          // Email field
          TextFormField(
            controller: _createEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _buildInputDecoration('Email'),
            validator: Validators.validateEmail,
            enabled: !context.watch<AuthProvider>().isLoading,
          ),
          const SizedBox(height: 16),
          
          // Password field
          TextFormField(
            controller: _createPasswordController,
            obscureText: !_createPasswordVisible,
            decoration: _buildInputDecoration('Password').copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _createPasswordVisible 
                      ? Icons.visibility_outlined 
                      : Icons.visibility_off_outlined,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  setState(() => _createPasswordVisible = !_createPasswordVisible);
                },
              ),
            ),
            validator: Validators.validatePassword,
            enabled: !context.watch<AuthProvider>().isLoading,
          ),
          const SizedBox(height: 24),
          
          // Create account button
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : _handleCreateAccount,
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Get Started'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLoginTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome Back', style: AppTheme.headingMedium),
          const SizedBox(height: 4),
          Text(
            'Fill out the information below to access your account.',
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 24),
          
          // Email field
          TextFormField(
            controller: _loginEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _buildInputDecoration('Email'),
            validator: Validators.validateEmail,
            enabled: !context.watch<AuthProvider>().isLoading,
          ),
          const SizedBox(height: 16),
          
          // Password field
          TextFormField(
            controller: _loginPasswordController,
            obscureText: !_loginPasswordVisible,
            decoration: _buildInputDecoration('Password').copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  _loginPasswordVisible 
                      ? Icons.visibility_outlined 
                      : Icons.visibility_off_outlined,
                  color: AppTheme.textSecondary,
                ),
                onPressed: () {
                  setState(() => _loginPasswordVisible = !_loginPasswordVisible);
                },
              ),
            ),
            validator: Validators.validatePassword,
            enabled: !context.watch<AuthProvider>().isLoading,
          ),
          const SizedBox(height: 24),
          
          // Login button
          Consumer<AuthProvider>(
            builder: (context, auth, _) {
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: auth.isLoading ? null : _handleLogin,
                  child: auth.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign In'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppTheme.surfaceColor,
      contentPadding: const EdgeInsets.all(24),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40),
        borderSide: BorderSide(color: AppTheme.backgroundColor, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40),
        borderSide: BorderSide(color: AppTheme.backgroundColor, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(40),
        borderSide: const BorderSide(color: AppTheme.primaryColor, width: 2),
      ),
    );
  }
}
