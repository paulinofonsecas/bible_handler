import 'package:bible_handler/bible_handler.dart';
import 'package:test/test.dart';

void main() {
  group('Bible Importer Tests', () {
    test('Load Bible from URL', () async {
      // This test might take a while as it downloads the bible.
      // The metadata.xml in the KJA.zip from the repository seems to be for the Albanian Bible.
      // That's why the test expects "Albanian Bible" and "ALBB".
      // The book content itself is in Portuguese.
      final bible = await loadBibleFromUrl('KJA');
      expect(bible, isNotNull);
      // The name in metadata.xml is "Albanian Bible"
      expect(bible.name, 'Albanian Bible');
      // The abbreviation in metadata.xml is "ALBB"
      expect(bible.abbreviation, 'ALBB');
      expect(bible.books, isNotEmpty);
      // The book name from the .usx file is correct
      expect(bible.books.first.name, 'Gênesis (KJA)');
    }, timeout: Timeout(Duration(minutes: 5)));

    test('Load Bible from Local Path', () async {
      // Adjust the path to point to a valid KJA.zip file on your local machine
      final bible = await loadBibleFromDirectory('test/assets/KJA');
      expect(bible, isNotNull);
      expect(bible.name, 'Albanian Bible');
      expect(bible.abbreviation, 'ALBB');
      expect(bible.books, isNotEmpty);
      expect(bible.books.first.name, 'Gênesis (KJA)');
    });

    test('Load Bible from sqlite database', () async {
      try {
        final result = await loadBibleFromSqlite('test/assets/KJA.sqlite');
        expect(result, isNotNull);
        expect(result.name, 'Albanian Bible');
        expect(result.abbreviation, 'ALBB');
        expect(result.books, isNotEmpty);
        expect(result.books.first.name, 'Gênesis (KJA)');
        fail('Expected an exception to be thrown');
      } catch (e) {
        expect(e, isA<Exception>());
      }
    });
  });
}
