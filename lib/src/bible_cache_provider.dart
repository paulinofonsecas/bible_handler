import 'package:sqlite3/sqlite3.dart';

import 'models.dart';

/// Handles caching of Bible versions into the SQLite database.
class BibleCacheProvider {
  final Database db;

  BibleCacheProvider(this.db);

  /// Caches a complete [Bible] version into the database.
  ///
  /// This includes metadata in the `versions` table and all verses
  /// in the `verses_fts` virtual table for fast searching.
  void cacheVersion(Bible bible, {String? versionId}) {
    final id = versionId ?? bible.abbreviation;
    db.execute('BEGIN TRANSACTION');
    try {
      // 1. Insert version metadata
      db.execute('REPLACE INTO versions (id, name, lng, last_cached) VALUES (?, ?, ?, ?)', [
        id,
        bible.name,
        bible.languageIso,
        DateTime.now().millisecondsSinceEpoch,
      ]);

      // 2. Insert books metadata
      final bookStatement = db.prepare('REPLACE INTO books (version_id, id, name, long_name, abbreviation) VALUES (?, ?, ?, ?, ?)');
      for (final book in bible.books) {
        bookStatement.execute([
          id,
          book.id,
          book.name,
          book.longName,
          book.abbreviation,
        ]);
      }
      bookStatement.dispose();

      // 3. Insert verses into FTS table
      final verseStatement = db.prepare('INSERT INTO verses_fts (version_id, book_id, chapter, verse, text) VALUES (?, ?, ?, ?, ?)');
      for (final book in bible.books) {
        for (final chapter in book.chapters) {
          for (final verse in chapter.verses) {
            verseStatement.execute([
              id,
              book.id,
              chapter.number,
              verse.number,
              verse.text,
            ]);
          }
        }
      }
      verseStatement.dispose();
      db.execute('COMMIT');
    } finally {
      // Ensure we don't leave a transaction open
      // if (db.isInTransaction) {
      //   db.execute('ROLLBACK');
      // }
    }
  }

  /// Retrieves a cached [Bible] version from the database.
  Bible? getBible(String versionId) {
    final versionResults = db.select(
      'SELECT * FROM versions WHERE id = ?',
      [versionId],
    );

    if (versionResults.isEmpty) return null;

    final versionData = versionResults.first;

    final bookResults = db.select(
      'SELECT * FROM books WHERE version_id = ?',
      [versionId],
    );

    final books = <Book>[];

    for (final bookData in bookResults) {
      final bookId = bookData['id'] as String;

      final verseResults = db.select(
        'SELECT * FROM verses_fts WHERE version_id = ? AND book_id = ? ORDER BY chapter, verse',
        [versionId, bookId],
      );

      final chaptersMap = <int, List<Verse>>{};

      for (final verseData in verseResults) {
        final chapterNum = verseData['chapter'] as int;
        final verseNum = verseData['verse'] as int;
        final text = verseData['text'] as String;

        chaptersMap
            .putIfAbsent(chapterNum, () => [])
            .add(Verse(number: verseNum, text: text));
      }

      final chapters = chaptersMap.entries
          .map((e) => Chapter(number: e.key, verses: e.value))
          .toList();

      books.add(
        Book(
          id: bookId,
          name: bookData['name'] as String,
          longName: bookData['long_name'] as String,
          abbreviation: bookData['abbreviation'] as String,
          chapters: chapters,
        ),
      );
    }

    return Bible(
      name: versionData['name'] as String,
      abbreviation: versionData['id'] as String,
      languageIso: versionData['lng'] as String?,
      books: books,
    );
  }

  /// Retrieves only the books metadata for a cached version.
  List<Book> getBooks(String versionId) {
    final bookResults = db.select(
      'SELECT * FROM books WHERE version_id = ?',
      [versionId],
    );

    return bookResults.map((row) {
      return Book(
        id: row['id'] as String,
        name: row['name'] as String,
        longName: row['long_name'] as String,
        abbreviation: row['abbreviation'] as String,
        chapters: [], // Chapters loaded on demand
      );
    }).toList();
  }

  /// Retrieves a specific chapter for a cached version.
  Chapter? getChapter(
    String versionId,
    String bookId,
    int chapterNumber,
  ) {
    final verseResults = db.select(
      'SELECT * FROM verses_fts WHERE version_id = ? AND book_id = ? AND chapter = ? ORDER BY verse',
      [versionId, bookId, chapterNumber],
    );

    if (verseResults.isEmpty) return null;

    final verses = verseResults.map((row) {
      return Verse(number: row['verse'] as int, text: row['text'] as String);
    }).toList();

    return Chapter(number: chapterNumber, verses: verses);
  }

  /// Checks if a version is already cached.
  bool isVersionCached(String versionId) {
    final results = db.select(
      'SELECT id FROM versions WHERE id = ?',
      [versionId],
    );
    return results.isNotEmpty;
  }

  /// Removes a cached version from the database.
  void removeVersion(String versionId) {
    db.execute('BEGIN TRANSACTION');
    try {
      db.execute('DELETE FROM versions WHERE id = ?', [versionId]);
      db.execute(
        'DELETE FROM books WHERE version_id = ?',
        [versionId],
      );
      db.execute(
        'DELETE FROM verses_fts WHERE version_id = ?',
        [versionId],
      );
      db.execute('COMMIT');
    } finally {
      // if (db.isInTransaction) {
      //   db.execute('ROLLBACK');
      // }
    }
  }
}

