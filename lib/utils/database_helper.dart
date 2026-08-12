import 'dart:io';
import 'dart:typed_data';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:e_signature_app/models/saved_signature_item.dart';

class DatabaseHelper {
  static DatabaseHelper? _instance;
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() {
    _instance ??= DatabaseHelper._internal();
    return _instance!;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'e_signature_app.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        // Table 1: User Profile
        await db.execute('''
          CREATE TABLE user_profile (
            id INTEGER PRIMARY KEY,
            full_name TEXT NOT NULL,
            title TEXT NOT NULL,
            department TEXT NOT NULL,
            email TEXT,
            is_guest INTEGER NOT NULL
          )
        ''');

        // Table 2: Saved Signatures
        await db.execute('''
          CREATE TABLE saved_signatures (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            image_bytes BLOB NOT NULL,
            created_at TEXT NOT NULL,
            ink_color INTEGER NOT NULL,
            is_default INTEGER NOT NULL
          )
        ''');

        // Table 3: Settings
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');

        // Insert initial Guest Profile
        await db.insert('user_profile', {
          'id': 1,
          'full_name': 'Mgeni',
          'title': 'Akaunti haijaundwa',
          'department': '',
          'email': '',
          'is_guest': 1,
        });

        // Insert initial default setting (Swahili)
        await db.insert('settings', {'key': 'language', 'value': 'swahili'});
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.update(
            'user_profile',
            {
              'full_name': 'Mgeni',
              'title': 'Akaunti haijaundwa',
              'department': '',
              'email': '',
              'is_guest': 1,
            },
            where: 'id = ?',
            whereArgs: [1],
          );
        }
      },
    );
  }

  // --- Profile Operations ---
  Future<Map<String, dynamic>?> getUserProfile() async {
    final db = await database;
    final maps = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (maps.isNotEmpty) return maps.first;
    return null;
  }

  Future<void> updateUserProfile({
    required String fullName,
    required String title,
    required String department,
    required String email,
    required bool isGuest,
  }) async {
    final db = await database;
    await db.update(
      'user_profile',
      {
        'full_name': fullName,
        'title': title,
        'department': department,
        'email': email,
        'is_guest': isGuest ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // --- Signature Operations ---
  Future<List<SavedSignatureItem>> getSignatures() async {
    final db = await database;
    final maps = await db.query('saved_signatures', orderBy: 'created_at DESC');
    return maps.map((map) {
      return SavedSignatureItem(
        id: map['id'] as String,
        title: map['title'] as String,
        imageBytes: map['image_bytes'] as Uint8List,
        createdAt: DateTime.parse(map['created_at'] as String),
        isDefault: (map['is_default'] as int) == 1,
      );
    }).toList();
  }

  Future<void> saveSignature(SavedSignatureItem sig) async {
    final db = await database;
    if (sig.isDefault) {
      await db.update('saved_signatures', {'is_default': 0});
    }
    await db.insert('saved_signatures', {
      'id': sig.id,
      'title': sig.title,
      'image_bytes': sig.imageBytes,
      'created_at': sig.createdAt.toIso8601String(),
      'ink_color': sig.inkColor.toARGB32(),
      'is_default': sig.isDefault ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteSignature(String id) async {
    final db = await database;
    await db.delete('saved_signatures', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setDefaultSignature(String id) async {
    final db = await database;
    await db.update('saved_signatures', {'is_default': 0});
    await db.update(
      'saved_signatures',
      {'is_default': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Settings Operations ---
  Future<String> getLanguage() async {
    final db = await database;
    final maps = await db.query(
      'settings',
      where: 'key = ?',
      whereArgs: ['language'],
    );
    if (maps.isNotEmpty) return maps.first['value'] as String;
    return 'swahili';
  }

  Future<void> setLanguage(String lang) async {
    final db = await database;
    await db.insert('settings', {
      'key': 'language',
      'value': lang,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
