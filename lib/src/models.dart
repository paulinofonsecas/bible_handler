class Bible {
  final String name;
  final String abbreviation;
  final List<Book> books;

  Bible({required this.name, required this.abbreviation, required this.books});

  Map<String, dynamic> toJson() => {
        'name': name,
        'abbreviation': abbreviation,
        'books': books.map((b) => b.toJson()).toList(),
      };
}

class Book {
  final String id;
  final String name;
  final List<Chapter> chapters;

  Book({required this.id, required this.name, required this.chapters});

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'chapters': chapters.map((c) => c.toJson()).toList(),
      };
}

class Chapter {
  final int number;
  final List<Verse> verses;

  Chapter({required this.number, required this.verses});

  Map<String, dynamic> toJson() => {
        'number': number,
        'verses': verses.map((v) => v.toJson()).toList(),
      };
}

class Verse {
  final int number;
  final String text;

  Verse({required this.number, required this.text});

  Map<String, dynamic> toJson() => {
        'number': number,
        'text': text,
      };
}