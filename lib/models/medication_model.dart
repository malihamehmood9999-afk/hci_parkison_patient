class MedicationItem {
  int? id;
  String name;
  String dosage;
  String time;
  String instructions;
  bool isTaken;
  DateTime date;
  String? onOffStatus;
  String? pillImagePath;
  int remainingQuantity;
  int refillThreshold;

  MedicationItem({
    this.id,
    required this.name,
    required this.dosage,
    required this.time,
    required this.instructions,
    this.isTaken = false,
    required this.date,
    this.onOffStatus,
    this.pillImagePath,
    this.remainingQuantity = 30,
    this.refillThreshold = 5,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'time': time,
      'instructions': instructions,
      'isTaken': isTaken ? 1 : 0,
      'date': date.toIso8601String(),
      'onOffStatus': onOffStatus,
      'pillImagePath': pillImagePath,
      'remainingQuantity': remainingQuantity,
      'refillThreshold': refillThreshold,
    };
  }

  factory MedicationItem.fromMap(Map<String, dynamic> map) {
    return MedicationItem(
      id: map['id'],
      name: map['name'],
      dosage: map['dosage'],
      time: map['time'],
      instructions: map['instructions'] ?? '',
      isTaken: map['isTaken'] == 1,
      date: DateTime.parse(map['date']),
      onOffStatus: map['onOffStatus'],
      pillImagePath: map['pillImagePath'],
      remainingQuantity: map['remainingQuantity'] ?? 30,
      refillThreshold: map['refillThreshold'] ?? 5,
    );
  }
}

class OnOffLog {
  final int id;
  final DateTime timestamp;
  final String status;
  final int? duration;

  OnOffLog({
    required this.id,
    required this.timestamp,
    required this.status,
    this.duration,
  });
}
