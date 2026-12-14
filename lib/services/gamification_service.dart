import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class GamificationService {
  final DatabaseService _db = DatabaseService();

  Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('daily_streak') ?? 0;
  }

  Future<void> updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString('last_activity_date');
    final today = DateTime.now().toIso8601String().substring(0, 10);

    if (lastDate == null) {
      await prefs.setInt('daily_streak', 1);
    } else {
      final lastActivity = DateTime.parse(lastDate);
      final difference = DateTime.now().difference(lastActivity).inDays;

      if (difference == 1) {
        int currentStreak = prefs.getInt('daily_streak') ?? 0;
        await prefs.setInt('daily_streak', currentStreak + 1);
        _checkBadges(currentStreak + 1);
      } else if (difference > 1) {
        await prefs.setInt('daily_streak', 1);
      }
    }
    await prefs.setString('last_activity_date', today);
  }

  Future<void> _checkBadges(int streak) async {
    if (streak == 3) {
      await _db.insert('badges', {
        'name': '3 Day Warrior',
        'icon': 'award',
        'dateEarned': DateTime.now().toIso8601String(),
      });
    } else if (streak == 7) {
      await _db.insert('badges', {
        'name': 'Weekly Master',
        'icon': 'trophy',
        'dateEarned': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<Map<String, dynamic>>> getEarnedBadges() async {
    final db = await _db.database;
    if (db == null) return [];
    return await db.query('badges');
  }
}
