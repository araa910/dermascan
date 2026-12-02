import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/patient_data.dart';

/// Penyimpanan riwayat pemeriksaan di HP (SQLite).
class LocalDataSource {
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, 'dermascan.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE screening_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            image_path TEXT,
            symptoms_json TEXT,
            predicted_disease TEXT,
            confidence_score REAL,
            recommendation TEXT,
            created_at TEXT,
            result_json TEXT
          )
        ''');
      },
    );
  }

  /// Foto dari kamera disimpan di folder sementara, jadi disalin dulu
  /// ke folder aplikasi supaya tetap ada saat riwayat dibuka lagi.
  Future<String> saveImage(File image) async {
    final docs = await getApplicationDocumentsDirectory();
    final folder = Directory(p.join(docs.path, 'scans'));
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final name =
        'scan_${DateTime.now().millisecondsSinceEpoch}${p.extension(image.path)}';
    final saved = await image.copy(p.join(folder.path, name));
    return saved.path;
  }

  Future<int> insert({
    required String imagePath,
    required PatientData patient,
    required String diseaseCode,
    required double confidence,
    required String advice,
    required Map<String, dynamic> resultJson,
  }) async {
    final db = await _database;
    return db.insert('screening_history', {
      'image_path': imagePath,
      'symptoms_json': jsonEncode(patient.toJson()),
      'predicted_disease': diseaseCode,
      'confidence_score': confidence,
      'recommendation': advice,
      'created_at': DateTime.now().toIso8601String(),
      'result_json': jsonEncode(resultJson),
    });
  }

  Future<List<Map<String, Object?>>> getAll() async {
    final db = await _database;
    return db.query('screening_history', orderBy: 'id DESC');
  }

  Future<void> delete(int id) async {
    final db = await _database;
    final rows = await db.query(
      'screening_history',
      columns: ['image_path'],
      where: 'id = ?',
      whereArgs: [id],
    );
    if (rows.isNotEmpty) {
      final path = rows.first['image_path'] as String?;
      if (path != null) {
        final file = File(path);
        if (await file.exists()) await file.delete();
      }
    }
    await db.delete('screening_history', where: 'id = ?', whereArgs: [id]);
  }
}
