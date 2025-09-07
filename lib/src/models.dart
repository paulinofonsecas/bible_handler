// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class Bible {
  final String name;
  final String abbreviation;
  final List<Book> books;

  Bible({required this.name, required this.abbreviation, required this.books});

  // Map<String, dynamic> toJson() => {
  //       'name': name,
  //       'abbreviation': abbreviation,
  //       'books': books.map((b) => b.toJson()).toList(),
  //     };

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'abbreviation': abbreviation,
      'books': books.map((x) => x.toMap()).toList(),
    };
  }

  factory Bible.fromMap(Map<String, dynamic> map) {
    return Bible(
      name: map['name'] as String,
      abbreviation: map['abbreviation'] as String,
      books: List<Book>.from(
        (map['books'] as List<int>).map<Book>(
          (x) => Book.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory Bible.fromJson(String source) =>
      Bible.fromMap(json.decode(source) as Map<String, dynamic>);
}

class SimpleBook {
  final String id;
  final String name;

  SimpleBook({required this.id, required this.name});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, 'name': name};
  }

  factory SimpleBook.fromMap(Map<String, dynamic> map) {
    return SimpleBook(id: map['id'] as String, name: map['name'] as String);
  }

  String toJson() => json.encode(toMap());

  factory SimpleBook.fromJson(String source) =>
      SimpleBook.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Book {
  final String id;
  final String name;
  final List<Chapter> chapters;

  Book({required this.id, required this.name, required this.chapters});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'chapters': chapters.map((x) => x.toMap()).toList(),
    };
  }

  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      id: map['id'] as String,
      name: map['name'] as String,
      chapters: List<Chapter>.from(
        (map['chapters'] as List<int>).map<Chapter>(
          (x) => Chapter.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory Book.fromJson(String source) =>
      Book.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Chapter {
  final int number;
  final List<Verse> verses;

  Chapter({required this.number, required this.verses});

  // Map<String, dynamic> toJson() => {
  //       'number': number,
  //       'verses': verses.map((v) => v.toJson()).toList(),
  //     };

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'number': number,
      'verses': verses.map((x) => x.toMap()).toList(),
    };
  }

  factory Chapter.fromMap(Map<String, dynamic> map) {
    return Chapter(
      number: map['number'] as int,
      verses: List<Verse>.from(
        (map['verses'] as List<dynamic>).map<Verse>(
          (x) => Verse.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory Chapter.fromJson(String source) =>
      Chapter.fromMap(json.decode(source) as Map<String, dynamic>);
}

class Verse {
  final int number;
  final String text;

  Verse({required this.number, required this.text});

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'number': number, 'text': text};
  }

  factory Verse.fromMap(Map<String, dynamic> map) {
    return Verse(number: map['number'] as int, text: map['text'] as String);
  }

  String toJson() => json.encode(toMap());

  factory Verse.fromJson(String source) =>
      Verse.fromMap(json.decode(source) as Map<String, dynamic>);
}
