import '_bip39_english_words.dart';

/// قائمة كلمات BIP39. المصدر الرسمي مضمّن كثابت Dart ليعمل في الويب بلا أصول.
class WordList {
  WordList._(this._words)
      : _index = {
          for (var i = 0; i < _words.length; i++) _words[i]: i,
        };

  factory WordList.english() => WordList._(bip39EnglishWords);

  final List<String> _words;
  final Map<String, int> _index;

  List<String> get words => List.unmodifiable(_words);

  int indexOf(String word) {
    final i = _index[word];
    if (i == null) throw ArgumentError('كلمة خارج قائمة BIP39: $word');
    return i;
  }

  String wordAt(int index) => _words[index];
}
