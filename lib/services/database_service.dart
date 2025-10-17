import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/attendance.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('attendease.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        // id TEXT PRIMARY KEY,
        // email TEXT NOT NULL UNIQUE,
        // password TEXT NOT NULL,
        // name TEXT NOT NULL,
        // role TEXT NOT NULL,
        // department TEXT,
        // position TEXT,
        // phone TEXT,
        // createdAt TEXT NOT NULL
        id TEXT PRIMARY KEY,
email TEXT,
name TEXT,
role TEXT,
department TEXT,
position TEXT,
phone TEXT,
createdAt TEXT,
password TEXT,
companyName TEXT,
profileImageUrl TEXT
      )
    ''');

    // Attendance table
    await db.execute('''
      CREATE TABLE attendance (
        id TEXT PRIMARY KEY,
        employeeId TEXT NOT NULL,
        employeeName TEXT NOT NULL,
        punchInTime TEXT NOT NULL,
        punchOutTime TEXT,
        punchInPhoto TEXT NOT NULL,
        punchOutPhoto TEXT,
        punchInLocation TEXT NOT NULL,
        punchOutLocation TEXT,
        punchInLatitude REAL,
        punchInLongitude REAL,
        punchOutLatitude REAL,
        punchOutLongitude REAL,
        status TEXT NOT NULL,
        hoursWorked REAL,
        FOREIGN KEY (employeeId) REFERENCES users (id)
      )
    ''');

    // Insert demo users
    await db.insert('users', {
      'id': 'emp1',
      'email': 'employee@demo.com',
      'password': 'demo123',
      'name': 'Alex Chen',
      'role': 'employee',
      'department': 'Engineering',
      'position': 'Software Developer',
      'phone': '+1234567890',
      'createdAt': DateTime.now().toIso8601String(),
    });

    await db.insert('users', {
      'id': 'mgr1',
      'email': 'manager@demo.com',
      'password': 'demo123',
      'name': 'Sarah Johnson',
      'role': 'manager',
      'department': 'Engineering',
      'position': 'Engineering Manager',
      'phone': '+1234567891',
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  // User operations
  Future<User?> getUserByEmail(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

  Future<List<User>> getAllEmployees() async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'role = ?',
      whereArgs: ['employee'],
      orderBy: 'name ASC',
    );

    return maps.map((map) => User.fromMap(map)).toList();
  }

  Future<int> insertUser(User user, String password) async {
    final db = await database;
    final data = user.toMap();
    data['password'] = password;
    return await db.insert('users', data);
  }

  Future<int> updateUser(User user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(String id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Attendance operations
  Future<int> insertAttendance(Attendance attendance) async {
    final db = await database;
    return await db.insert('attendance', attendance.toMap());
  }

  Future<int> updateAttendance(Attendance attendance) async {
    final db = await database;
    return await db.update(
      'attendance',
      attendance.toMap(),
      where: 'id = ?',
      whereArgs: [attendance.id],
    );
  }

  Future<Attendance?> getTodayAttendance(String employeeId) async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final maps = await db.query(
      'attendance',
      where: 'employeeId = ? AND punchInTime >= ? AND punchInTime < ?',
      whereArgs: [
        employeeId,
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
    );

    if (maps.isNotEmpty) {
      return Attendance.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Attendance>> getAttendanceByEmployee(String employeeId) async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      where: 'employeeId = ?',
      whereArgs: [employeeId],
      orderBy: 'punchInTime DESC',
    );

    return maps.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAllAttendance() async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      orderBy: 'punchInTime DESC',
    );

    return maps.map((map) => Attendance.fromMap(map)).toList();
  }

  Future<List<Attendance>> getAttendanceByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final db = await database;
    final maps = await db.query(
      'attendance',
      where: 'punchInTime >= ? AND punchInTime < ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'punchInTime DESC',
    );

    return maps.map((map) => Attendance.fromMap(map)).toList();
  }
}
