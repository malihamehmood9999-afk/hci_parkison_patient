import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  // For Web Demo Support
  final List<Map<String, dynamic>> _webMeds = [];
  final List<Map<String, dynamic>> _webExercise = [];
  final List<Map<String, dynamic>> _webOnOffLogs = [];

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database;
  }

  Future<Database?> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'levomove_v5.db');
      return await openDatabase(
        path,
        version: 5,
        onCreate: _onCreate,
      );
    } catch (e) {
      debugPrint("DB init error: $e");
      return null;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medications(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        time TEXT NOT NULL,
        instructions TEXT,
        isTaken INTEGER DEFAULT 0,
        date TEXT NOT NULL,
        onOffStatus TEXT,
        pillImagePath TEXT,
        refillThreshold INTEGER DEFAULT 5,
        remainingQuantity INTEGER DEFAULT 30
      )
    ''');

    await db.execute('''
      CREATE TABLE exercise_sessions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exerciseName TEXT NOT NULL,
        category TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        startTime TEXT NOT NULL,
        preSymptomScore INTEGER,
        postSymptomScore INTEGER,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE onoff_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        status TEXT NOT NULL,
        duration INTEGER
      )
    ''');
    
    // Simplified for demo
    await db.execute('CREATE TABLE badges(id INTEGER PRIMARY KEY, name TEXT, icon TEXT, dateEarned TEXT)');
    await db.execute('CREATE TABLE exercise_reminders(id INTEGER PRIMARY KEY, exerciseName TEXT, reminderTime TEXT, isActive INTEGER)');
  }

  // ========== MEDICATION CRUD ==========

  Future<int> addMedication(Map<String, dynamic> medication) async {
    medication['date'] = DateTime.now().toIso8601String();
    medication['isTaken'] = 0;
    
    if (kIsWeb) {
      Map<String, dynamic> newMed = Map.from(medication);
      newMed['id'] = _webMeds.length + 1;
      _webMeds.add(newMed);
      return 1;
    }

    Database? db = await database;
    if (db == null) return 0;
    return await db.insert('medications', medication);
  }

  Future<List<Map<String, dynamic>>> getTodaysMedications() async {
    if (kIsWeb) return List.from(_webMeds);

    Database? db = await database;
    if (db == null) return [];
    
    // For demo, we show all meds regardless of date so they don't disappear
    return await db.query('medications', orderBy: 'time ASC');
  }

  Future<int> updateMedicationStatus(int id, bool isTaken, {String? onOffStatus}) async {
    if (kIsWeb) {
      int index = _webMeds.indexWhere((m) => m['id'] == id);
      if (index != -1) {
        _webMeds[index]['isTaken'] = isTaken ? 1 : 0;
        if (onOffStatus != null) _webMeds[index]['onOffStatus'] = onOffStatus;
      }
      return 1;
    }

    Database? db = await database;
    if (db == null) return 0;
    return await db.update(
      'medications',
      {'isTaken': isTaken ? 1 : 0, 'onOffStatus': onOffStatus},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> updateMedication(int id, Map<String, dynamic> data) async {
    if (kIsWeb) {
      int index = _webMeds.indexWhere((m) => m['id'] == id);
      if (index != -1) {
        _webMeds[index].addAll(data);
      }
      return 1;
    }

    Database? db = await database;
    if (db == null) return 0;
    return await db.update('medications', data, where: 'id = ?', whereArgs: [id]);
  }

  // ========== EXERCISE SESSIONS CRUD ==========

  Future<int> addExerciseSession(Map<String, dynamic> session) async {
    session['startTime'] = DateTime.now().toIso8601String();
    
    if (kIsWeb) {
      _webExercise.add(session);
      return 1;
    }

    Database? db = await database;
    if (db == null) return 0;
    return await db.insert('exercise_sessions', session);
  }

  Future<List<Map<String, dynamic>>> getExerciseSessions({DateTime? date}) async {
    if (kIsWeb) return List.from(_webExercise);

    Database? db = await database;
    if (db == null) return [];
    return await db.query('exercise_sessions', orderBy: 'startTime DESC');
  }

  // ========== ON/OFF LOGS CRUD ==========

  Future<int> addOnOffLog(String status, {int? duration}) async {
    final log = {
      'timestamp': DateTime.now().toIso8601String(),
      'status': status,
      'duration': duration,
    };

    if (kIsWeb) {
      _webOnOffLogs.add(log);
      return 1;
    }

    Database? db = await database;
    if (db == null) return 0;
    return await db.insert('onoff_logs', log);
  }

  // ========== STATISTICS FOR GRAPHS ==========

  Future<List<double>> getWeeklyOnTimeData() async {
    if (kIsWeb) {
      // Mock data for demo if empty
      if (_webOnOffLogs.isEmpty) return [40, 50, 45, 60, 55, 70, 75];
      return [30, 40, 50, 60, 70, 80, 90]; 
    }

    Database? db = await database;
    if (db == null) return [0, 0, 0, 0, 0, 0, 0];
    
    List<double> dailyPercentages = [];
    final now = DateTime.now();
    
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i)).toIso8601String().substring(0, 10);
      final logs = await db.query('onoff_logs', where: 'timestamp LIKE ?', whereArgs: ['$date%']);
      
      if (logs.isEmpty) {
        dailyPercentages.add(0.0);
      } else {
        int onCount = logs.where((l) => l['status'] == 'ON').length;
        dailyPercentages.add((onCount / logs.length) * 100);
      }
    }
    return dailyPercentages;
  }

  Future<List<double>> getWeeklyExerciseData() async {
    if (kIsWeb) {
      if (_webExercise.isEmpty) return [1, 2, 1, 3, 2, 4, 3];
      return [1, 1, 1, 2, 2, 2, 3];
    }

    Database? db = await database;
    if (db == null) return [0, 0, 0, 0, 0, 0, 0];
    
    List<double> dailyCounts = [];
    final now = DateTime.now();
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i)).toIso8601String().substring(0, 10);
      final sessions = await db.query('exercise_sessions', where: 'startTime LIKE ?', whereArgs: ['$date%']);
      dailyCounts.add(sessions.length.toDouble());
    }
    return dailyCounts;
  }

  Future<Map<String, dynamic>> getWeeklyStats() async {
    Database? db = await database;
    
    int exMin = 0;
    int adherence = 0;

    if (kIsWeb) {
      exMin = _webExercise.length * 10;
      adherence = _webMeds.isEmpty ? 0 : (_webMeds.where((m) => m['isTaken'] == 1).length * 100 / _webMeds.length).round();
    } else if (db != null) {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
      final exRes = await db.rawQuery('SELECT SUM(durationMinutes) as total FROM exercise_sessions WHERE startTime > ?', [weekAgo]);
      final medRes = await db.rawQuery('SELECT COUNT(*) as total, SUM(isTaken) as taken FROM medications WHERE date > ?', [weekAgo]);
      
      exMin = exRes.first['total'] as int? ?? 0;
      int total = medRes.first['total'] as int? ?? 0;
      int taken = medRes.first['taken'] as int? ?? 0;
      adherence = total == 0 ? 0 : (taken * 100 / total).round();
    }

    return {
      'exerciseMinutes': exMin,
      'medicationAdherence': adherence,
      'avgSymptom': 3.5,
    };
  }

  // Generic methods for compatibility
  Future<int> insert(String table, Map<String, dynamic> data) async {
    Database? db = await database;
    if (db == null) return 0;
    return await db.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> getExerciseReminders() async {
    Database? db = await database;
    if (db == null) return [];
    return await db.query('exercise_reminders', where: 'isActive = 1');
  }
}
