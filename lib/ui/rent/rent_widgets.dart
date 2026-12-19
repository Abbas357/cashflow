import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../state/rent.dart';
import '../shop/shop_widgets.dart' show warnColor;

export '../shop/shop_widgets.dart' show moneyStyle, tint, warnColor;

const collectIcon = Icons.south_west_rounded;
const addTenantIcon = Icons.person_add_alt_1_rounded;

/// Collect rent as money in, Add tenant in the brand green.
({Color collect, Color add}) rentColors(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return (collect: context.cash.inButton, add: dark ? const Color(0xFF0E8A50) : AppTheme.brandColor);
}

/// Red when overdue, amber when part paid, green when paid, grey when not
/// paid yet or settled.
Color dueStatusColor(BuildContext context, DueStatus? status) {
  final c = context.cash;
  return switch (status) {
    DueStatus.overdue => c.outText,
    DueStatus.partPaid => warnColor(context),
    DueStatus.paid => c.inText,
    DueStatus.notStarted => Theme.of(context).colorScheme.primary,
    DueStatus.notPaid || DueStatus.settled || null => c.muted,
  };
}

IconData dueStatusIcon(DueStatus? status) => switch (status) {
  DueStatus.overdue => Icons.error_outline_rounded,
  DueStatus.partPaid => Icons.timelapse_rounded,
  DueStatus.paid => Icons.check_circle_outline_rounded,
  DueStatus.notPaid => Icons.radio_button_unchecked_rounded,
  DueStatus.notStarted => Icons.event_outlined,
  DueStatus.settled => Icons.done_all_rounded,
  null => Icons.meeting_room_outlined,
};

/// Where a tenant stands this month in a word or two: "Paid", "Overdue by
/// 4 days", "Moves in 5 Jan"; "Empty" with no tenant.
String rentStatusLabel(TenancyState? t) {
  if (t == null) return 'Empty';
  if (t.dues.status == DueStatus.notStarted) return 'Moves in ${dayMonth(t.tenancy.startOn)}';
  return t.dues.statusLabel;
}

/// "5 Jan".
String dayMonth(DateTime d) => DateFormat('d MMM').format(d);

/// "Paid", "Overdue by 4 days", "Empty": a small pill in the status colour.
class RentStatusPill extends StatelessWidget {
  final TenancyState? tenancy;

  const RentStatusPill(this.tenancy, {super.key});

  @override
  Widget build(BuildContext context) {
    final status = tenancy?.dues.status;
    final color = dueStatusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(dueStatusIcon(status), size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              rentStatusLabel(tenancy),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// A picture for a unit from its name: a shop, a flat, an office or a
/// house.
IconData unitIcon(String name) {
  final n = name.toLowerCase();
  if (RegExp(r'shop|store|stall|dukan|market').hasMatch(n)) return Icons.storefront_outlined;
  if (RegExp(r'flat|apartment|floor|portion|room').hasMatch(n)) return Icons.apartment_rounded;
  if (RegExp(r'office|plaza|warehouse|godown|plot').hasMatch(n)) return Icons.business_rounded;
  return Icons.home_outlined;
}

/// A unit's picture on a tile in its tenant's status colour; grey when
/// empty.
class UnitBadge extends StatelessWidget {
  final RentUnit unit;
  final TenancyState? tenancy;
  final double size;

  const UnitBadge(this.unit, this.tenancy, {super.key, this.size = 42});

  @override
  Widget build(BuildContext context) {
    final status = tenancy?.dues.status;
    final color = status == null || status == DueStatus.notPaid || status == DueStatus.settled
        ? (tenancy == null ? context.cash.muted : Theme.of(context).colorScheme.primary)
        : dueStatusColor(context, status);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: tenancy == null ? 0.12 : 0.14),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(unitIcon(unit.name), size: size * 0.52, color: color),
    );
  }
}

/// "the 10th", "the last day".
String dueDayText(int day) {
  if (day >= 31) return 'the last day';
  final tail = (day % 100 >= 11 && day % 100 <= 13)
      ? 'th'
      : switch (day % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return 'the $day$tail';
}
