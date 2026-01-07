import 'package:sqlite3/sqlite3.dart';

class BibleDatabase {
  final Database db;

  BibleDatabase(this.db);

  void init() {
    _createTables();
  }

  void _createTables() {
    db.execute('''
      CREATE VIRTUAL TABLE IF NOT EXISTS verses_fts USING fts5(
        version_id,
        book_id,
        chapter,
        verse,
        text
      );
    ''');
  }
}
