import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../modele/redacteur.dart';

class DatabaseManager {
  static Database? _database;
  static List<Redacteur> _webRedacteurs = []; // In-memory storage for web

  Future<Database> get database async {
    if (!kIsWeb) {
      if (_database != null) return _database!;
      _database = await initDatabase();
      return _database!;
    }
    throw Exception('Database not available on web');
  }

  Future<Database> initDatabase() async {
    final path = join(await getDatabasesPath(), 'redacteurs.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE redacteurs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nom TEXT,
            prenom TEXT,
            email TEXT
          )
        ''');
      },
    );
  }

  Future<List<Redacteur>> getAllRedacteurs() async {
    if (kIsWeb) {
      return _webRedacteurs;
    }
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('redacteurs');

    return maps
        .map(
          (e) => Redacteur(
            id: e['id'],
            nom: e['nom'],
            prenom: e['prenom'],
            email: e['email'],
          ),
        )
        .toList();
  }

  Future<void> insertRedacteur(Redacteur redacteur) async {
    if (kIsWeb) {
      // Generate a simple ID for web
      final newId = _webRedacteurs.isEmpty
          ? 1
          : (_webRedacteurs
                    .map((r) => r.id ?? 0)
                    .reduce((a, b) => a > b ? a : b) +
                1);
      _webRedacteurs.add(
        Redacteur(
          id: newId,
          nom: redacteur.nom,
          prenom: redacteur.prenom,
          email: redacteur.email,
        ),
      );
      return;
    }
    final db = await database;
    await db.insert('redacteurs', redacteur.toMap());
  }

  Future<void> updateRedacteur(Redacteur redacteur) async {
    if (kIsWeb) {
      final index = _webRedacteurs.indexWhere((r) => r.id == redacteur.id);
      if (index != -1) {
        _webRedacteurs[index] = redacteur;
      }
      return;
    }
    final db = await database;
    await db.update(
      'redacteurs',
      redacteur.toMap(),
      where: 'id = ?',
      whereArgs: [redacteur.id],
    );
  }

  Future<void> deleteRedacteur(int id) async {
    if (kIsWeb) {
      _webRedacteurs.removeWhere((r) => r.id == id);
      return;
    }
    final db = await database;
    await db.delete('redacteurs', where: 'id = ?', whereArgs: [id]);
  }
}
