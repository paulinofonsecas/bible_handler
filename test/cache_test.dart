import 'package:bible_handler/bible_handler.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';

void main() {
  group('BibleCacheProvider, BibleMemoryLoader & BibleSearchProvider Tests', () {
    late Database db;
    late BibleCacheProvider cacheProvider;
    late BibleMemoryLoader memoryLoader;
    late SqlBibleSearchProvider searchProvider;

    setUp(() {
      db = sqlite3.openInMemory();
      // Create schema
      db.execute(
        'CREATE TABLE versions (id TEXT PRIMARY KEY, name TEXT, lng TEXT, last_cached INTEGER)',
      );
      db.execute(
        'CREATE TABLE books (version_id TEXT, id TEXT, name TEXT, long_name TEXT, abbreviation TEXT, PRIMARY KEY (version_id, id))',
      );
      db.execute(
        'CREATE VIRTUAL TABLE verses_fts USING fts5(version_id, book_id, chapter, verse, text)',
      );

      cacheProvider = BibleCacheProvider(db);
      memoryLoader = BibleMemoryLoader(db);
      searchProvider = SqlBibleSearchProvider(db);
    });

    tearDown(() {
      db.dispose();
    });

    final mockBible = Bible(
      name: 'Mock Bible',
      abbreviation: 'MB',
      books: [
        Book(
          id: 'GEN',
          name: 'Genesis',
          longName: 'The First Book of Moses called Genesis',
          abbreviation: 'Gen',
          chapters: [
            Chapter(
              number: 1,
              verses: [
                Verse(
                  number: 1,
                  text:
                      'In the beginning God created the heaven and the earth.',
                ),
                Verse(
                  number: 2,
                  text: 'And the earth was without form, and void.',
                ),
              ],
            ),
          ],
        ),
      ],
    );

    test('Should cache and load a Bible version', () {
      cacheProvider.cacheVersion(mockBible);

      final isCached = cacheProvider.isVersionCached('MB');
      expect(isCached, isTrue);

      final loadedBible = memoryLoader.loadVersion('MB');
      expect(loadedBible, isNotNull);
      expect(loadedBible!.name, equals('Mock Bible'));
      expect(loadedBible.books.length, equals(1));
      expect(loadedBible.books.first.id, equals('GEN'));
      expect(loadedBible.books.first.chapters.first.verses.length, equals(2));
    });

    test('Should perform FTS5 search', () {
      cacheProvider.cacheVersion(mockBible);

      final results = searchProvider.search(query: 'beginning');
      expect(results.totalResults, equals(1));
      expect(results.results.first.verse.text, contains('beginning'));
      expect(results.results.first.book.id, equals('GEN'));
      expect(results.results.first.versionId, equals('MB'));
    });

    test('Should handle empty search results', () {
      cacheProvider.cacheVersion(mockBible);

      final results = searchProvider.search(query: 'nonexistent');
      expect(results.totalResults, equals(0));
    });

    test('Should get books for a version', () {
      cacheProvider.cacheVersion(mockBible);
      final books = cacheProvider.getBooks('MB');
      expect(books.length, 1);
      expect(books.first.id, 'GEN');
      expect(books.first.name, 'Genesis');
    });

    test('Should get a specific chapter on-demand', () {
      cacheProvider.cacheVersion(mockBible);
      final chapter = cacheProvider.getChapter('MB', 'GEN', 1);
      expect(chapter, isNotNull);
      expect(chapter!.number, 1);
      expect(chapter.verses.length, 2);
      expect(
        chapter.verses.first.text,
        'In the beginning God created the heaven and the earth.',
      );
    });
  });
}
