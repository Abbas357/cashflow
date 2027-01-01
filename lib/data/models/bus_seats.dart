import 'dart:convert';

import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';

enum SeatStand {
  twoTwo([0, 1, 3, 4]),
  twoOne([0, 1, 3]),
  oneOne([0, 2]),
  van([0, 1, 3]);

  /// The places of a full row; the one left out is the aisle.
  final List<int> cols;

  const SeatStand(this.cols);

  int get width => cols.last + 1;

  int get aisle => [for (var c = 0; c < width; c++) c].firstWhere((c) => !cols.contains(c));

  static SeatStand parse(Object? v) => values.where((s) => s.name == v).firstOrNull ?? twoTwo;
}

enum SeatStyle {
  standard,
  executive,
  sleeper;

  static SeatStyle parse(Object? v) => values.where((s) => s.name == v).firstOrNull ?? standard;
}

enum BusSide {
  left,
  right;

  static BusSide parse(Object? v, BusSide or) => values.where((s) => s.name == v).firstOrNull ?? or;
}

enum SeatNaming {
  numbers,
  letters;

  static SeatNaming parse(Object? v) => values.where((s) => s.name == v).firstOrNull ?? numbers;
}

// Extensions, as that of BusRoad.
extension SeatStandText on SeatStand {
  String get label => switch (this) {
    SeatStand.twoTwo => busWords.standTwoTwo,
    SeatStand.twoOne => busWords.standTwoOne,
    SeatStand.oneOne => busWords.standOneOne,
    SeatStand.van => busWords.standVan,
  };
}

extension SeatStyleText on SeatStyle {
  String get label => switch (this) {
    SeatStyle.standard => busWords.styleStandard,
    SeatStyle.executive => busWords.styleExecutive,
    SeatStyle.sleeper => busWords.styleSleeper,
  };
}

extension BusSideText on BusSide {
  String get label => this == BusSide.left ? busWords.sideLeft : busWords.sideRight;
}

extension SeatNamingText on SeatNaming {
  String get label => this == SeatNaming.numbers ? busWords.namingNumbers : busWords.namingLetters;
}

/// A seat and its place, counted from the front and from the left. Its name is what a ticket holds on to.
class BusSeat {
  final String name;

  /// 0 is the lower level, 1 the upper one of a sleeper.
  final int level;
  final int row;
  final int col;

  const BusSeat(this.name, this.level, this.row, this.col);

  bool at(int level, int row, int col) => this.level == level && this.row == row && this.col == col;
}

/// How the seats of a bus stand. A trip keeps its own copy, so a change to the bus never moves a seat that is sold.
class SeatPlan {
  static const most = 120;

  final SeatStand stand;
  final SeatStyle style;
  final BusSide driver;
  final BusSide door;
  final SeatNaming naming;

  /// From the front, left to right, the lower level first.
  final List<BusSeat> seats;

  const SeatPlan({
    this.stand = SeatStand.twoTwo,
    this.style = SeatStyle.standard,
    this.driver = BusSide.right,
    this.door = BusSide.left,
    this.naming = SeatNaming.numbers,
    this.seats = const [],
  });

  factory SeatPlan.make(
    int count, {
    SeatStand stand = SeatStand.twoTwo,
    SeatStyle style = SeatStyle.standard,
    BusSide driver = BusSide.right,
    BusSide door = BusSide.left,
    SeatNaming naming = SeatNaming.numbers,
  }) {
    final n = count.clamp(0, most);
    final lower = style == SeatStyle.sleeper ? (n + 1) ~/ 2 : n;
    final seats = [
      for (final (level, part) in [lower, n - lower].indexed)
        for (final (row, cols) in _rows(part, stand, driver, front: level == 0).indexed)
          for (final col in cols) BusSeat('', level, row, col),
    ];
    return SeatPlan(stand: stand, style: style, driver: driver, door: door, naming: naming, seats: seats).numbered();
  }

  static List<List<int>> _rows(int n, SeatStand stand, BusSide driver, {required bool front}) {
    final rows = <List<int>>[];
    var left = n;
    if (stand == SeatStand.van && front && left > 0) {
      // Beside the driver.
      final two = driver == BusSide.right ? [0, 1] : [stand.width - 2, stand.width - 1];
      rows.add(left == 1 ? [two[driver == BusSide.right ? 0 : 1]] : two);
      left -= rows.first.length;
    }
    final per = stand.cols.length;
    var full = left ~/ per;
    var rest = left % per;
    // One seat over goes in the aisle of the back row, which is how a back row of five comes about.
    if (rest == 1 && full > 0) {
      full--;
      rest = stand.width;
    }
    return [
      ...rows,
      for (var i = 0; i < full; i++) stand.cols,
      if (rest == stand.width) [for (var c = 0; c < stand.width; c++) c] else if (rest > 0) stand.cols.take(rest).toList(),
    ];
  }

  int get count => seats.length;

  int get levels => style == SeatStyle.sleeper ? 2 : 1;

  int rows(int level) => seats.where((s) => s.level == level).fold(0, (n, s) => s.row >= n ? s.row + 1 : n);

  BusSeat? seat(String name) => seats.where((s) => s.name == name).firstOrNull;

  BusSeat? at(int level, int row, int col) => seats.where((s) => s.at(level, row, col)).firstOrNull;

  /// Side by side with nothing between them: across the aisle is not beside.
  Iterable<BusSeat> beside(BusSeat s) => seats.where((o) => o.level == s.level && o.row == s.row && (o.col - s.col).abs() == 1);


  SeatPlan copyWith({SeatNaming? naming, BusSide? driver, BusSide? door, SeatStyle? style, List<BusSeat>? seats}) => SeatPlan(
    stand: stand,
    style: style ?? this.style,
    driver: driver ?? this.driver,
    door: door ?? this.door,
    naming: naming ?? this.naming,
    seats: _sorted(seats ?? this.seats),
  );

  static List<BusSeat> _sorted(List<BusSeat> seats) => [...seats]
    ..sort((a, b) {
      if (a.level != b.level) return a.level.compareTo(b.level);
      return a.row != b.row ? a.row.compareTo(b.row) : a.col.compareTo(b.col);
    });

  /// Every seat named again, from the front.
  SeatPlan numbered() {
    final out = <BusSeat>[];
    var line = 0, letter = 0;
    BusSeat? last;
    for (final s in _sorted(seats)) {
      if (last == null || last.level != s.level || last.row != s.row) {
        line++;
        letter = 0;
      }
      final name = naming == SeatNaming.numbers ? '${out.length + 1}' : '$line${String.fromCharCode(65 + letter++)}';
      out.add(BusSeat(name, s.level, s.row, s.col));
      last = s;
    }
    return copyWith(seats: out);
  }

  SeatPlan without(String name) => copyWith(seats: [for (final s in seats) if (s.name != name) s]);

  /// A seat put in takes the first name that is free, so no other seat is renamed by it.
  SeatPlan withSeat(int level, int row, int col) {
    if (at(level, row, col) != null) return this;
    return copyWith(seats: [...seats, BusSeat(_freeName(level, row), level, row, col)]);
  }

  String _freeName(int level, int row) {
    if (naming == SeatNaming.letters) {
      final mate = seats.where((s) => s.level == level && s.row == row).firstOrNull;
      final line = (mate == null ? null : RegExp(r'^\d+').stringMatch(mate.name)) ?? '${row + 1}';
      for (var i = 0; i < 26; i++) {
        final name = '$line${String.fromCharCode(65 + i)}';
        if (seat(name) == null) return name;
      }
    }
    var n = 1;
    while (seat('$n') != null) {
      n++;
    }
    return '$n';
  }

  SeatPlan renamed(String from, String to) =>
      copyWith(seats: [for (final s in seats) s.name == from ? BusSeat(to, s.level, s.row, s.col) : s]);

  String encode() => jsonEncode({
    'stand': stand.name,
    'style': style.name,
    'driver': driver.name,
    'door': door.name,
    'naming': naming.name,
    'seats': [for (final s in seats) [s.name, s.level, s.row, s.col]],
  });

  factory SeatPlan.decode(String? text) {
    if (text == null || text.isEmpty) return const SeatPlan();
    final Object? m;
    try {
      m = jsonDecode(text);
    } on FormatException {
      return const SeatPlan();
    }
    if (m is! Map) return const SeatPlan();
    return SeatPlan(
      stand: SeatStand.parse(m['stand']),
      style: SeatStyle.parse(m['style']),
      driver: BusSide.parse(m['driver'], BusSide.right),
      door: BusSide.parse(m['door'], BusSide.left),
      naming: SeatNaming.parse(m['naming']),
      seats: [
        for (final s in m['seats'] as List? ?? const [])
          if (s case [final Object name, final num level, final num row, final num col]) BusSeat('$name', level.toInt(), row.toInt(), col.toInt()),
      ],
    );
  }
}

extension SeatPlanText on SeatPlan {
  String placeOf(BusSeat s) {
    if (s.col == 0 || s.col == stand.width - 1) return busWords.placeWindow;
    return s.col == stand.aisle ? busWords.placeMiddle : busWords.placeAisle;
  }

  /// "10 rows of 4 and a back row of 5".
  String get rowsText {
    String of(int level) {
      final sizes = [
        for (var r = 0; r < rows(level); r++)
          if (seats.where((s) => s.level == level && s.row == r).length case final n when n > 0) n,
      ];
      if (sizes.isEmpty) return busWords.rowsNone;
      final parts = <String>[];
      for (var i = 0; i < sizes.length;) {
        var j = i;
        while (j < sizes.length && sizes[j] == sizes[i]) {
          j++;
        }
        final n = j - i;
        final last = j == sizes.length && i > 0 && n == 1;
        parts.add(last ? busWords.rowsBack(sizes[i]) : (n == 1 ? busWords.rowsOne(sizes[i]) : busWords.rowsMany(n, sizes[i])));
        i = j;
      }
      return parts.length == 1 ? parts.first : texts.listAnd(parts.take(parts.length - 1).join(texts.comma), parts.last);
    }

    return levels == 1 ? of(0) : busWords.rowsLevels(of(0), of(1));
  }
}
