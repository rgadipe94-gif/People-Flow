import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';

class ContactsDatabase {
  ContactsDatabase._();

  static final ContactsDatabase instance = ContactsDatabase._();
  static const _databaseName = 'people_flow.db';
  static const _tableName = 'contacts';

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final created = await _openDatabase();
    _database = created;
    return created;
  }

  Future<Database> _openDatabase() async {
    final databaseDirectory = await getDatabasesPath();
    final databasePath = path.join(databaseDirectory, _databaseName);

    return openDatabase(
      databasePath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phoneNumber TEXT NOT NULL,
            email TEXT NOT NULL DEFAULT '',
            company TEXT NOT NULL DEFAULT '',
            address TEXT NOT NULL DEFAULT '',
            note TEXT NOT NULL DEFAULT '',
            avatarUrl TEXT NOT NULL DEFAULT '',
            isFavorite INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<List<Contact>> fetchContacts() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'LOWER(name) ASC');
    return maps.map(Contact.fromMap).toList();
  }

  Future<Contact> insertContact(Contact contact) async {
    final db = await database;
    final data = Map<String, Object?>.from(contact.toMap())..remove('id');
    final id = await db.insert(_tableName, data);
    return contact.copyWith(id: id);
  }

  Future<void> insertContacts(List<Contact> contacts) async {
    if (contacts.isEmpty) {
      return;
    }

    final db = await database;
    final batch = db.batch();

    for (final contact in contacts) {
      final data = Map<String, Object?>.from(contact.toMap())..remove('id');
      batch.insert(_tableName, data);
    }

    await batch.commit(noResult: true);
  }

  Future<Contact> updateContact(Contact contact) async {
    final db = await database;
    final data = Map<String, Object?>.from(contact.toMap())..remove('id');
    await db.update(_tableName, data, where: 'id = ?', whereArgs: [contact.id]);
    return contact;
  }

  Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = _database;
    if (db == null) {
      return;
    }

    await db.close();
    _database = null;
  }
}
