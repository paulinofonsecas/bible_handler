import '../models.dart';

class SearchResults {
  final String query;
  final int totalResults;
  final List<SearchResult> results;

  SearchResults({
    required this.query,
    required this.totalResults,
    required this.results,
  });
}
