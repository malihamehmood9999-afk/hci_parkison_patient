import 'package:flutter/material.dart';

class SymptomLog {
  final int? id;
  final DateTime timestamp;
  final String symptomType;
  final int severity; // 0-10
  final String? notes;
  final String? medicationStatus; // before, after, during ON, during OFF

  SymptomLog({
    this.id,
    required this.timestamp,
    required this.symptomType,
    required this.severity,
    this.notes,
    this.medicationStatus,
  });

  String get severityLabel {
    if (severity <= 2) return 'Mild';
    if (severity <= 5) return 'Moderate';
    if (severity <= 8) return 'Severe';
    return 'Very Severe';
  }

  Color get severityColor {
    if (severity <= 2) return Colors.green;
    if (severity <= 5) return Colors.lightGreen;
    if (severity <= 8) return Colors.orange;
    return Colors.red;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'symptomType': symptomType,
      'severity': severity,
      'notes': notes,
      'medicationStatus': medicationStatus,
    };
  }

  factory SymptomLog.fromMap(Map<String, dynamic> map) {
    return SymptomLog(
      id: map['id'],
      timestamp: DateTime.parse(map['timestamp']),
      symptomType: map['symptomType'],
      severity: map['severity'],
      notes: map['notes'],
      medicationStatus: map['medicationStatus'],
    );
  }
}

class SymptomAssessment {
  final DateTime timestamp;
  final Map<String, int> symptoms; // symptom name -> severity (0-10)
  final String? notes;
  final String context; // 'morning', 'afternoon', 'evening', 'pre_exercise', 'post_exercise'

  SymptomAssessment({
    required this.timestamp,
    required this.symptoms,
    this.notes,
    required this.context,
  });

  double get averageSeverity {
    if (symptoms.isEmpty) return 0;
    return symptoms.values.reduce((a, b) => a + b) / symptoms.length;
  }

  int get totalSymptoms => symptoms.length;

  String get worstSymptom {
    if (symptoms.isEmpty) return 'None';
    return symptoms.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'symptoms': symptoms.entries.map((e) => '${e.key}:${e.value}').join('|'),
      'notes': notes,
      'context': context,
    };
  }

  factory SymptomAssessment.fromMap(Map<String, dynamic> map) {
    final symptomsMap = <String, int>{};
    final symptomsStr = map['symptoms'] as String;
    if (symptomsStr.isNotEmpty) {
      for (var entry in symptomsStr.split('|')) {
        final parts = entry.split(':');
        if (parts.length == 2) {
          symptomsMap[parts[0]] = int.parse(parts[1]);
        }
      }
    }
    return SymptomAssessment(
      timestamp: DateTime.parse(map['timestamp']),
      symptoms: symptomsMap,
      notes: map['notes'],
      context: map['context'],
    );
  }

  // Common symptoms for Parkinson's
  static const List<String> commonSymptoms = [
    'Tremor',
    'Stiffness/Rigidity',
    'Slow Movement',
    'Balance Issues',
    'Freezing of Gait',
    'Speech Difficulty',
    'Handwriting Changes',
    'Fatigue',
    'Sleep Problems',
    'Anxiety',
    'Depression',
    'Constipation',
  ];
}
