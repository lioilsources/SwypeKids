/// Rules of one swype, shared by the keyboard, the game screen and the robot
/// that plays every lesson (`test/lesson_robot_test.dart`).
library;

/// Does the finger on key [letter] add it to [path]? Resting on a key, or
/// leaving it and coming straight back, never repeats the letter.
bool swypeAdds(List<String> path, String letter) =>
    path.isEmpty || path.last != letter;

/// Letters the swype [path] writes in a round for [target].
///
/// A finger cannot swipe the same key twice in a row, so one pass over P
/// writes both letters of MAPPA. Only letters [target] has doubled at that
/// very place are repeated; everything else stays as swiped.
List<String> swypeLetters(List<String> path, String target) {
  final out = <String>[];
  for (final letter in path) {
    final matches = out.length < target.length && target[out.length] == letter;
    out.add(letter);
    while (
        matches && out.length < target.length && target[out.length] == letter) {
      out.add(letter);
    }
  }
  return out;
}

/// Is the swype [path] the word [target]?
bool swypeMatches(List<String> path, String target) =>
    swypeLetters(path, target).join() == target;
