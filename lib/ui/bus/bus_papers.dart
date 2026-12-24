import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../state/bus_controller.dart';
import '../../state/bus_paper.dart';
import '../navigation/app_menu.dart' show BrandMark;
import '../reports/paper_page.dart';
import '../reports/pdf_door.dart';
import '../widgets/common.dart';

const _ink = Color(0xFF16201B);
const _quiet = Color(0xFF5B6660);
const _line = Color(0xFFCBD5D0);

Color _head(BusPaperKind kind) => switch (kind) {
  BusPaperKind.ticket => AppTheme.brandColor,
  BusPaperKind.reservation => const Color(0xFFB45309),
  BusPaperKind.cancelled => const Color(0xFF57534E),
};

/// The ticket as it is given to the passenger.
Future<void> showBusTicket(BuildContext context, String ticketId) async {
  final c = context.read<BusController>();
  final t = c.book.ticket(ticketId) ?? await c.findTicket(ticketId);
  if (t == null || !context.mounted) return;
  final photo = await c.photo(t.trip.vehicleId);
  final logo = await _logo();
  if (!context.mounted) return;
  if (photo != null) await precacheImage(MemoryImage(photo), context, onError: (_, _) {});
  if (!context.mounted) return;
  final paper = BusTicketPaper.of(t, settings: c.setup.settings, company: c.company, photo: photo);
  await openPaper(
    context,
    Paper(
      title: paper.title,
      pages: [DrawnTicket(paper)],
      width: DrawnTicket.width,
      words: '${paper.text}${paper.bus.onBoard}',
      pdf: (size) => Pdf.busTicket(paper, logo: logo, roll: size == PaperSize.roll),
      message: paper.text,
      to: c.passenger(t),
    ),
  );
}

Future<void> showPassengerList(BuildContext context, TripState trip) async {
  final c = context.read<BusController>();
  final paper = PassengerListPaper.of(trip, settings: c.setup.settings, company: c.company);
  final logo = await _logo();
  if (!context.mounted) return;
  if (trip.passengers.isEmpty) {
    toast(context, 'No seat is booked yet.');
    return;
  }
  final pages = paper.pages;
  await openPaper(
    context,
    Paper(
      title: '${paper.title} ${paper.from} to ${paper.to} ${Fmt.dayShort(paper.leavesAt)}',
      pages: [for (final (i, rows) in pages.indexed) DrawnPassengers(paper, rows, page: i + 1, of: pages.length)],
      width: DrawnPassengers.size.width,
      words: paper.words,
      pdf: (_) => Pdf.busPassengers(paper, logo: logo),
      sizes: const [PaperSize.a4],
    ),
  );
}

Future<Uint8List> _logo() async => (await rootBundle.load(BrandMark.png)).buffer.asUint8List();

/// The dashes a ticket is torn along.
class _Tear extends StatelessWidget {
  const _Tear();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: CustomPaint(size: Size(double.infinity, 1), painter: _Dashes()),
  );
}

class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _line
      ..strokeWidth = 1.4;
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}

class DrawnTicket extends StatelessWidget {
  static const width = 380.0;

  final BusTicketPaper paper;

  const DrawnTicket(this.paper, {super.key});

  static const _small = TextStyle(fontSize: 12, color: _quiet, height: 1.35);
  static const _body = TextStyle(fontSize: 14, color: _ink, height: 1.3);
  static final _bold = _body.copyWith(fontWeight: FontWeight.w700);

  Widget _place(String name, String under, CrossAxisAlignment align) => Column(
    crossAxisAlignment: align,
    children: [
      Text(name, style: _bold.copyWith(fontSize: 21, height: 1.15), textAlign: align == CrossAxisAlignment.end ? TextAlign.end : null),
      if (under.isNotEmpty) Text(under, style: _small),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final p = paper;
    final tone = _head(p.kind);
    return DefaultTextStyle(
      style: _body,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: tone,
            padding: const EdgeInsets.fromLTRB(16, 11, 16, 11),
            child: Row(
              children: [
                const BrandMark(size: 30),
                const SizedBox(width: 9),
                const Expanded(
                  child: Text('Cash Flow', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(p.kind.label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                    Text(p.number, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(p.company, style: _bold.copyWith(fontSize: 19)),
                for (final l in p.companyLines) Text(l, style: _small),
                if (p.heldText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(p.heldText, style: _bold.copyWith(fontSize: 13, color: tone)),
                  ),
                const _Tear(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _place(p.from, Fmt.time(p.leavesAt), CrossAxisAlignment.start)),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 2, 8, 0),
                      child: Icon(Icons.arrow_forward_rounded, color: tone, size: 22),
                    ),
                    Expanded(
                      child: _place(p.to, p.arrivesAt == null ? '' : 'about ${Fmt.time(p.arrivesAt!)}', CrossAxisAlignment.end),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${Fmt.day(p.leavesAt)}, ${Fmt.time(p.leavesAt)}', style: _bold.copyWith(fontSize: 16, color: tone)),
                const _Tear(),
                Row(
                  children: [
                    if (p.photo case final photo?) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(
                          photo,
                          width: 112,
                          height: 70,
                          fit: BoxFit.cover,
                          gaplessPlayback: true,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [for (final (i, l) in p.busLines.indexed) Text(l, style: i == 0 ? _bold.copyWith(fontSize: 15) : _small)],
                      ),
                    ),
                  ],
                ),
                const _Tear(),
                for (final (i, s) in p.seats.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
                    child: Row(
                      children: [
                        Container(
                          constraints: const BoxConstraints(minWidth: 52),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: tone, width: 2),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Text(s.seat, style: _bold.copyWith(fontSize: 22, height: 1.1)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${s.from} to ${s.to}', style: _body),
                              if (s.name.isNotEmpty) Text(s.name, style: _small.copyWith(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(Fmt.money(s.fare), style: _bold),
                      ],
                    ),
                  ),
                const _Tear(),
                for (final (label, value) in p.passengerLines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 104, child: Text(label, style: _small.copyWith(height: 1.55))),
                        Expanded(child: Text(value, style: _bold)),
                      ],
                    ),
                  ),
                const _Tear(),
                for (final (label, value) in p.sumLines)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(child: Text(label, style: label == 'Total' || label == 'Balance' ? _bold : _body)),
                        Text(
                          Fmt.money(value),
                          style: label == 'Balance' && value >= 0.005
                              ? _bold.copyWith(fontSize: 17, color: const Color(0xFFC62828))
                              : (label == 'Total' || label == 'Balance' ? _bold.copyWith(fontSize: 16) : _body),
                        ),
                      ],
                    ),
                  ),
                const _Tear(),
                Row(
                  children: [
                    QrImageView(
                      data: p.number,
                      size: 92,
                      padding: EdgeInsets.zero,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Colors.black),
                      dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Colors.black),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.number, style: _bold.copyWith(fontSize: 15)),
                          if (p.footer.isNotEmpty) Text(p.footer, style: _body.copyWith(fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One A4 page of the passenger list.
class DrawnPassengers extends StatelessWidget {
  static const size = Size(794, 1123);
  static const _flex = [7, 24, 21, 17, 15, 15];

  final PassengerListPaper paper;
  final List<ListedSeat> rows;
  final int page;
  final int of;

  const DrawnPassengers(this.paper, this.rows, {super.key, required this.page, required this.of});

  Widget _cells(List<String> cells, TextStyle style, {bool head = false}) => Container(
    height: 31,
    decoration: BoxDecoration(
      color: head ? const Color(0xFFEAF4EF) : null,
      border: const Border(bottom: BorderSide(color: _line, width: 0.8)),
    ),
    child: Row(
      children: [
        for (final (i, text) in cells.indexed)
          Expanded(
            flex: _flex[i],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(text, style: head || i == 0 ? style.copyWith(fontWeight: FontWeight.w700) : style),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 14, color: _ink);
    const small = TextStyle(fontSize: 12, color: _quiet);
    final bold = body.copyWith(fontWeight: FontWeight.w700);
    return SizedBox(
      height: size.height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(45, 40, 45, 30),
        child: DefaultTextStyle(
          style: body,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const BrandMark(size: 38),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(paper.company, style: bold.copyWith(fontSize: 20), maxLines: 1, overflow: TextOverflow.ellipsis),
                        for (final l in paper.companyLines) Text(l, style: small, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(paper.title, style: bold.copyWith(fontSize: 18, color: AppTheme.brandColor)),
                      Text(paper.countText, style: small),
                    ],
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 2, thickness: 1.6, color: AppTheme.brandColor),
              ),
              for (final (label, value) in paper.facts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    children: [
                      SizedBox(width: 90, child: Text(label, style: small)),
                      Expanded(child: Text(value, style: bold, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              _cells(PassengerListPaper.columns, body, head: true),
              for (final s in rows) _cells([s.seat, s.name, s.card, s.phone, s.from, s.to], body),
              const Spacer(),
              Text('$page / $of', style: small, textAlign: TextAlign.end),
            ],
          ),
        ),
      ),
    );
  }
}
