import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../services/language_service.dart';
import '../utils/theme.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final List<String> _categories = [
    'Gait Training',
    'Balance & Posture',
    'Strength',
    'Flexibility',
    'Hand & Finger'
  ];

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageService>(context);
    
    return DefaultTabController(
      length: _categories.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text(lang.translate('exercise')),
          bottom: TabBar(
            isScrollable: true,
            tabs: _categories.map((c) => Tab(text: c)).toList(),
          ),
        ),
        body: TabBarView(
          children: _categories.map((c) => _buildExerciseList(c, lang)).toList(),
        ),
      ),
    );
  }

  Widget _buildExerciseList(String category, LanguageService lang) {
    final List<Map<String, dynamic>> exercises = [
      {
        'name': 'High Knees',
        'desc': 'Lift knees to hip level while walking in place.',
        'cat': 'Gait Training',
        'img': 'https://images.unsplash.com/photo-1434608519344-49d77a699e1d?q=80&w=600',
        'steps': [
          'Stand straight with feet hip-width apart.',
          'Lift your right knee as high as you can.',
          'Lower it and lift your left knee.',
          'Keep your back straight and core tight.',
          'Continue for 2 minutes.'
        ]
      },
      {
        'name': 'Single Leg Stand',
        'desc': 'Improve balance by standing on one leg.',
        'cat': 'Balance & Posture',
        'img': 'https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=600',
        'steps': [
          'Stand near a sturdy chair or wall for support.',
          'Slowly lift one foot off the floor.',
          'Balance on the other leg for 30 seconds.',
          'Switch to the other leg.',
          'Try to use support as little as possible.'
        ]
      },
      {
        'name': 'Wall Push-ups',
        'desc': 'Safe way to build upper body strength.',
        'cat': 'Strength',
        'img': 'https://images.unsplash.com/photo-1598971861713-54ad16a7e718?q=80&w=600',
        'steps': [
          'Stand an arm\'s length away from a wall.',
          'Place your palms flat against the wall at shoulder height.',
          'Slowly bend your elbows and lean in.',
          'Push back to the starting position.',
          'Repeat 10-15 times.'
        ]
      },
      {
        'name': 'Neck Stretch',
        'desc': 'Reduce stiffness in the neck and shoulders.',
        'cat': 'Flexibility',
        'img': 'https://images.unsplash.com/photo-1518310383802-640c2de311b2?q=80&w=600',
        'steps': [
          'Sit or stand straight with shoulders relaxed.',
          'Slowly turn your head to the right as far as comfortable.',
          'Hold for 5 seconds, then turn to the left.',
          'Tilt your ear toward your shoulder.',
          'Repeat 5 times on each side.'
        ]
      },
      {
        'name': 'Finger Tapping',
        'desc': 'Improve fine motor skills and reduce hand tremors.',
        'cat': 'Hand & Finger',
        'img': 'https://images.unsplash.com/photo-1516733968668-dbdce39c46ef?q=80&w=600',
        'steps': [
          'Rest your hand on a flat surface.',
          'Touch your thumb to each finger sequentially.',
          'Start with index, then middle, ring, and pinky.',
          'Try to increase speed as you get comfortable.',
          'Repeat for 2 minutes on each hand.'
        ]
      },
    ].where((ex) => ex['cat'] == category).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final ex = exercises[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 4,
          child: InkWell(
            onTap: () => _startSession(ex, lang),
            borderRadius: BorderRadius.circular(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                  child: Image.network(
                    ex['img'],
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                      height: 150,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.fitness_center, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ex['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
                            const SizedBox(height: 4),
                            Text(ex['desc'], style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                          ],
                        ),
                      ),
                      const CircleAvatar(
                        backgroundColor: AppTheme.primaryColor,
                        child: Icon(Icons.play_arrow, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _startSession(Map<String, dynamic> exercise, LanguageService lang) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ExerciseGuideScreen(exercise: exercise),
      ),
    );
  }
}

class ExerciseGuideScreen extends StatefulWidget {
  final Map<String, dynamic> exercise;

  const ExerciseGuideScreen({super.key, required this.exercise});

  @override
  State<ExerciseGuideScreen> createState() => _ExerciseGuideScreenState();
}

class _ExerciseGuideScreenState extends State<ExerciseGuideScreen> {
  int _secondsRemaining = 30;
  Timer? _timer;
  bool _isTimerRunning = false;

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_secondsRemaining > 0) {
          setState(() => _secondsRemaining--);
        } else {
          _timer?.cancel();
          setState(() => _isTimerRunning = false);
        }
      });
    }
    setState(() => _isTimerRunning = !_isTimerRunning);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageService>(context);
    final ex = widget.exercise;
    final List<String> steps = ex['steps'] as List<String>;

    return Scaffold(
      appBar: AppBar(title: Text(ex['name'])),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              ex['img'],
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) => Container(
                height: 250,
                color: Colors.grey.shade200,
                child: const Icon(Icons.fitness_center, size: 80, color: Colors.grey),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lang.translate('how_to_perform'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...steps.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppTheme.primaryColor,
                            child: Text('${entry.key + 1}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          Expanded(child: Text(entry.value, style: const TextStyle(fontSize: 17, height: 1.5))),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 30),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.orange.shade200, width: 2),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.timer_outlined, size: 40, color: Colors.orange),
                        const SizedBox(height: 10),
                        Text('Set Timer: $_secondsRemaining seconds', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _toggleTimer,
                          icon: Icon(_isTimerRunning ? Icons.pause : Icons.play_arrow, size: 28),
                          label: Text(_isTimerRunning ? 'PAUSE' : 'START TIMER', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange, 
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: () async {
                      await DatabaseService().addExerciseSession({
                        'exerciseName': ex['name'],
                        'durationMinutes': 5,
                        'category': 'Therapy',
                      });
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Great job! Session for ${ex['name']} logged.'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 60),
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    child: Text(
                      lang.translate('complete_session'), 
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)
                    ),
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
