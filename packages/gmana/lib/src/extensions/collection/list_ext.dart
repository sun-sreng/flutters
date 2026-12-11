import 'dart:math' as math;

/// Index-safe access and immutable reordering helpers on [List].
extension ListX<T> on List<T> {
  /// Whether [index] addresses an existing element.
  bool isValidIndex(int index) => index >= 0 && index < length;

  /// The element at [index], or `null` when out of range (negative included).
  ///
  /// Unlike `dart:core`'s `elementAtOrNull`, a negative index returns `null`
  /// instead of throwing.
  T? getOrNull(int index) => isValidIndex(index) ? this[index] : null;

  /// The element at [index], or the result of [defaultValue] when out of range.
  T getOrElse(int index, T Function(int index) defaultValue) =>
      isValidIndex(index) ? this[index] : defaultValue(index);

  /// Swaps the elements at [first] and [second] in place.
  void swap(int first, int second) {
    _checkIndex(first, 'first');
    _checkIndex(second, 'second');
    final temp = this[first];
    this[first] = this[second];
    this[second] = temp;
  }

  /// A copy with the elements at [first] and [second] swapped.
  List<T> swapped(int first, int second) => toList()..swap(first, second);

  /// A copy with the element at [from] relocated to index [to].
  ///
  /// ```dart
  /// ['a', 'b', 'c'].moved(0, 2); // ['b', 'c', 'a']
  /// ```
  List<T> moved(int from, int to) {
    _checkIndex(from, 'from');
    _checkIndex(to, 'to');
    final result = toList();
    result.insert(to, result.removeAt(from));
    return result;
  }

  /// A copy rotated left by [positions] (negative rotates right).
  ///
  /// ```dart
  /// [1, 2, 3, 4].rotated(1);  // [2, 3, 4, 1]
  /// [1, 2, 3, 4].rotated(-1); // [4, 1, 2, 3]
  /// ```
  List<T> rotated(int positions) {
    if (isEmpty) return <T>[];
    final offset = positions % length;
    if (offset == 0) return toList();
    return [...sublist(offset), ...sublist(0, offset)];
  }

  /// A copy where every element satisfying [test] is passed through [replace].
  List<T> replaceWhere(
    bool Function(T element) test,
    T Function(T element) replace,
  ) => [for (final element in this) test(element) ? replace(element) : element];

  /// A shuffled copy, leaving this list untouched.
  List<T> get shuffled => toList()..shuffle(_sharedRandom);

  /// A copy with duplicates removed, preserving first-seen order.
  List<T> get distinct => toSet().toList();

  /// The last [n] elements, or all of them when the list is shorter.
  List<T> takeLast(int n) {
    _checkNonNegative(n, 'n');
    return n >= length ? toList() : sublist(length - n);
  }

  /// All but the last [n] elements.
  List<T> dropLast(int n) {
    _checkNonNegative(n, 'n');
    return n >= length ? <T>[] : sublist(0, length - n);
  }

  void _checkIndex(int index, String name) {
    if (!isValidIndex(index)) {
      throw RangeError.index(index, this, name);
    }
  }
}

/// Safe defaults for nullable [List] references.
extension ListNullableX<T> on List<T>? {
  /// Whether this list is null or empty.
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Whether this list is non-null and not empty.
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  /// Returns this list, or an empty list if null.
  List<T> get orEmpty => this ?? <T>[];
}

final math.Random _sharedRandom = math.Random();

void _checkNonNegative(int value, String name) {
  if (value < 0) {
    throw ArgumentError.value(value, name, 'must not be negative');
  }
}
