import 'dart:math' as math;

import '../core/utils/days.dart';
import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/committee_repository.dart';
import '../data/repositories/ledger_repository.dart';
import '../services/reminders.dart';

export '../core/utils/days.dart';

/// Amounts closer than this are the same amount.
const _cent = 0.005;

/// The collection day of [round] (from 1): the start day, then a week, a
/// calendar month or N days apart. A month keeps the start's day, or the
/// last day of a shorter month.
DateTime collectionDay(Committee c, int round) => switch (c.every) {
  CommitteeEvery.weekly => dayAfter(c.startOn, 7 * (round - 1)),
  CommitteeEvery.monthly => addMonths(dayOf(c.startOn), round - 1),
  CommitteeEvery.days => dayAfter(c.startOn, math.max(1, c.everyDays) * (round - 1)),
};

/// One share of [pool], each with the same chance.
CommitteeShare pickShare(List<CommitteeShare> pool, math.Random random) => pool[random.nextInt(pool.length)];

/// What a member has paid for one round.
enum PayState {
  paid('Paid'),
  part('Part paid'),
  unpaid('Not paid');

  final String label;
  const PayState(this.label);
}

/// Where a round stands.
enum RoundState { done, current, toCome }

/// A person in the committee with their shares, in the order they joined.
class CommitteeMember {
  final Person person;
  final List<CommitteeShare> shares;

  /// Their place among the members, for a colour of their own.
  final int index;

  const CommitteeMember(this.person, this.shares, this.index);

  String get id => person.id;
}

/// One round: its day, who takes the pot and what came in.
class CommitteeRound {
  final int number;
  final DateTime day;
  final CommitteeShare? taker;
  final CommitteePayout? payout;
  final double collected;

  /// What is still to come in, share by share.
  final double missing;

  /// The shares that have paid all they owe this round.
  final int paidShares;
  final RoundState state;

  /// The wheel's last result for this round, when it was drawn.
  final CommitteeDraw? draw;

  /// The round was drawn more than once.
  final bool redrawn;

  const CommitteeRound({
    required this.number,
    required this.day,
    required this.taker,
    required this.payout,
    required this.collected,
    required this.missing,
    required this.paidShares,
    required this.state,
    this.draw,
    this.redrawn = false,
  });

  bool get paidOut => payout != null;
  bool get allPaid => missing < _cent;

  /// Everyone has paid and the pot was handed over.
  bool get complete => allPaid && paidOut;
}

/// A committee with its members, rounds and money, all worked out.
class CommitteeBook {
  final Committee? committee;
  final List<CommitteeShare> shares;
  final List<CommitteeMember> members;

  /// Oldest first.
  final List<CommitteeDraw> draws;

  /// Oldest first.
  final List<CommitteePayment> payments;
  final List<CommitteeRound> rounds;

  /// The start of today, when this was worked out.
  final DateTime today;

  final Map<String, CommitteeShare> _share;
  final Map<String, CommitteeMember> _memberOf;
  final Map<String, int> _takes;
  final Map<(String, int), double> _paid;

  const CommitteeBook._(
    this.committee,
    this.shares,
    this.members,
    this.draws,
    this.payments,
    this.rounds,
    this.today,
    this._share,
    this._memberOf,
    this._takes,
    this._paid,
  );

  static final empty = CommitteeBook.of(committee: null, people: const [], shares: const []);

  /// [draws] and [payments] oldest first. Shares whose person is gone are
  /// left out, with what they paid.
  factory CommitteeBook.of({
    required Committee? committee,
    required List<Person> people,
    required List<CommitteeShare> shares,
    List<CommitteeDraw> draws = const [],
    List<CommitteePayment> payments = const [],
    List<CommitteePayout> payouts = const [],
    DateTime? now,
  }) {
    final today = dayOf(now ?? DateTime.now());
    final person = {for (final p in people) p.id: p};
    final kept = [
      for (final s in shares)
        if (person.containsKey(s.personId)) s,
    ];
    final share = {for (final s in kept) s.id: s};
    final n = kept.length;

    final memberShares = <String, List<CommitteeShare>>{};
    for (final s in kept) {
      (memberShares[s.personId] ??= []).add(s);
    }
    final members = [
      for (final (i, MapEntry(key: id, value: list)) in memberShares.entries.indexed)
        CommitteeMember(person[id]!, list, i),
    ];
    final memberOf = {
      for (final m in members)
        for (final s in m.shares) s.id: m,
    };

    // A round paid out is fixed. Each later round goes to the share placed
    // in it; if two devices placed two shares there, the later change wins
    // and the other waits to be placed again.
    final payoutOf = <int, CommitteePayout>{};
    for (final p in payouts) {
      if (p.round < 1 || p.round > n || !share.containsKey(p.shareId)) continue;
      final had = payoutOf[p.round];
      if (had == null || p.updatedAt.isAfter(had.updatedAt)) payoutOf[p.round] = p;
    }
    final taker = <int, CommitteeShare>{};
    final used = <String>{};
    for (final MapEntry(key: r, value: p) in payoutOf.entries) {
      if (used.add(p.shareId)) taker[r] = share[p.shareId]!;
    }
    final placed = [
      for (final s in kept)
        if (s.position != null && s.position! >= 1 && s.position! <= n && !used.contains(s.id)) s,
    ]..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    for (final s in placed) {
      if (taker.containsKey(s.position)) continue;
      taker[s.position!] = s;
      used.add(s.id);
    }
    // When one share is left, it takes the last round with no spin.
    final free = [
      for (var r = 1; r <= n; r++)
        if (!taker.containsKey(r)) r,
    ];
    final left = [
      for (final s in kept)
        if (!used.contains(s.id)) s,
    ];
    if (free.length == 1 && left.length == 1) taker[free.single] = left.single;
    final takes = {for (final MapEntry(key: r, value: s) in taker.entries) s.id: r};

    final paid = <(String, int), double>{};
    for (final p in payments) {
      if (!share.containsKey(p.shareId)) continue;
      paid[(p.shareId, p.round)] = (paid[(p.shareId, p.round)] ?? 0) + p.amount;
    }

    final amount = committee?.amount ?? 0;
    int? current;
    for (var r = 1; r <= n; r++) {
      if (!payoutOf.containsKey(r)) {
        current = r;
        break;
      }
    }
    final rounds = <CommitteeRound>[];
    for (var r = 1; r <= n && committee != null; r++) {
      var collected = 0.0, missing = 0.0, full = 0;
      for (final s in kept) {
        final got = paid[(s.id, r)] ?? 0;
        collected += got;
        final short = math.max(0.0, amount - got);
        if (short < _cent) {
          full++;
        } else {
          missing += short;
        }
      }
      final t = taker[r];
      final roundDraws = [
        for (final d in draws)
          if (d.round == r) d,
      ];
      final last = roundDraws.lastOrNull;
      rounds.add(
        CommitteeRound(
          number: r,
          day: collectionDay(committee, r),
          taker: t,
          payout: payoutOf[r],
          collected: collected,
          missing: missing,
          paidShares: full,
          state: payoutOf.containsKey(r) ? RoundState.done : (r == current ? RoundState.current : RoundState.toCome),
          draw: last != null && last.shareId == t?.id ? last : null,
          redrawn: roundDraws.length > 1 || roundDraws.any((d) => d.redraw),
        ),
      );
    }
    return CommitteeBook._(committee, kept, members, draws, payments, rounds, today, share, memberOf, takes, paid);
  }

  bool get setUp => committee != null;
  double get amount => committee?.amount ?? 0;
  int get roundCount => rounds.length;

  /// What every round brings in when all have paid.
  double get pot => amount * shares.length;

  /// The first round not paid out yet; null once finished.
  CommitteeRound? get current => rounds.where((r) => r.state == RoundState.current).firstOrNull;

  /// Every share has taken the pot once.
  bool get finished => rounds.isNotEmpty && rounds.every((r) => r.paidOut);

  /// The day of the last payout, once finished.
  DateTime? get finishedOn =>
      finished ? rounds.map((r) => r.payout!.occurredAt).reduce((a, b) => a.isAfter(b) ? a : b) : null;

  /// Money has come in or gone out, so members and the amount stay as they are.
  bool get started => payments.isNotEmpty || rounds.any((r) => r.paidOut);

  double get collected => payments.fold(0.0, (t, p) => _share.containsKey(p.shareId) ? t + p.amount : t);
  double get paidOut => rounds.fold(0.0, (t, r) => t + (r.payout?.amount ?? 0));
  int get roundsDone => rounds.where((r) => r.paidOut).length;

  CommitteeRound round(int number) => rounds[number - 1];
  CommitteeShare? share(String id) => _share[id];
  CommitteeMember? memberOf(CommitteeShare share) => _memberOf[share.id];
  CommitteeMember? member(String personId) => members.where((m) => m.id == personId).firstOrNull;

  /// The round [share] takes the pot in, when set.
  int? takes(CommitteeShare share) => _takes[share.id];

  bool tookPot(CommitteeShare share) {
    final r = _takes[share.id];
    return r != null && rounds[r - 1].paidOut;
  }

  /// The shares the wheel can pick for [round]: those that have not taken
  /// the pot and are not set for an earlier round.
  List<CommitteeShare> pool(int round) => [
    for (final s in shares)
      if (!tookPot(s) && (_takes[s.id] == null || _takes[s.id]! >= round)) s,
  ];

  /// The wheel can be spun for [round]: it is not paid out and more than
  /// one share could take it.
  bool canDraw(int round) => committee!.orderBy.draws && !rounds[round - 1].paidOut && pool(round).length > 1;

  double paidBy(CommitteeShare share, int round) => _paid[(share.id, round)] ?? 0;

  /// What [m] owes each round: the amount for each of their shares.
  double owes(CommitteeMember m) => amount * m.shares.length;

  double paidIn(CommitteeMember m, int round) => m.shares.fold(0.0, (t, s) => t + paidBy(s, round));

  /// Still to pay for [round], share by share, so one share paid twice
  /// does not hide another not paid.
  double missingIn(CommitteeMember m, int round) =>
      m.shares.fold(0.0, (t, s) => t + math.max(0.0, amount - paidBy(s, round)));

  PayState stateIn(CommitteeMember m, int round) {
    if (missingIn(m, round) < _cent) return PayState.paid;
    return paidIn(m, round) >= _cent ? PayState.part : PayState.unpaid;
  }

  /// Not all paid after the collection day.
  bool lateIn(CommitteeMember m, int round) => missingIn(m, round) >= _cent && today.isAfter(rounds[round - 1].day);

  /// Everything [m] still owes for rounds whose day has passed.
  double lateBy(CommitteeMember m) => [
    for (final r in rounds)
      if (today.isAfter(r.day)) missingIn(m, r.number),
  ].fold(0.0, (t, v) => t + v);

  double totalPaid(CommitteeMember m) => [for (final r in rounds) paidIn(m, r.number)].fold(0.0, (t, v) => t + v);

  /// The rounds [m] has not paid all of yet.
  int roundsLeft(CommitteeMember m) => rounds.where((r) => missingIn(m, r.number) >= _cent).length;

  /// The rounds [m]'s shares take the pot in, in order.
  List<int> takesIn(CommitteeMember m) => [for (final s in m.shares) ?_takes[s.id]]..sort();

  int takenBy(CommitteeMember m) => m.shares.where(tookPot).length;

  /// The members who have not paid all of [round].
  List<CommitteeMember> unpaidIn(int round) => [
    for (final m in members)
      if (missingIn(m, round) >= _cent) m,
  ];

  /// [amount] from [m] for [round], spread over their shares: each share's
  /// shortfall in turn, and anything over on the last.
  List<(CommitteeShare, double)> split(CommitteeMember m, int round, double amount) {
    final parts = <(CommitteeShare, double)>[];
    var left = amount;
    for (final s in m.shares) {
      if (left < _cent) break;
      final put = math.min(left, math.max(0.0, this.amount - paidBy(s, round)));
      if (put >= _cent) {
        parts.add((s, put));
        left -= put;
      }
    }
    if (left >= _cent) {
      final last = parts.isEmpty ? m.shares.last : parts.last.$1;
      final had = parts.isEmpty ? 0.0 : parts.removeLast().$2;
      parts.add((last, had + left));
    }
    return parts;
  }

  /// The payments of [round], oldest first.
  List<CommitteePayment> paymentsIn(int round) => [
    for (final p in payments)
      if (p.round == round && _share.containsKey(p.shareId)) p,
  ];
}

/// "Round 3", with the day.
String roundTitle(CommitteeRound r) => 'Round ${r.number}';

/// The text of a reminder to me about [r], [days] before its day
/// (negative: after it).
String roundReminderText(CommitteeBook book, CommitteeRound r, int days) {
  final unpaid = book.unpaidIn(r.number);
  final who = unpaid.length <= 3
      ? unpaid.map((m) => m.person.name).join(', ')
      : '${unpaid.take(2).map((m) => m.person.name).join(', ')} and ${unpaid.length - 2} more';
  final missing = Fmt.money(r.missing);
  if (days > 1) return 'Round ${r.number} is collected on ${Fmt.dayShort(r.day)}. $missing to come in.';
  if (days == 1) return 'Round ${r.number} is collected tomorrow. $missing to come in.';
  if (days == 0) return 'Round ${r.number} is collected today. Not paid yet: $who ($missing).';
  final late = -days == 1 ? '1 day' : '${-days} days';
  return 'Round ${r.number} was due $late ago. Not paid yet: $who ($missing).';
}

/// What to send a member who has not paid all of [round].
String memberReminderText(CommitteeBook book, CommitteeMember m, int round, String committee) {
  final r = book.round(round);
  final missing = book.missingIn(m, round);
  final part = book.paidIn(m, round) >= _cent;
  final what = part
      ? '${Fmt.money(missing)} is still to pay for round $round'
      : 'your payment of ${Fmt.money(missing)} for round $round';
  final when = book.today.isAfter(r.day) ? 'was due on' : (part ? 'due on' : 'is due on');
  return 'Hi ${m.person.name}, a reminder from $committee: $what $when ${Fmt.day(r.day)}. Thank you.';
}

/// What to tell the member who takes the pot of [round].
String turnText(CommitteeBook book, CommitteeMember m, int round, String committee) =>
    'Hi ${m.person.name}, good news from $committee: round $round is your turn. '
    'You take the pot of ${Fmt.money(book.pot)} on ${Fmt.day(book.round(round).day)}.';

/// Who won [round], to send to the group.
String resultText(CommitteeBook book, int round, String committee) {
  final r = book.round(round);
  final m = r.taker == null ? null : book.memberOf(r.taker!);
  return '$committee, round $round of ${book.roundCount}: ${m?.person.name ?? 'no one yet'} takes the pot of '
      '${Fmt.money(book.pot)} on ${Fmt.day(r.day)}.';
}

/// The Committee's due items: each round not all paid whose day has come,
/// and the next one coming. They stop once everyone has paid.
Future<List<DueItem>> committeeDue(LedgerRepository repo) async {
  final accounts = {
    for (final a in await repo.accounts())
      if (a.type == AccountType.committee && a.canEdit) a.id: a.name,
  };
  if (accounts.isEmpty) return const [];
  final c = CommitteeRepository(repo);
  final committees = [
    for (final x in await c.committees())
      if (accounts.containsKey(x.accountId)) x,
  ];
  if (committees.isEmpty) return const [];
  final people = await repo.people();
  final shares = await c.shares();
  final payments = await c.payments();
  final payouts = await c.payouts();
  final items = <DueItem>[];
  for (final x in committees) {
    final id = x.accountId;
    final book = CommitteeBook.of(
      committee: x,
      people: [
        for (final p in people)
          if (p.accountId == id) p,
      ],
      shares: [
        for (final s in shares)
          if (s.accountId == id) s,
      ],
      payments: [
        for (final p in payments)
          if (p.accountId == id) p,
      ],
      payouts: [
        for (final p in payouts)
          if (p.accountId == id) p,
      ],
    );
    var next = false;
    for (final r in book.rounds) {
      if (r.allPaid) continue;
      final coming = r.day.isAfter(book.today);
      if (coming && next) break;
      next = next || coming;
      items.add(
        DueItem(
          key: 'committee:$id:${r.number}',
          due: r.day,
          title: accounts[id]!,
          say: (days) => roundReminderText(book, r, days),
        ),
      );
    }
  }
  return items;
}
