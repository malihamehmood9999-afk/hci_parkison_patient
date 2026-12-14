class DailyReport {
  final DateTime date;
  final int medicationAdherence;
  final int exerciseMinutes;
  final int exerciseSessionsCompleted;
  final double averageSymptomScore;
  final int onTimePercentage;
  final int offTimePercentage;
  final String? notes;

  DailyReport({
    required this.date,
    required this.medicationAdherence,
    required this.exerciseMinutes,
    required this.exerciseSessionsCompleted,
    required this.averageSymptomScore,
    required this.onTimePercentage,
    required this.offTimePercentage,
    this.notes,
  });

  String get dateFormatted => '${date.day}/${date.month}/${date.year}';

  bool get isGoodDay => averageSymptomScore < 3 && medicationAdherence >= 85;
  bool get isBadDay => averageSymptomScore > 7 || medicationAdherence < 50;

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'medicationAdherence': medicationAdherence,
      'exerciseMinutes': exerciseMinutes,
      'exerciseSessionsCompleted': exerciseSessionsCompleted,
      'averageSymptomScore': averageSymptomScore,
      'onTimePercentage': onTimePercentage,
      'offTimePercentage': offTimePercentage,
      'notes': notes,
    };
  }

  factory DailyReport.fromMap(Map<String, dynamic> map) {
    return DailyReport(
      date: DateTime.parse(map['date']),
      medicationAdherence: map['medicationAdherence'],
      exerciseMinutes: map['exerciseMinutes'],
      exerciseSessionsCompleted: map['exerciseSessionsCompleted'],
      averageSymptomScore: map['averageSymptomScore'].toDouble(),
      onTimePercentage: map['onTimePercentage'],
      offTimePercentage: map['offTimePercentage'],
      notes: map['notes'],
    );
  }
}

class WeeklySummary {
  final DateTime weekStart;
  final List<DailyReport> dailyReports;

  WeeklySummary({
    required this.weekStart,
    required this.dailyReports,
  });

  int get totalMedicationAdherence {
    if (dailyReports.isEmpty) return 0;
    return (dailyReports.map((d) => d.medicationAdherence).reduce((a, b) => a + b) / dailyReports.length).round();
  }

  int get totalExerciseMinutes {
    return dailyReports.fold(0, (sum, d) => sum + d.exerciseMinutes);
  }

  int get totalExerciseSessions {
    return dailyReports.fold(0, (sum, d) => sum + d.exerciseSessionsCompleted);
  }

  double get averageSymptomScore {
    if (dailyReports.isEmpty) return 0;
    return dailyReports.map((d) => d.averageSymptomScore).reduce((a, b) => a + b) / dailyReports.length;
  }

  double get averageOnTime {
    if (dailyReports.isEmpty) return 0;
    return dailyReports.map((d) => d.onTimePercentage.toDouble()).reduce((a, b) => a + b) / dailyReports.length;
  }

  int get goodDaysCount {
    return dailyReports.where((d) => d.isGoodDay).length;
  }

  int get badDaysCount {
    return dailyReports.where((d) => d.isBadDay).length;
  }

  String get weekRange {
    final end = weekStart.add(const Duration(days: 6));
    return '${weekStart.day}/${weekStart.month} - ${end.day}/${end.month}/${end.year}';
  }
}

class ReportData {
  final List<int> medicationData;
  final List<int> exerciseData;
  final List<double> symptomData;
  final List<String> labels;

  ReportData({
    required this.medicationData,
    required this.exerciseData,
    required this.symptomData,
    required this.labels,
  });

  static ReportData getSampleData() {
    return ReportData(
      medicationData: [80, 85, 90, 75, 95, 85, 88],
      exerciseData: [15, 20, 0, 25, 30, 15, 20],
      symptomData: [4.5, 4.2, 3.8, 4.0, 3.5, 3.2, 3.0],
      labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
    );
  }
}

class PDFReport {
  final String patientName;
  final DateTime generatedDate;
  final DateTime periodStart;
  final DateTime periodEnd;
  final WeeklySummary summary;
  final String? doctorName;
  final String? doctorEmail;

  PDFReport({
    required this.patientName,
    required this.generatedDate,
    required this.periodStart,
    required this.periodEnd,
    required this.summary,
    this.doctorName,
    this.doctorEmail,
  });

  // ✅ YEH SAHI VERSION HAI - FIXED
  String get periodRange {
    return '${periodStart.day}/${periodStart.month}/${periodStart.year} - ${periodEnd.day}/${periodEnd.month}/${periodEnd.year}';
  }

  String get generatedDateFormatted {
    return '${generatedDate.day}/${generatedDate.month}/${generatedDate.year}';
  }
}
