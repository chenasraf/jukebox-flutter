typedef Compare<T> = int Function(T a, T b);

/// A to Z, ignoring case; names differing only in case keep a fixed order.
int compareText(String a, String b) {
  final folded = a.toLowerCase().compareTo(b.toLowerCase());
  return folded != 0 ? folded : a.compareTo(b);
}

/// A to Z by the text [of] gives; items without any (null or empty) go last.
Compare<T> byText<T>(String? Function(T item) of) => (a, b) {
  final x = of(a);
  final y = of(b);
  final xKnown = x != null && x.isNotEmpty;
  final yKnown = y != null && y.isNotEmpty;
  if (!xKnown || !yKnown) return (xKnown ? 0 : 1) - (yKnown ? 0 : 1);
  return compareText(x, y);
};

/// Smallest first, or largest with [descending]; items without a number go
/// last either way.
Compare<T> byNumber<T>(num? Function(T item) of, {bool descending = false}) =>
    (a, b) {
      final x = of(a);
      final y = of(b);
      if (x == null || y == null) {
        return (x == null ? 1 : 0) - (y == null ? 1 : 0);
      }
      return descending ? y.compareTo(x) : x.compareTo(y);
    };

/// The first of [compares] that tells two items apart.
Compare<T> thenBy<T>(List<Compare<T>> compares) => (a, b) {
  for (final compare in compares) {
    final c = compare(a, b);
    if (c != 0) return c;
  }
  return 0;
};

/// [items] sorted by [compare]. List.sort isn't stable, and items that
/// compare equal must keep the order they came in rather than shuffle between
/// refreshes.
List<T> stableSorted<T>(Iterable<T> items, Compare<T> compare) {
  final list = items.toList();
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = compare(a.$2, b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}
