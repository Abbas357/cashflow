import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/bills_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bills_controller.dart';
import '../shop/shop_widgets.dart' show tint, warnColor;

export '../shop/shop_widgets.dart' show moneyStyle, tint, warnColor;

Map<String, (IconData, String, int)> get billCategories => <String, (IconData, String, int)>{
  'electricity': (Icons.bolt_rounded, billsWords.categoryElectricity, 0xFFCA8A04),
  'gas': (Icons.local_fire_department_outlined, billsWords.categoryGas, 0xFFEA580C),
  'water': (Icons.water_drop_outlined, billsWords.categoryWater, 0xFF0891B2),
  'internet': (Icons.wifi_rounded, billsWords.categoryInternet, 0xFF2563EB),
  'phone': (Icons.smartphone_rounded, billsWords.categoryPhone, 0xFF7C3AED),
  'rent': (Icons.home_outlined, billsWords.categoryRent, 0xFF0F766E),
  'streaming': (Icons.live_tv_rounded, billsWords.categoryStreaming, 0xFFDC2626),
  'software': (Icons.apps_rounded, billsWords.categoryApps, 0xFF4F46E5),
  'insurance': (Icons.health_and_safety_outlined, billsWords.categoryInsurance, 0xFF65A30D),
  'loan': (Icons.credit_card_rounded, billsWords.categoryLoan, 0xFFBE185D),
  'education': (Icons.school_outlined, billsWords.categorySchool, 0xFF0369A1),
  'fitness': (Icons.fitness_center_rounded, billsWords.categoryGym, 0xFFDB2777),
  'other': (Icons.receipt_long_outlined, billsWords.categoryRest, 0xFF57534E),
};

(IconData, String, int) billCategory(String code) => billCategories[code] ?? billCategories['other']!;

const markPaidIcon = Icons.task_alt_rounded;
const addBillIcon = Icons.add_rounded;
const skipIcon = Icons.redo_rounded;

({Color add, Color pay}) billColors(BuildContext context) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return (add: dark ? const Color(0xFF0E8A50) : AppTheme.brandColor, pay: context.cash.outButton);
}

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

String everyShort(Bill b) => switch (b.every) {
  BillEvery.weekly => texts.periodWeekly,
  BillEvery.monthly => b.everyN == 1 ? texts.periodMonthly : billsWords.everyMonths(b.everyN),
  BillEvery.yearly => texts.periodYearly,
  BillEvery.once => billsWords.once,
};

String everyLabel(Bill b) {
  final s = b.startsOn;
  final day = b.dueDay >= 31 ? texts.theLastDay : texts.theDay('${b.dueDay}');
  return switch (b.every) {
    BillEvery.weekly => billsWords.everyWeekOn(Fmt.weekday(s.weekday)),
    BillEvery.monthly => b.everyN == 1 ? billsWords.everyMonthOn(day) : billsWords.everyMonthsOn(b.everyN, day),
    BillEvery.yearly => b.dueDay >= 29 && s.month == 2 ? billsWords.everyYearFebruary : billsWords.everyYearOn(Fmt.yearDay(s)),
    BillEvery.once => billsWords.onceOn(Fmt.dayShort(s)),
  };
}

String remindLabel(int days) => switch (days) {
  0 => billsWords.remindOn,
  1 => billsWords.remindBefore,
  7 => billsWords.remindWeek,
  _ => billsWords.remindDays(days),
};

String billCostText(BillState s) {
  if (!s.bill.varies) return Fmt.money(s.expected);
  final v = s.expected;
  return v < 0.005 ? billsWords.costVaries : billsWords.costVariesAbout(Fmt.money(v));
}
