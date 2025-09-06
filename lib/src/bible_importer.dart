import 'models.dart';
import 'sqlite_parser.dart';
import 'usx_parser.dart';
import 'sorting/book_sorter.dart';
import 'sorting/canonical_book_sorter.dart';

/// A top-level function to load a Bible version from a directory.
///
/// This function encapsulates the parsing logic and provides a simple
/// entry point for loading a Bible.
///
/// [directoryPath] is the root directory of the Bible version,
/// containing metadata.xml and the release/USX_1 folder.
///
/// An optional [sorter] can be provided to sort the books.
/// Defaults to [CanonicalBookSorter].
Future<Bible> loadBibleFromDirectory(String directoryPath, {BookSorter sorter = const CanonicalBookSorter()}) {
  final parser = UsxParser();
  print('Loading Bible from directory: $directoryPath');
  return parser.parse(directoryPath, sorter: sorter);
}

Future<Bible> loadBibleFromSqlite(String filePath) {
  final parser = SqliteParser();
  return parser.parse(filePath);
}