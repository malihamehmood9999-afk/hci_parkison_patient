import 'package:flutter/material.dart';

class Exercise {
  final int? id;
  final String name;
  final String category; // gait, balance, strength, flexibility, fineMotor
  final String difficulty; // easy, medium, hard
  final int durationMinutes;
  final String description;
  final List<String> steps;
  final String? videoUrl;
  final String? imageUrl;
  final bool isFavorite;
  final IconData? icon;

  Exercise({
    this.id,
    required this.name,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.description,
    required this.steps,
    this.videoUrl,
    this.imageUrl,
    this.isFavorite = false,
    this.icon,
  });

  // Predefined exercises list
  static List<Exercise> getPredefinedExercises() {
    return [
      Exercise(
        name: 'Marching in Place',
        category: 'gait',
        difficulty: 'easy',
        durationMinutes: 5,
        description: 'Lift knees high while marching slowly. Use wall or chair for support if needed.',
        steps: [
          'Stand straight near a wall or chair for support',
          'Slowly lift your right knee as high as comfortable',
          'Lower it down and lift your left knee',
          'Continue alternating like marching',
          'Do for 5 minutes, take breaks if tired',
          'Keep your back straight throughout',
        ],
        icon: Icons.directions_walk,
      ),
      Exercise(
        name: 'Heel-to-Toe Walk',
        category: 'balance',
        difficulty: 'medium',
        durationMinutes: 3,
        description: 'Walk in straight line placing heel of front foot touching toe of back foot.',
        steps: [
          'Stand straight with feet together',
          'Step forward with right foot, placing heel directly in front of left toes',
          'Shift weight to right foot',
          'Step forward with left foot in same manner',
          'Walk 10-15 steps in a straight line',
          'Use wall for support if needed',
        ],
        icon: Icons.straighten,
      ),
      Exercise(
        name: 'Chair Squats',
        category: 'strength',
        difficulty: 'medium',
        durationMinutes: 10,
        description: 'Sit and stand from chair using leg muscles, not hands.',
        steps: [
          'Sit on a sturdy chair with feet flat on floor',
          'Lean forward slightly and push up using leg muscles',
          'Stand up straight',
          'Slowly lower back down to sitting position',
          'Repeat 10 times',
          'Rest 30 seconds between sets',
        ],
        icon: Icons.accessible_forward,
      ),
      Exercise(
        name: 'Neck Stretches',
        category: 'flexibility',
        difficulty: 'easy',
        durationMinutes: 3,
        description: 'Gentle neck rotations and tilts to reduce stiffness.',
        steps: [
          'Sit straight with shoulders relaxed',
          'Slowly turn head to right, hold for 5 seconds',
          'Turn head to left, hold for 5 seconds',
          'Tilt ear toward right shoulder, hold for 5 seconds',
          'Tilt toward left shoulder, hold for 5 seconds',
          'Repeat 5 times each side',
        ],
        icon: Icons.airline_seat_recline_normal,
      ),
      Exercise(
        name: 'Side Leg Raises',
        category: 'balance',
        difficulty: 'medium',
        durationMinutes: 5,
        description: 'Lift leg sideways while holding support for hip strength.',
        steps: [
          'Stand behind a chair, holding for support',
          'Slowly lift right leg out to the side',
          'Keep your back straight and toes pointing forward',
          'Hold for 2-3 seconds at the top',
          'Lower slowly',
          'Repeat 10 times, then switch legs',
        ],
        icon: Icons.sports_gymnastics,
      ),
      Exercise(
        name: 'Finger Tapping',
        category: 'fineMotor',
        difficulty: 'easy',
        durationMinutes: 2,
        description: 'Tap thumb with each finger sequentially for fine motor control.',
        steps: [
          'Sit comfortably with hand relaxed on a table',
          'Touch thumb to index finger firmly',
          'Then thumb to middle finger',
          'Then to ring finger',
          'Then to pinky finger',
          'Reverse direction, repeat 10 times each hand',
          'Try to increase speed gradually',
        ],
        icon: Icons.gesture,
      ),
      Exercise(
        name: 'Standing March',
        category: 'gait',
        difficulty: 'easy',
        durationMinutes: 5,
        description: 'March in place with high knees to improve walking pattern.',
        steps: [
          'Hold onto a stable surface',
          'Lift right knee as high as possible',
          'Lower and lift left knee',
          'Continue alternating',
          'Add arm swings for better coordination',
          'Maintain upright posture',
        ],
        icon: Icons.run_circle,
      ),
      Exercise(
        name: 'Wall Push-ups',
        category: 'strength',
        difficulty: 'easy',
        durationMinutes: 5,
        description: 'Gentle arm strengthening against the wall.',
        steps: [
          'Stand arm\'s length from a wall',
          'Place palms flat on wall at shoulder height',
          'Slowly bend elbows to bring chest toward wall',
          'Push back to starting position',
          'Repeat 10-15 times',
          'Keep back straight throughout',
        ],
        icon: Icons.fitness_center,
      ),
    ];
  }

  String get categoryDisplay {
    switch (category) {
      case 'gait': return 'Gait Training';
      case 'balance': return 'Balance';
      case 'strength': return 'Strength';
      case 'flexibility': return 'Flexibility';
      case 'fineMotor': return 'Fine Motor';
      default: return category;
    }
  }

  Color get categoryColor {
    switch (category) {
      case 'gait': return const Color(0xFF2196F3);
      case 'balance': return const Color(0xFFFF9800);
      case 'strength': return const Color(0xFF4CAF50);
      case 'flexibility': return const Color(0xFF9C27B0);
      case 'fineMotor': return const Color(0xFFE91E63);
      default: return const Color(0xFF607D8B);
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'difficulty': difficulty,
      'durationMinutes': durationMinutes,
      'description': description,
      'steps': steps.join('|||'),
      'videoUrl': videoUrl,
      'imageUrl': imageUrl,
      'isFavorite': isFavorite ? 1 : 0,
    };
  }

  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      difficulty: map['difficulty'],
      durationMinutes: map['durationMinutes'],
      description: map['description'],
      steps: (map['steps'] as String).split('|||'),
      videoUrl: map['videoUrl'],
      imageUrl: map['imageUrl'],
      isFavorite: map['isFavorite'] == 1,
    );
  }
}

class ExerciseSession {
  final int? id;
  final int exerciseId;
  final String exerciseName;
  final DateTime startTime;
  final DateTime endTime;
  final int preSymptomScore;
  final int postSymptomScore;
  final String? notes;
  final bool isCompleted;

  ExerciseSession({
    this.id,
    required this.exerciseId,
    required this.exerciseName,
    required this.startTime,
    required this.endTime,
    required this.preSymptomScore,
    required this.postSymptomScore,
    this.notes,
    this.isCompleted = true,
  });

  int get durationMinutes => endTime.difference(startTime).inMinutes;
  int get improvement => preSymptomScore - postSymptomScore;
  bool get hasImprovement => improvement > 0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'exerciseName': exerciseName,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'preSymptomScore': preSymptomScore,
      'postSymptomScore': postSymptomScore,
      'notes': notes,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory ExerciseSession.fromMap(Map<String, dynamic> map) {
    return ExerciseSession(
      id: map['id'],
      exerciseId: map['exerciseId'],
      exerciseName: map['exerciseName'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      preSymptomScore: map['preSymptomScore'],
      postSymptomScore: map['postSymptomScore'],
      notes: map['notes'],
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
