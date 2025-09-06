import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';
import 'models.dart';
import 'sorting/book_sorter.dart';
import 'sorting/canonical_book_sorter.dart';

class UsxParser {
  Future<Bible> parse(String directoryPath, {BookSorter sorter = const CanonicalBookSorter()}) async {
    // 1. Parse metadata
    final metadataFile = File(p.join(directoryPath, 'metadata.xml'));
    final metadataContent = await metadataFile.readAsString();
    final metadataDocument = XmlDocument.parse(metadataContent);

    final name = metadataDocument.findAllElements('identification').first.findElements('name').first.innerText;
    final abbreviation = metadataDocument.findAllElements('identification').first.findElements('abbreviation').first.innerText;

    // 2. Find USX files
    final usxDirectory = Directory(p.join(directoryPath, 'release', 'USX_1'));
    final files = await usxDirectory.list().toList();
    final usxFiles = files.where((f) => f.path.endsWith('.usx')).cast<File>();

    var books = <Book>[];
    for (final file in usxFiles) {
      final book = await _parseBook(file);
      books.add(book);
    }
    
    // 3. Sort books using the provided strategy
    books = sorter.sort(books);

    return Bible(name: name, abbreviation: abbreviation, books: books);
  }

  Future<Book> _parseBook(File file) async {
    final bookId = p.basenameWithoutExtension(file.path);
    final content = await file.readAsString();
    final document = XmlDocument.parse(content);

    final bookName = document.findAllElements('book').first.innerText;

    final chapters = <Chapter>[];
    final Map<int, List<Verse>> versesByChapter = {};
    int currentChapterNum = 0;

    for (final node in document.rootElement.children) {
      if (node is! XmlElement) continue;

      if (node.name.local == 'chapter') {
        currentChapterNum = int.parse(node.getAttribute('number')!);
        versesByChapter.putIfAbsent(currentChapterNum, () => []);
      } else if (node.name.local == 'para') {
        final verseElement = node.findElements('verse').firstOrNull;
        if (verseElement != null && currentChapterNum > 0) {
          final verseNumber = int.parse(verseElement.getAttribute('number')!);
          final verseText = verseElement.following
              .whereType<XmlText>()
              .first
              .text
              .trim();

          if (verseText.isNotEmpty) {
            versesByChapter[currentChapterNum]!
                .add(Verse(number: verseNumber, text: verseText));
          }
        }
      }
    }

    final sortedChapterKeys = versesByChapter.keys.toList()..sort();

    for (final chapterNum in sortedChapterKeys) {
      final verses = versesByChapter[chapterNum]!;
      verses.sort((a, b) => a.number.compareTo(b.number));
      chapters.add(Chapter(number: chapterNum, verses: verses));
    }

    return Book(id: bookId, name: bookName, chapters: chapters);
  }
}
