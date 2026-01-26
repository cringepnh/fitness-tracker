import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:fitness_tracker/core/theme/app_theme.dart';
import 'package:fitness_tracker/features/auth/presentation/providers/auth_provider.dart';

/// Edit Profile Screen - Edit user profile information
/// Translated from FlutterFlow's EditProfile.dart
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  
  String? _selectedGender;
  String? _selectedGoal;
  String? _selectedExperience;
  bool _isLoading = false;
  bool _dataLoaded = false;

  final List<String> _genders = ['Male', 'Female', 'Prefer not to say'];
  final List<String> _goals = ['Strength', 'Hypertrophy', 'Health'];
  final List<String> _experiences = ['Beginner', 'Intermediate', 'Advanced'];

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  void _loadCurrentData(Map<String, dynamic> data) {
    if (_dataLoaded) return;
    _dataLoaded = true;
    
    if (data['weight'] != null) {
      _weightController.text = data['weight'].toString();
    }
    if (data['height'] != null) {
      _heightController.text = data['height'].toString();
    }
    if (data['age'] != null) {
      _ageController.text = data['age'].toString();
    }
    _selectedGender = data['gender'];
    _selectedGoal = data['goal'];
    _selectedExperience = data['experienceLevel'];
  }

  Future<void> _saveProfile() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;
    
    if (user == null) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.id).update({
        'weight': double.tryParse(_weightController.text),
        'height': double.tryParse(_heightController.text),
        'age': int.tryParse(_ageController.text),
        'gender': _selectedGender,
        'goal': _selectedGoal,
        'experienceLevel': _selectedExperience,
      });

      if (!mounted) return;
      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully'),
          backgroundColor: AppTheme.accentColor,
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        title: const Text('Edit Profile', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(user.id)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !_dataLoaded) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasData) {
                  final data = snapshot.data?.data() as Map<String, dynamic>? ?? {};
                  _loadCurrentData(data);
                }

                return SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Your Profile', style: AppTheme.headingMedium),
                        const SizedBox(height: 24),
                        
                        // Weight field
                        _buildTextField(
                          controller: _weightController,
                          label: 'Weight (kg)',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                        const SizedBox(height: 16),
                        
                        // Height field
                        _buildTextField(
                          controller: _heightController,
                          label: 'Height (cm)',
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        ),
                        const SizedBox(height: 16),
                        
                        // Age field
                        _buildTextField(
                          controller: _ageController,
                          label: 'Age',
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 16),
                        
                        // Gender dropdown
                        _buildDropdown(
                          value: _selectedGender,
                          hint: 'Gender',
                          items: _genders,
                          onChanged: (val) => setState(() => _selectedGender = val),
                        ),
                        const SizedBox(height: 16),
                        
                        // Goal dropdown
                        _buildDropdown(
                          value: _selectedGoal,
                          hint: 'Goal',
                          items: _goals,
                          onChanged: (val) => setState(() => _selectedGoal = val),
                        ),
                        const SizedBox(height: 16),
                        
                        // Experience dropdown
                        _buildDropdown(
                          value: _selectedExperience,
                          hint: 'Experience Level',
                          items: _experiences,
                          onChanged: (val) => setState(() => _selectedExperience = val),
                        ),
                        const SizedBox(height: 32),
                        
                        // Save button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _saveProfile,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Save Changes'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppTheme.surfaceColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          hint: Text(hint),
          isExpanded: true,
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
