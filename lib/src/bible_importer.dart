import 'models.dart';
import 'usx_parser.dart';

/// A top-level function to load a Bible version from a directory.
///
/// This function encapsulates the parsing logic and provides a simple
/// entry point for loading a Bible.
///
/// [directoryPath] is the root directory of the Bible version,
/// containing metadata.xml and the release/USX_1 folder.
Future<Bible> loadBibleFromDirectory(String directoryPath) {
  final parser = UsxParser();
  return parser.parse(directoryPath);
}
