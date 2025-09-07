import 'package:bible_handler/bible_handler.dart';

void main() async {
  final biblePath = 'C:\\Users\\PC\\Desktop\\bible_service\\bibles\\versoes_sqlite\\KJA.sqlite';
  print('--- Loading Bible with default Canonical Sorter ---');
  await loadAndPrintFirstBook(biblePath);
}

Future<void> loadAndPrintFirstBook(
  String path, {
  BookSorter sorter = const CanonicalBookSorter(),
}) async {
  print('Loading Bible from: $path');
  try {
    final bible = await loadBibleFromSqlite(path);
    print('Successfully loaded: ${bible.name} (${bible.abbreviation})');
    print('Number of books: ${bible.books.length}');

    if (bible.books.isNotEmpty) {
      final firstBook = bible.books.first;
      print('First book: ${firstBook.name}');
      if (firstBook.chapters.isNotEmpty) {
        final firstChapter = firstBook.chapters.first;
        if (firstChapter.verses.isNotEmpty) {
          final firstVerse = firstChapter.verses.first;
          print(
            'First verse: ${firstBook.name} ${firstChapter.number}:${firstVerse.number} - "${firstVerse.text}"',
          );
        }
      }
    }
  } catch (e) {
    print('An error occurred: $e');
  }
}
