class PatientProfile {
  final String id;
  final String name;
  final int age;
  final String gender;
  final DateTime diagnosisDate;
  final String diseaseStage; // 1, 2, 3, 4, 5
  final String? neurologistName;
  final String? neurologistPhone;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelation;
  final List<String>? allergies;
  final List<String>? otherConditions;
  final String? profileImageUrl;

  PatientProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.diagnosisDate,
    required this.diseaseStage,
    this.neurologistName,
    this.neurologistPhone,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelation,
    this.allergies,
    this.otherConditions,
    this.profileImageUrl,
  });

  String get diagnosisYear => '${diagnosisDate.year}';
  String get diagnosisDateFormatted => '${diagnosisDate.day}/${diagnosisDate.month}/${diagnosisDate.year}';

  String get stageDisplay {
    switch (diseaseStage) {
      case '1': return 'Stage 1 - Mild';
      case '2': return 'Stage 2 - Moderate';
      case '3': return 'Stage 3 - Mid-Stage';
      case '4': return 'Stage 4 - Advanced';
      case '5': return 'Stage 5 - Severe';
      default: return 'Stage $diseaseStage';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'age': age,
      'gender': gender,
      'diagnosisDate': diagnosisDate.toIso8601String(),
      'diseaseStage': diseaseStage,
      'neurologistName': neurologistName,
      'neurologistPhone': neurologistPhone,
      'emergencyContactName': emergencyContactName,
      'emergencyContactPhone': emergencyContactPhone,
      'emergencyContactRelation': emergencyContactRelation,
      'allergies': allergies?.join(','),
      'otherConditions': otherConditions?.join(','),
      'profileImageUrl': profileImageUrl,
    };
  }

  factory PatientProfile.fromMap(Map<String, dynamic> map) {
    return PatientProfile(
      id: map['id'],
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      diagnosisDate: DateTime.parse(map['diagnosisDate']),
      diseaseStage: map['diseaseStage'],
      neurologistName: map['neurologistName'],
      neurologistPhone: map['neurologistPhone'],
      emergencyContactName: map['emergencyContactName'],
      emergencyContactPhone: map['emergencyContactPhone'],
      emergencyContactRelation: map['emergencyContactRelation'],
      allergies: map['allergies'] != null ? (map['allergies'] as String).split(',') : null,
      otherConditions: map['otherConditions'] != null ? (map['otherConditions'] as String).split(',') : null,
      profileImageUrl: map['profileImageUrl'],
    );
  }

  // Sample patient data
  static PatientProfile getSamplePatient() {
    return PatientProfile(
      id: '1',
      name: 'Ahmed Khan',
      age: 65,
      gender: 'Male',
      diagnosisDate: DateTime(2024, 1, 15),
      diseaseStage: '2',
      neurologistName: 'Dr. Fatima Ali',
      neurologistPhone: '+92 300 1234567',
      emergencyContactName: 'Sara Khan',
      emergencyContactPhone: '+92 300 7654321',
      emergencyContactRelation: 'Daughter',
      allergies: ['Penicillin'],
      otherConditions: ['High Blood Pressure'],
    );
  }
}

class AppSettings {
  bool notificationsEnabled;
  bool darkModeEnabled;
  bool voiceGuidanceEnabled;
  bool weeklyReportEnabled;
  String reminderSound;
  int snoozeDuration; // minutes

  AppSettings({
    this.notificationsEnabled = true,
    this.darkModeEnabled = false,
    this.voiceGuidanceEnabled = true,
    this.weeklyReportEnabled = true,
    this.reminderSound = 'default',
    this.snoozeDuration = 10,
  });

  Map<String, dynamic> toMap() {
    return {
      'notificationsEnabled': notificationsEnabled ? 1 : 0,
      'darkModeEnabled': darkModeEnabled ? 1 : 0,
      'voiceGuidanceEnabled': voiceGuidanceEnabled ? 1 : 0,
      'weeklyReportEnabled': weeklyReportEnabled ? 1 : 0,
      'reminderSound': reminderSound,
      'snoozeDuration': snoozeDuration,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> map) {
    return AppSettings(
      notificationsEnabled: map['notificationsEnabled'] == 1,
      darkModeEnabled: map['darkModeEnabled'] == 1,
      voiceGuidanceEnabled: map['voiceGuidanceEnabled'] == 1,
      weeklyReportEnabled: map['weeklyReportEnabled'] == 1,
      reminderSound: map['reminderSound'] ?? 'default',
      snoozeDuration: map['snoozeDuration'] ?? 10,
    );
  }
}
