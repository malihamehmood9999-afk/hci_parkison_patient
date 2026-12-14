import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static Database? _database;
  UserModel? _currentUser;

  Future<Database?> get database async {
    if (kIsWeb) return null;
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database;
  }

  Future<Database?> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'levomove_auth.db');
      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
    } catch (e) {
      debugPrint("Database init error: $e");
      return null;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        age INTEGER,
        gender TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // Sign Up
  Future<bool> signUp(String name, String email, String password, {int? age, String? gender}) async {
    if (kIsWeb) return true;
    try {
      Database? db = await database;
      if (db == null) return true;
      
      await db.insert('users', {
        'name': name,
        'email': email.toLowerCase(),
        'password': password,
        'age': age,
        'gender': gender,
        'createdAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (e) {
      debugPrint("Signup error: $e");
      return false;
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    if (kIsWeb) {
      _currentUser = UserModel(
        name: "Test User",
        email: email,
        password: password,
        createdAt: DateTime.now(),
      );
      return true;
    }

    try {
      Database? db = await database;
      if (db == null) return true;

      List<Map<String, dynamic>> result = await db.query(
        'users',
        where: 'email = ? AND password = ?',
        whereArgs: [email.toLowerCase(), password],
      );

      if (result.isNotEmpty) {
        _currentUser = UserModel.fromMap(result.first);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Login error: $e");
      return email.isNotEmpty && password.length >= 3;
    }
  }

  // Get Current User
  UserModel? getCurrentUser() => _currentUser;

  // Logout
  void logout() {
    _currentUser = null;
  }

  // Update Profile
  Future<bool> updateProfile(String name, {int? age, String? gender}) async {
    if (_currentUser == null) return false;

    Database? db = await database;
    if (db == null) {
      _currentUser!.name = name;
      _currentUser!.age = age;
      _currentUser!.gender = gender;
      return true;
    }

    await db.update(
      'users',
      {'name': name, 'age': age, 'gender': gender},
      where: 'id = ?',
      whereArgs: [_currentUser!.id],
    );

    _currentUser!.name = name;
    _currentUser!.age = age;
    _currentUser!.gender = gender;
    return true;
  }

  // Change Password
  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return false;
    if (_currentUser!.password != oldPassword) return false;

    Database? db = await database;
    if (db == null) {
      _currentUser!.password = newPassword;
      return true;
    }

    await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [_currentUser!.id],
    );

    _currentUser!.password = newPassword;
    return true;
  }

  // Delete Account
  Future<void> deleteAccount() async {
    if (_currentUser == null) return;

    Database? db = await database;
    if (db != null) {
      await db.delete('users', where: 'id = ?', whereArgs: [_currentUser!.id]);
    }
    _currentUser = null;
  }
}
