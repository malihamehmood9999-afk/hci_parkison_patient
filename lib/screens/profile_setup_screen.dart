import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'home_screen.dart';
import '../utils/theme.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _caregiverController = TextEditingController();
  String _gender = 'Male';
  int _stage = 1;

  Future<void> _saveAndContinue() async {
    if (_formKey.currentState!.validate()) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('p_name', _nameController.text);
      await prefs.setString('p_age', _ageController.text);
      await prefs.setString('p_gender', _gender);
      await prefs.setInt('p_stage', _stage);
      await prefs.setString('p_caregiver', _caregiverController.text);
      await prefs.setBool('profile_completed', true);

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Your Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tell us about yourself to personalize your experience.',
                  style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person)),
                validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _ageController,
                decoration: const InputDecoration(labelText: 'Age', prefixIcon: Icon(Icons.cake)),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              const Text('Gender', style: TextStyle(fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Radio(value: 'Male', groupValue: _gender, onChanged: (v) => setState(() => _gender = v.toString())),
                  const Text('Male'),
                  Radio(value: 'Female', groupValue: _gender, onChanged: (v) => setState(() => _gender = v.toString())),
                  const Text('Female'),
                ],
              ),
              const SizedBox(height: 20),
              const Text('Parkinson\'s Stage', style: TextStyle(fontWeight: FontWeight.bold)),
              Slider(
                value: _stage.toDouble(),
                min: 1,
                max: 5,
                divisions: 4,
                label: 'Stage $_stage',
                onChanged: (v) => setState(() => _stage = v.toInt()),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('1 (Mild)'),
                  Text('5 (Severe)'),
                ],
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _caregiverController,
                decoration: const InputDecoration(
                  labelText: 'Caregiver Contact (Optional)',
                  prefixIcon: Icon(Icons.contact_phone),
                  hintText: 'Name or Phone Number',
                ),
              ),
              const SizedBox(height: 48),
              ElevatedButton(
                onPressed: _saveAndContinue,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: const Text('Save and Get Started', style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
