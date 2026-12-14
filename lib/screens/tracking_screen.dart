import 'package:flutter/material.dart';
import '../widgets/progress_chart.dart';
import '../services/database_service.dart';
import '../utils/theme.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final DatabaseService _db = DatabaseService();
  List<double> _onTimeData = [0, 0, 0, 0, 0, 0, 0];
  List<double> _exerciseData = [0, 0, 0, 0, 0, 0, 0];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChartData();
  }

  Future<void> _loadChartData() async {
    setState(() => _isLoading = true);
    
    final onTime = await _db.getWeeklyOnTimeData();
    final exercise = await _db.getWeeklyExerciseData();
    
    setState(() {
      _onTimeData = onTime;
      _exerciseData = exercise;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Impact Tracking'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadChartData,
          )
        ],
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadChartData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSummaryHeader(),
                  const SizedBox(height: 24),
                  const Text('Weekly ON Time Improvement', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Percentage of "ON" status logged per day', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ProgressChart(
                    data: _onTimeData,
                    labels: _getLast7DaysLabels(),
                    title: 'ON Time (%)',
                  ),
                  const SizedBox(height: 24),
                  const Text('Exercise Consistency', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('Total exercise sessions completed per day', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  ProgressChart(
                    data: _exerciseData,
                    labels: _getLast7DaysLabels(),
                    title: 'Sessions',
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 24),
                  _buildInsights(),
                  const SizedBox(height: 100), // Extra space for bottom nav
                ],
              ),
            ),
          ),
    );
  }

  List<String> _getLast7DaysLabels() {
    final now = DateTime.now();
    List<String> labels = [];
    final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    
    for (int i = 6; i >= 0; i--) {
      int day = now.subtract(Duration(days: i)).weekday - 1;
      labels.add(weekdays[day]);
    }
    return labels;
  }

  Widget _buildSummaryHeader() {
    double currentMobility = _onTimeData.last / 10; // Scale 0-100 to 0-10
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('Today\'s Mobility Score', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 10),
          Text(
            '${currentMobility.toStringAsFixed(1)} / 10', 
            style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)
          ),
          const Text('Based on your activity and medication logs today.', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildInsights() {
    bool showingImprovement = _onTimeData.last > _onTimeData.first;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.auto_awesome, color: Colors.amber),
                SizedBox(width: 8),
                Text('AI Insight', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              showingImprovement 
                ? 'Your "ON" time has improved by ${(_onTimeData.last - _onTimeData.first).toInt()}% this week! Keep up with your gait training.'
                : 'Consistent exercise is key. Try to log your medication status every 4 hours for better accuracy.',
              style: TextStyle(color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}
