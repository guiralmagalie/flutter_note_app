import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';
import '../models/user.dart';

class DatabaseManager {
  static Database? _database;
  static const String _databaseName = 'notes.db';
  static const int _databaseVersion = 1;

  // Table et colonnes Note
  static const String tableNotes = 'notes';
  static const String columnId = 'id';
  static const String columnTitre = 'titre';
  static const String columnContenu = 'contenu';

  // Table et colonnes User
  static const String tableUsers = 'users';
  static const String columnEmail = 'email';
  static const String columnPassword = 'password';


  DatabaseManager._privateConstructor();
  static final DatabaseManager instance = DatabaseManager._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableNotes (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnTitre TEXT NOT NULL,
        $columnContenu TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableUsers (
        $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
        $columnEmail TEXT NOT NULL UNIQUE,
        $columnPassword TEXT NOT NULL
      )
    ''');
  }

  // Récupérer toutes les notes
  Future<List<Note>> getAllNotes() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> maps = await db.query(tableNotes);
    return List.generate(maps.length, (i) {
      return Note.fromMap(maps[i]);
    });
  }

  // Insérer une note
  Future<int> insertNote(Note note) async {
    Database db = await instance.database;
    return await db.insert(tableNotes, note.toMap());
  }

  // Mettre à jour une note
  Future<int> updateNote(Note note) async {
    Database db = await instance.database;
    return await db.update(
      tableNotes,
      note.toMap(),
      where: '$columnId = ?',
      whereArgs: [note.id],
    );
  }

  // Insérer un user
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert(tableUsers, user.toMap());
  }

  // Recherche par email
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(tableUsers, where: '$columnEmail = ?', whereArgs: [email]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // Supprimer une note
  Future<int> deleteNote(int id) async {
    Database db = await instance.database;
    return await db.delete(
      tableNotes,
      where: '$columnId = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    Database db = await instance.database;
    db.close();
  }
}
