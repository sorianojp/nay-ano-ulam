/// True when the family turned on English in Settings.
bool isEnglish = false;

/// Every text of the app, in both languages.
String tr(String filipino, String english) => isEnglish ? english : filipino;

/// Such as "1 day" or "7 days". Filipino needs no such thing.
String amount(int number, String one, String many) =>
    '$number ${number == 1 ? one : many}';

/// For texts made while the app itself may still be in the other language.
T inLanguage<T>({required bool english, required T Function() build}) {
  final before = isEnglish;
  isEnglish = english;
  try {
    return build();
  } finally {
    isEnglish = before;
  }
}
