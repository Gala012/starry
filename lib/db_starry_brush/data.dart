import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_starry_brush_entity.dart';
class StarryBrushDatabase {
  static final StarryBrushDatabase _instance = StarryBrushDatabase._internal();
  static Database? _database;
  factory StarryBrushDatabase() => _instance;
  StarryBrushDatabase._internal();
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'starry_brush.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE processing_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp TEXT NOT NULL,
        original_image_path TEXT NOT NULL,
        original_image_thumbnail TEXT NOT NULL,
        original_image_size INTEGER NOT NULL,
        original_image_dimensions TEXT NOT NULL,
        processed_image_path TEXT NOT NULL,
        processed_image_thumbnail TEXT NOT NULL,
        processed_image_size INTEGER NOT NULL,
        processed_image_dimensions TEXT NOT NULL,
        operations TEXT NOT NULL,
        summary TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE presets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        params TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_processing_history_timestamp ON processing_history(timestamp DESC)');
    await db.execute('CREATE INDEX idx_presets_type ON presets(type)');
  }
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  }
  Future<int> insertProcessingHistory(ProcessingHistory history) async {
    final db = await database;
    final count = await db.query('processing_history');
    if (count.length >= 50) {
      await _deleteOldestHistory();
    }
    return await db.insert('processing_history', history.toMap());
  }
  Future<void> _deleteOldestHistory() async {
    final db = await database;
    await db.delete(
      'processing_history',
      where: 'id = (SELECT id FROM processing_history ORDER BY timestamp ASC LIMIT 1)',
    );
  }
  Future<List<ProcessingHistory>> getAllProcessingHistory() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'processing_history',
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return ProcessingHistory.fromMap(maps[i]);
    });
  }
  Future<ProcessingHistory?> getProcessingHistoryById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'processing_history',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return ProcessingHistory.fromMap(maps.first);
  }
  Future<List<ProcessingHistory>> getProcessingHistoryByTimeRange(
    String startTime,
    String endTime,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'processing_history',
      where: 'timestamp >= ? AND timestamp <= ?',
      whereArgs: [startTime, endTime],
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return ProcessingHistory.fromMap(maps[i]);
    });
  }
  Future<List<ProcessingHistory>> getProcessingHistoryByOperationType(
    String operationType,
  ) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'processing_history',
      where: 'operations LIKE ?',
      whereArgs: ['%"type":"$operationType"%'],
      orderBy: 'timestamp DESC',
    );
    return List.generate(maps.length, (i) {
      return ProcessingHistory.fromMap(maps[i]);
    });
  }
  Future<int> deleteProcessingHistory(int id) async {
    final db = await database;
    return await db.delete(
      'processing_history',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<int> deleteProcessingHistoryBatch(List<int> ids) async {
    final db = await database;
    return await db.delete(
      'processing_history',
      where: 'id IN (${ids.map((_) => '?').join(', ')})',
      whereArgs: ids,
    );
  }
  Future<int> clearAllProcessingHistory() async {
    final db = await database;
    return await db.delete('processing_history');
  }
  Future<int> getProcessingHistoryCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM processing_history');
    return Sqflite.firstIntValue(result) ?? 0;
  }
  Future<int> insertPreset(Preset preset) async {
    final db = await database;
    return await db.insert('presets', preset.toMap());
  }
  Future<List<Preset>> getAllPresets() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'presets',
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) {
      return Preset.fromMap(maps[i]);
    });
  }
  Future<List<Preset>> getPresetsByType(String type) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'presets',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) {
      return Preset.fromMap(maps[i]);
    });
  }
  Future<Preset?> getPresetById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'presets',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return Preset.fromMap(maps.first);
  }
  Future<int> updatePreset(Preset preset) async {
    final db = await database;
    return await db.update(
      'presets',
      preset.toMap(),
      where: 'id = ?',
      whereArgs: [preset.id],
    );
  }
  Future<int> deletePreset(int id) async {
    final db = await database;
    return await db.delete(
      'presets',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<int> deletePresetsBatch(List<int> ids) async {
    final db = await database;
    return await db.delete(
      'presets',
      where: 'id IN (${ids.map((_) => '?').join(', ')})',
      whereArgs: ids,
    );
  }
  Future<int> clearAllPresets() async {
    final db = await database;
    return await db.delete('presets');
  }
  Future<int> getPresetsCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) FROM presets');
    return Sqflite.firstIntValue(result) ?? 0;
  }
  static String operationsToJson(List<Operation> operations) {
    return jsonEncode(operations.map((e) => e.toMap()).toList());
  }
  static List<Operation> operationsFromJson(String json) {
    final List<dynamic> list = jsonDecode(json);
    return list.map((e) => Operation.fromMap(e as Map<String, dynamic>)).toList();
  }
  static String paramsToJson(Map<String, dynamic> params) {
    return jsonEncode(params);
  }
  static Map<String, dynamic> paramsFromJson(String json) {
    return jsonDecode(json);
  }
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
