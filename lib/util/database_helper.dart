import 'package:crud_application/models/students.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String databasePath = await getDatabasesPath();
    String path = join(databasePath, 'student_manager.db');
    return await openDatabase(path, version: 1, onCreate: _createDatabase);
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE students(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      email TEXT NOT NULL,
      phone TEXT NOT NULL,
      course TEXT NOT NULL
    )
  ''');
  }

  Future<int> insertStudent(Students students) async {
    final db = await database;
    return await db.insert('students', students.toMap()..remove('id'));
  }

  Future<List<Students>> getAllStudents() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'students',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (index) => Students.formMap(maps[index]));
  }

  // =========================
  // UPDATE: Update Student
  // =========================

  Future<int> updateStudent(Students students) async {
    final db = await database;

    return await db.update(
      'students',
      students.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [students.id],
    );
  }

  // =========================
  // DELETE: Delete Student
  // =========================

  Future<int> deleteStudent(int id) async {
    final db = await database;

    return await db.delete('students', where: 'id = ?', whereArgs: [id]);
  }

  // Get Total Students

  Future<int> getStudentCount() async {
    final db = await database;

    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM students'),
        ) ??
        0;
  }

  Future<List<Students>> searchStudents(String keyword) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      'students',

      where: '''
      name LIKE ?
      OR email LIKE ?
      OR phone LIKE ?
      OR course LIKE ?
    ''',

      whereArgs: ['%$keyword%', '%$keyword%', '%$keyword%', '%$keyword%'],

      orderBy: 'id DESC',
    );

    return maps.map((map) {
      return Students.formMap(map);
    }).toList();
  }
}
