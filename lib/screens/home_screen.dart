import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:provider/provider.dart';
import 'medication_screen.dart';
import 'exercise_screen.dart';
import 'tracking_screen.dart';
import 'profile_screen.dart';
import 'ai_assistant_screen.dart';
import 'settings_screen.dart';
import '../services/database_service.dart';
import '../services/fall_detection_service.dart';
import '../services/gamification_service.dart';
import '../services/emergency_service.dart';
import '../services/voice_service.dart';
import '../services/language_service.dart';
import '../utils/theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final FallDetectionService _fallService = FallDetectionService();
  final GamificationService _gameService = GamificationService();

  @override
  void initState() {
    super.initState();
    _fallService.startDetection(context, "911");
    _gameService.updateStreak();
  }

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MedicationScreen(),
    const ExerciseScreen(),
    const TrackingScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageService>(context);
    
    return Scaffold(
      body: _screens[_selectedIndex],
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          VoiceService().speak(lang.translate('on_status'));
        },
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.mic, color: Colors.white),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          HapticFeedback.lightImpact();
          setState(() => _selectedIndex = index);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: lang.translate('home')),
          BottomNavigationBarItem(icon: const Icon(Icons.medication), label: lang.translate('meds')),
          BottomNavigationBarItem(icon: const Icon(Icons.fitness_center), label: lang.translate('exercise')),
          BottomNavigationBarItem(icon: const Icon(Icons.assessment), label: lang.translate('track')),
          BottomNavigationBarItem(icon: const Icon(Icons.person), label: lang.translate('profile')),
        ],
      ),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseService _db = DatabaseService();
  final GamificationService _gameService = GamificationService();
  String _patientName = "Patient";
  String _onOffStatus = "OFF";
  int _pendingMeds = 0;
  int _totalMeds = 0;
  int _exerciseDone = 0;
  final int _exerciseTotal = 4;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final prefs = await SharedPreferences.getInstance();
    final meds = await _db.getTodaysMedications();
    final sessions = await _db.getExerciseSessions(date: DateTime.now());
    final streak = await _gameService.getStreak();
    
    if (mounted) {
      setState(() {
        _patientName = prefs.getString('p_name') ?? "Patient";
        _onOffStatus = prefs.getString('current_on_off') ?? "OFF";
        _totalMeds = meds.length;
        _pendingMeds = meds.where((m) => m['isTaken'] == 0).length;
        _exerciseDone = sessions.length;
        _streak = streak;
      });
    }
  }

  Future<void> _toggleOnOff() async {
    final newStatus = _onOffStatus == "ON" ? "OFF" : "ON";
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_on_off', newStatus);
    await _db.addOnOffLog(newStatus);
    setState(() => _onOffStatus = newStatus);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status switched to $newStatus'),
          backgroundColor: newStatus == "ON" ? Colors.green : Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Provider.of<LanguageService>(context);
    double medProgress = _totalMeds > 0 ? (_totalMeds - _pendingMeds) / _totalMeds : 0.0;
    double exProgress = _exerciseDone / _exerciseTotal;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${lang.translate('hello')}, $_patientName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            Text('$_streak ${lang.translate('streak')} 🔥', style: const TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRescueButton(lang),
              const SizedBox(height: 16),
              _buildOnOffToggle(lang),
              const SizedBox(height: 20),
              Text(lang.translate('daily_goals'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildCircularProgress(lang.translate('meds'), medProgress, Colors.blue),
                  const SizedBox(width: 16),
                  _buildCircularProgress(lang.translate('exercise'), exProgress, Colors.orange),
                ],
              ),
              const SizedBox(height: 20),
              Text(lang.translate('quick_actions'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildQuickActions(lang),
              const SizedBox(height: 20),
              _buildInsightCard(),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRescueButton(LanguageService lang) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.red.shade600,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.red.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => EmergencyService.triggerRescue(context),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                Text(
                  lang.translate('rescue_btn'),
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOnOffToggle(LanguageService lang) {
    bool isOn = _onOffStatus == "ON";
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isOn ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isOn ? Colors.green : Colors.red, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isOn ? lang.translate('on_status') : lang.translate('off_status'),
                  style: TextStyle(
                    fontSize: 20, 
                    fontWeight: FontWeight.bold, 
                    color: isOn ? Colors.green.shade900 : Colors.red.shade900
                  ),
                ),
                Text(
                  isOn ? 'Your Levodopa is working.' : 'Dose effect wearing off.',
                  style: TextStyle(color: isOn ? Colors.green : Colors.red, fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: isOn,
            onChanged: (val) => _toggleOnOff(),
            activeThumbColor: Colors.green,
            activeColor: Colors.green.shade200,
          ),
        ],
      ),
    );
  }

  Widget _buildCircularProgress(String label, double percent, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5)],
        ),
        child: Column(
          children: [
            CircularPercentIndicator(
              radius: 40.0,
              lineWidth: 6.0,
              percent: percent > 1.0 ? 1.0 : percent,
              center: Text("${(percent * 100).toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold)),
              progressColor: color,
              backgroundColor: color.withValues(alpha: 0.1),
              circularStrokeCap: CircularStrokeCap.round,
              animation: true,
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(LanguageService lang) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _quickButton(Icons.add_circle, lang.translate('add_med'), Colors.blue, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const MedicationScreen())).then((_) => _loadDashboardData());
        }),
        _quickButton(Icons.play_arrow, lang.translate('exercise'), Colors.green, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ExerciseScreen())).then((_) => _loadDashboardData());
        }),
        _quickButton(Icons.auto_awesome, lang.translate('levo_ai'), Colors.amber.shade700, () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const AIAssistantScreen()));
        }),
      ],
    );
  }

  Widget _quickButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withValues(alpha: 0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 8),
                Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInsightCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.primaryColor, Colors.blue.shade700]),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text('Smart Insight', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Walking exercises right after your Levodopa dose gave you 30% more "ON" time last week!',
            style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
