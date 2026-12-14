import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/emergency_service.dart';
import '../utils/theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _stageController = TextEditingController();
  final _neurologistController = TextEditingController();
  final _caregiverController = TextEditingController();
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('p_name') ?? 'Guest Patient';
      _ageController.text = prefs.getString('p_age') ?? '65';
      _stageController.text = prefs.getString('p_stage') ?? 'Stage 2';
      _neurologistController.text = prefs.getString('p_neuro') ?? 'Dr. Ahmed';
      _caregiverController.text = prefs.getString('p_caregiver') ?? '';
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('p_name', _nameController.text);
    await prefs.setString('p_age', _ageController.text);
    await prefs.setString('p_stage', _stageController.text);
    await prefs.setString('p_neuro', _neurologistController.text);
    await prefs.setString('p_caregiver', _caregiverController.text);
    
    setState(() => _isEditing = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() => _isEditing = true);
              }
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: AppTheme.primaryColor,
                  child: Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 10),
                _isEditing 
                  ? TextField(
                      controller: _nameController, 
                      textAlign: TextAlign.center, 
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      decoration: const InputDecoration(hintText: 'Enter Name')
                    )
                  : Text(_nameController.text, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                Text(_stageController.text),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Personal Details', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
                  const SizedBox(height: 10),
                  _infoField('Age', _ageController),
                  const Divider(),
                  _infoField('Condition Stage', _stageController),
                  const Divider(),
                  _infoField('Neurologist', _neurologistController),
                  const SizedBox(height: 20),
                  const Text('Emergency Contact', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                  const SizedBox(height: 10),
                  _infoField('Caregiver Phone', _caregiverController, hint: 'e.g. +923001234567'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => EmergencyService.triggerRescue(context),
            icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
            label: const Text('TEST SOS ALERT'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoField(String label, TextEditingController controller, {String? hint}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(width: 20),
          Expanded(
            child: _isEditing 
              ? TextField(
                  controller: controller, 
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(hintText: hint, border: InputBorder.none, isDense: true),
                )
              : Text(
                  controller.text.isEmpty ? 'Not set' : controller.text, 
                  textAlign: TextAlign.right, 
                  style: const TextStyle(fontWeight: FontWeight.w500)
                ),
          ),
        ],
      ),
    );
  }
}
