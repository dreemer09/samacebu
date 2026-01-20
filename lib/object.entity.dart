import 'package:objectbox/objectbox.dart';

@Entity()
class Cebuano {
  @Id()
  int id = 0;

  int falsiID;
  bool favorite;

  String word;
  String vLocation;

  String? phonetics;
  String? definition;
  String? wordclass;

  List<int> translation = <int>[];
  List<int> synonyms;
  List<int> antonyms = <int>[];
  List<({String cebu, String sama})> sentence =
      <({String cebu, String sama})>[];

  Cebuano({
    this.id = 0,
    required this.falsiID,
    required this.word,
    required this.vLocation,
    required this.translation,
    this.favorite = false,
    this.synonyms = const [],
    this.antonyms = const [],
    this.sentence = const [],
    this.phonetics,
    this.definition,
    this.wordclass,
  });
}

@Entity()
class Sinama {
  @Id()
  int id = 0;

  int falsiID;
  bool favorite;

  String word;
  String vLocation;

  String? phonetics;
  String? definition;
  String? wordclass;

  List<int> translation = <int>[];
  List<int> synonyms;
  List<int> antonyms = <int>[];
  List<({String cebu, String sama})> sentence =
      <({String cebu, String sama})>[];

  Sinama({
    this.id = 0,
    required this.falsiID,
    required this.word,
    required this.vLocation,
    required this.translation,
    this.favorite = false,
    this.synonyms = const [],
    this.antonyms = const [],
    this.sentence = const [],
    this.phonetics,
    this.definition,
    this.wordclass,
  });
}

@Entity()
class History {
  @Id()
  int id = 0;

  int falsiID;

  List<int> cebuWords = List.filled(50, 0);
  List<int> samaWords = List.filled(50, 0);

  History({this.id = 0, required this.falsiID});
}

@Entity()
class Settings {
  @Id()
  int id = 0;
  int falsiID;
  bool entryInit;

  Settings({this.id = 0, required this.falsiID, this.entryInit = false});
}
