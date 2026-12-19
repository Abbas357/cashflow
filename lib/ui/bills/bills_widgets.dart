import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/bills_controller.dart';
import '../../state/savings.dart' show ordinal, weekdayName;
import '../shop/shop_widgets.dart' show tint, warnColor;

export '../shop/shop_widgets.dart' show moneyStyle, tint, warnColor;

/// The kinds a bill can be, by the word saved for each: a picture, a name
/// and a colour.
const billCategories = <String, (IconData, String, int)>{
  'electricity': (Icons.bolt_rounded, 'Electricity', 0xFFCA8A04),
  'gas': (Icons.local_fire_department_outlined, 'Gas', 0xFFEA580C),
  'water': (Icons.water_drop_outlined, 'Water', 0xFF0891B2),
  'internet': (Icons.wifi_rounded, 'Internet', 0xFF2563EB),
  'phone': (Icons.smartphone_rounded, 'Phone', 0xFF7C3AED),
  'rent': (Icons.home_outlined, 'Rent', 0xFF0F766E),
  'streaming': (Icons.live_tv_rounded, 'Streaming', 0xFFDC2626),
  'software': (Icons.apps_rounded, 'Apps', 0xFF4F46E5),
  'insurance': (Icons.health_and_safety_outlined, 'Insurance', 0xFF65A30D),
  'loan': (Icons.credit_card_rounded, 'Loan or card', 0xFFBE185D),
  'education': (Icons.school_outlined, 'School fees', 0xFF0369A1),
  'fitness': (Icons.fitness_center_rounded, 'Gym', 0xFFDB2777),
  'other': (Icons.receipt_long_outlined, 'Other', 0xFF57534E),
};

(IconData, String, int) billCategory(String code) => billCategories[code] ?? billCategories['other']!;

const markPaidIcon = Icons.task_alt_rounded;
const addBillIcon = Icons.add_rounded;
const skipIcon = Icons.redo_rounded;

/// Add bill in the brand green, Mark paid as money out.
({Color add, Color pay}) billColors(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return (add: dark ? const Color(0xFF0E8A50) : AppTheme.brandColor, pay: context.cash.outButton);
}

/// A bill's picture on a tile of its category's colour, greyed when it is
/// paused or ended.
class BillBadge extends StatelessWidget {
  final Bill bill;
  final double size;

  const BillBadge(this.bill, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final (icon, _, color) = billCategory(bill.category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bill.active ? tint(context, color) : context.cash.muted.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.55, color: Colors.white),
    );
  }
}

/// Red when overdue, amber on the day or once the reminder is near, green
/// when paid, grey otherwise.
Color billStatusColor(BuildContext context, BillState s) {
  final c = context.cash;
  return switch (s.status) {
    BillStatus.overdue => c.outText,
    BillStatus.dueToday => warnColor(context),
    BillStatus.due =>
      (s.daysLeft ?? 99) <= s.bill.remindDays ? warnColor(context) : Theme.of(context).colorScheme.primary,
    BillStatus.paid => c.inText,
    BillStatus.paused || BillStatus.ended => c.muted,
  };
}

IconData billStatusIcon(BillStatus status) => switch (status) {
  BillStatus.overdue => Icons.error_outline_rounded,
  BillStatus.dueToday => Icons.notifications_active_outlined,
  BillStatus.due => Icons.event_outlined,
  BillStatus.paid => Icons.check_circle_outline_rounded,
  BillStatus.paused => Icons.pause_circle_outline_rounded,
  BillStatus.ended => Icons.block_rounded,
};

/// "Overdue by 3 days", "Due today", "Paid": a small pill in the status
/// colour.
class BillStatusPill extends StatelessWidget {
  final BillState bill;

  const BillStatusPill(this.bill, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = billStatusColor(context, bill);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(billStatusIcon(bill.status), size: 14, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              bill.statusLabel,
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

/// "Monthly", "Every 3 months", "Weekly", "Yearly", "Once".
String everyShort(Bill b) => switch (b.every) {
  BillEvery.weekly => 'Weekly',
  BillEvery.monthly => b.everyN == 1 ? 'Monthly' : 'Every ${b.everyN} months',
  BillEvery.yearly => 'Yearly',
  BillEvery.once => 'Once',
};

/// "Every month on the 5th", "Every Friday", "Every year on 5 March",
/// "Once, on 5 Mar 2027".
String everyLabel(Bill b) {
  final s = b.startsOn;
  final day = b.dueDay >= 31 ? 'last day' : ordinal(b.dueDay);
  return switch (b.every) {
    BillEvery.weekly => 'Every ${weekdayName(s.weekday)}',
    BillEvery.monthly => b.everyN == 1 ? 'Every month on the $day' : 'Every ${b.everyN} months on the $day',
    BillEvery.yearly => 'Every year on ${b.dueDay >= 29 && s.month == 2 ? 'the last day of February' : Fmt.yearDay(s)}',
    BillEvery.once => 'Once, on ${Fmt.dayShort(s)}',
  };
}

/// "3 days before", "The day before", "On the day".
String remindLabel(int days) => switch (days) {
  0 => 'On the day',
  1 => 'The day before',
  7 => 'A week before',
  _ => '$days days before',
};

/// What a bill costs, as it shows under its name: "Rs 2,500" or "Varies,
/// about Rs 4,300".
String billCostText(BillState s) {
  if (!s.bill.varies) return Fmt.money(s.expected);
  final v = s.expected;
  return v < 0.005 ? 'Amount varies' : 'Varies, about ${Fmt.money(v)}';
}
