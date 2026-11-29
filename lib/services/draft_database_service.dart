import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

/// Layanan penyimpanan draf lokal berbasis SQLite (Android/iOS)
/// dengan fallback SharedPreferences saat dijalankan di Flutter Web.
class DraftDatabaseService {
  static final DraftDatabaseService _instance =
      DraftDatabaseService._internal();
  factory DraftDatabaseService() => _instance;
  DraftDatabaseService._internal();

  static const String _dbName = 'sigap_local.db';
  static const int _dbVersion = 1;

  static const String tablePuprDrafts = 'pupr_drafts';
  static const String tableWargaDrafts = 'warga_drafts';
  static const String activeWargaDraftId = 'active_warga_draft';

  static const String _webPuprIndexKey = 'sigap_web_draft_pupr_ids';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);
    _database = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tablePuprDrafts (
            task_id TEXT PRIMARY KEY,
            persentase INTEGER NOT NULL,
            tahap TEXT NOT NULL,
            tahap_ke INTEGER NOT NULL,
            catatan TEXT NOT NULL,
            metode_penanganan TEXT NOT NULL,
            volume_kerusakan TEXT NOT NULL,
            materials_json TEXT NOT NULL,
            estimasi_anggaran TEXT,
            target_selesai TEXT,
            foto_progres_path TEXT,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableWargaDrafts (
            id TEXT PRIMARY KEY,
            id_kecamatan INTEGER,
            id_desa INTEGER,
            id_jalan INTEGER,
            id_kategori INTEGER,
            tingkat_bahaya TEXT NOT NULL,
            koordinat TEXT NOT NULL,
            patokan TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            foto_path TEXT,
            foto_tag TEXT,
            foto_time TEXT,
            updated_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  String _webRowKey(String table, String key) => 'sigap_web_draft_${table}_$key';

  Future<void> _upsertRow({
    required String table,
    required String key,
    required Map<String, dynamic> row,
  }) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_webRowKey(table, key), jsonEncode(row));
      if (table == tablePuprDrafts) {
        final ids = (prefs.getStringList(_webPuprIndexKey) ?? []).toSet()
          ..add(key);
        await prefs.setStringList(_webPuprIndexKey, ids.toList());
      }
      return;
    }

    final db = await database;
    await db.insert(
      table,
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> _getRow({
    required String table,
    required String keyColumn,
    required String key,
  }) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webRowKey(table, key));
      if (raw == null || raw.isEmpty) return null;
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    }

    final db = await database;
    final rows = await db.query(
      table,
      where: '$keyColumn = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Map<String, dynamic>.from(rows.first);
  }

  Future<void> _deleteRow({
    required String table,
    required String keyColumn,
    required String key,
  }) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_webRowKey(table, key));
      if (table == tablePuprDrafts) {
        final ids = (prefs.getStringList(_webPuprIndexKey) ?? []).toSet()
          ..remove(key);
        await prefs.setStringList(_webPuprIndexKey, ids.toList());
      }
      return;
    }

    final db = await database;
    await db.delete(
      table,
      where: '$keyColumn = ?',
      whereArgs: [key],
    );
  }

  // === DRAF PUPR ===

  Future<void> savePuprDraft(Map<String, dynamic> row) async {
    final taskId = row['task_id']?.toString() ?? '';
    if (taskId.isEmpty) return;
    await _upsertRow(table: tablePuprDrafts, key: taskId, row: row);
  }

  Future<Map<String, dynamic>?> getPuprDraft(String taskId) {
    return _getRow(
      table: tablePuprDrafts,
      keyColumn: 'task_id',
      key: taskId,
    );
  }

  Future<void> deletePuprDraft(String taskId) {
    return _deleteRow(
      table: tablePuprDrafts,
      keyColumn: 'task_id',
      key: taskId,
    );
  }

  Future<Set<String>> getPuprDraftIds() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return (prefs.getStringList(_webPuprIndexKey) ?? []).toSet();
    }

    final db = await database;
    final rows = await db.query(tablePuprDrafts, columns: ['task_id']);
    return rows
        .map((r) => r['task_id']?.toString() ?? '')
        .where((id) => id.isNotEmpty)
        .toSet();
  }

  // === DRAF WARGA (1 Draf Aktif) ===

  Future<void> saveWargaDraft(Map<String, dynamic> row) async {
    final payload = Map<String, dynamic>.from(row)
      ..['id'] = activeWargaDraftId;
    await _upsertRow(
      table: tableWargaDrafts,
      key: activeWargaDraftId,
      row: payload,
    );
  }

  Future<Map<String, dynamic>?> getWargaDraft() {
    return _getRow(
      table: tableWargaDrafts,
      keyColumn: 'id',
      key: activeWargaDraftId,
    );
  }

  Future<void> deleteWargaDraft() {
    return _deleteRow(
      table: tableWargaDrafts,
      keyColumn: 'id',
      key: activeWargaDraftId,
    );
  }
}
