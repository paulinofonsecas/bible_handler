import 'package:sqlite3/sqlite3.dart';

import 'interfaces.dart';
import 'models.dart';

/// Implementation of [VerseInteractionProvider] using SQLite.
class SqlVerseInteractionProvider implements VerseInteractionProvider {
  final Database db;

  SqlVerseInteractionProvider(this.db);

  @override
  void markVerse({
    required String versionId,
    required String bookId,
    required int chapterNumber,
    required int verseNumber,
    String? color,
    String? categoryId,
  }) {
    db.execute('BEGIN TRANSACTION');
    try {
      // 1. Insert or update marked verse
      db.execute(
        'REPLACE INTO marked_verses (version_id, book_id, chapter, verse, color, created_at) VALUES (?, ?, ?, ?, ?, ?)',
        [
          versionId,
          bookId,
          chapterNumber,
          verseNumber,
          color,
          DateTime.now().millisecondsSinceEpoch,
        ],
      );
      final id = db.lastInsertRowId;

      // 2. If categoryId is provided, link it
      if (categoryId != null) {
        db.execute(
          'INSERT OR IGNORE INTO verse_categories (marked_verse_id, category_id) VALUES (?, ?)',
          [id, int.parse(categoryId)],
        );
      }
      db.execute('COMMIT');
    } finally {
      // if (db.isInTransaction) {
      //   db.execute('ROLLBACK');
      // }
    }
  }

  @override
  void unmarkVerse({
    required String versionId,
    required String bookId,
    required int chapterNumber,
    required int verseNumber,
  }) {
    db.execute(
      'DELETE FROM marked_verses WHERE version_id = ? AND book_id = ? AND chapter = ? AND verse = ?',
      [versionId, bookId, chapterNumber, verseNumber],
    );
  }

  @override
  List<SearchResult> getMarkedVerses({String? categoryId}) {
    String sql = '''
      SELECT v.*, b.name as book_name, b.long_name as book_long_name, b.abbreviation as book_abbreviation
      FROM marked_verses mv_meta
      JOIN books b ON mv_meta.version_id = b.version_id AND mv_meta.book_id = b.id
      JOIN verses_fts v ON mv_meta.version_id = v.version_id AND mv_meta.book_id = v.book_id 
           AND mv_meta.chapter = v.chapter AND mv_meta.verse = v.verse
    ''';

    List<dynamic> args = [];

    if (categoryId != null) {
      sql +=
          ' JOIN verse_categories vc ON mv_meta.id = vc.marked_verse_id WHERE vc.category_id = ?';
      args.add(int.parse(categoryId));
    }

    final results = db.select(sql, args);

    return results.map((row) {
      final book = Book(
        id: row['book_id'] as String,
        name: row['book_name'] as String,
        longName: row['book_long_name'] as String,
        abbreviation: row['book_abbreviation'] as String,
        chapters: [],
      );

      final chapter = Chapter(
        number: row['chapter'] as int,
        verses: [],
      );

      final verse = Verse(
        number: row['verse'] as int,
        text: row['text'] as String,
      );

      return SearchResult(
        versionId: row['version_id'] as String,
        book: book,
        chapter: chapter,
        verse: verse,
      );
    }).toList();
  }

  @override
  String createCategory({required String name, String? color}) {
    db.execute('INSERT INTO categories (name, color) VALUES (?, ?)', [name, color]);
    return db.lastInsertRowId.toString();
  }

  @override
  void deleteCategory(String categoryId) {
    db.execute('DELETE FROM categories WHERE id = ?', [int.parse(categoryId)]);
  }

  @override
  List<VerseCategory> getCategories() {
    final results = db.select('SELECT * FROM categories');
    return results
        .map((row) => VerseCategory.fromMap({
              'id': row['id'].toString(),
              'name': row['name'],
              'color': row['color'],
            }))
        .toList();
  }
}
