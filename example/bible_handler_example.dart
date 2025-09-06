import 'package:bible_handler/bible_handler.dart';

void main() async {
  final biblePath = '..\\versoes_xml\\KJA';
  print('--- Loading Bible with default Canonical Sorter ---');
  await loadAndPrintFirstBook(biblePath);

  print('\n--- Loading Bible with NoOpSorter (no sorting) ---');
  await loadAndPrintFirstBook(biblePath, sorter: const NoOpBookSorter());
}

Future<void> loadAndPrintFirstBook(String path, {BookSorter sorter = const CanonicalBookSorter()}) async {
  print('Loading Bible from: $path');
  try {
    final bible = await loadBibleFromDirectory(path, sorter: sorter);
    print('Successfully loaded: ${bible.name} (${bible.abbreviation})');
    print('Number of books: ${bible.books.length}');

    if (bible.books.isNotEmpty) {
      final firstBook = bible.books.first;
      print('First book: ${firstBook.name}');
      if (firstBook.chapters.isNotEmpty) {
        final firstChapter = firstBook.chapters.first;
        if (firstChapter.verses.isNotEmpty) {
          final firstVerse = firstChapter.verses.first;
          print('First verse: ${firstBook.name} ${firstChapter.number}:${firstVerse.number} - "${firstVerse.text}"');
        }
      }
    }
  } catch (e) {
    print('An error occurred: $e');
  }
}
