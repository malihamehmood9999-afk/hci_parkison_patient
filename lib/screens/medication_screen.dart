import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import '../services/database_service.dart';
import '../models/medication_model.dart';
import '../utils/theme.dart';

class MedicationScreen extends StatefulWidget {
  const MedicationScreen({super.key});

  @override
  State<MedicationScreen> createState() => _MedicationScreenState();
}

class _MedicationScreenState extends State<MedicationScreen> {
  final DatabaseService _db = DatabaseService();
  List<MedicationItem> _meds = [];
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMeds();
  }

  Future<void> _loadMeds() async {
    setState(() => _isLoading = true);
    try {
      final data = await _db.getTodaysMedications();
      setState(() {
        _meds = data.map((m) => MedicationItem.fromMap(m)).toList();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading meds: $e");
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addMedication() async {
    final nameController = TextEditingController();
    final timeController = TextEditingController();
    final quantityController = TextEditingController(text: '30');
    String? pillImagePath;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Medication', style: TextStyle(fontWeight: FontWeight.bold)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController, 
                  decoration: const InputDecoration(labelText: 'Medicine Name', hintText: 'e.g. Levodopa')
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: timeController, 
                  decoration: const InputDecoration(labelText: 'Dose Time', hintText: 'e.g. 08:00 AM')
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: quantityController, 
                  decoration: const InputDecoration(labelText: 'Pills Count'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                if (!kIsWeb) ...[
                  pillImagePath != null 
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(pillImagePath!), height: 100, width: double.infinity, fit: BoxFit.cover)
                      )
                    : OutlinedButton.icon(
                        onPressed: () async {
                          final XFile? image = await _picker.pickImage(source: ImageSource.camera);
                          if (image != null) {
                            setDialogState(() => pillImagePath = image.path);
                          }
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Take Pill Photo'),
                      ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter medicine name')));
                  return;
                }
                
                final result = await _db.addMedication({
                  'name': nameController.text,
                  'dosage': '100mg',
                  'time': timeController.text.isEmpty ? 'Scheduled' : timeController.text,
                  'remainingQuantity': int.tryParse(quantityController.text) ?? 30,
                  'pillImagePath': pillImagePath,
                });

                if (result > 0) {
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medicine added successfully!')));
                    _loadMeds();
                  }
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryColor),
              child: const Text('ADD MEDICINE'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Medication Schedule')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addMedication,
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('ADD NEW', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _meds.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.medication_liquid_sharp, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  const Text('No medicines in your list yet.', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _meds.length,
              itemBuilder: (context, index) {
                final med = _meds[index];
                bool lowStock = med.remainingQuantity <= med.refillThreshold;

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: !kIsWeb && med.pillImagePath != null 
                        ? CircleAvatar(radius: 25, backgroundImage: FileImage(File(med.pillImagePath!)))
                        : CircleAvatar(
                            radius: 25, 
                            backgroundColor: med.isTaken ? Colors.green.shade100 : Colors.orange.shade100,
                            child: Icon(Icons.medication, color: med.isTaken ? Colors.green : Colors.orange),
                          ),
                      title: Text(med.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Time: ${med.time}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                          Text('Stock: ${med.remainingQuantity} left', style: TextStyle(color: lowStock ? Colors.red : Colors.grey)),
                          if (lowStock) const Text('⚠️ REFILL SOON', style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      trailing: med.isTaken
                          ? const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check_circle, color: Colors.green, size: 28),
                                Text('Taken', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            )
                          : ElevatedButton(
                              onPressed: () async {
                                await _db.updateMedicationStatus(med.id!, true);
                                await _db.updateMedication(med.id!, {
                                  'remainingQuantity': med.remainingQuantity - 1,
                                });
                                _loadMeds();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryColor,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              child: const Text('TAKE'),
                            ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
