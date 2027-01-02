import 'package:flutter/material.dart';

import '../../data/models/account_type.dart';
import '../../l10n/help_texts.dart';
import '../../l10n/shared_texts.dart';
import '../widgets/common.dart';

// Its texts come in the same download as the page (lib/ui/parts.dart).
export '../../l10n/help_texts.dart' show helpTexts;

class HelpTopic {
  final IconData icon;
  final String title;
  final List<String> steps;

  /// The account types this topic is about; empty is every type.
  final Set<AccountType> types;
  const HelpTopic(this.icon, this.title, this.steps, [this.types = const {}]);
}

List<HelpTopic> get _topics => [
  HelpTopic(Icons.folder_open_rounded, texts.accounts, [
    helpWords.accountsWhat,
    helpWords.accountsSwitch,
    helpWords.findingEverywhere,
    helpWords.accountsEdit,
    helpWords.accountsOrder,
  ]),
  HelpTopic(Icons.add_circle_outline_rounded, helpWords.entriesTitle, [
    helpWords.entriesButtons,
    helpWords.entriesAmount,
    helpWords.entriesNote,
    helpWords.entriesCategory,
    helpWords.entriesOften,
    helpWords.entriesDate,
    helpWords.entriesSave,
    helpWords.entriesLine,
    helpWords.entriesIcon,
    helpWords.entriesSame,
    helpWords.entriesKeys,
  ], {AccountType.expense}),
  HelpTopic(Icons.edit_note_rounded, helpWords.editingTitle, [
    helpWords.editingOpen,
    helpWords.editingEdit,
    helpWords.editingRepeat,
    helpWords.editingLog,
  ], {AccountType.expense}),
  HelpTopic(Icons.filter_alt_outlined, helpWords.findingTitle, [
    helpWords.findingPeriod,
    helpWords.findingJump,
    helpWords.findingSearch,
    helpWords.findingEverywhere,
    helpWords.findingSort,
    helpWords.findingNarrow,
  ], {AccountType.expense}),
  HelpTopic(Icons.insights_outlined, texts.reports, [
    helpWords.reportsInsights,
    helpWords.reportsLimit,
    helpWords.reportsMonthly,
    helpWords.reportsCategory,
    helpWords.reportsSummary,
    helpWords.reportsPages,
    helpWords.reportsAddress,
  ], {AccountType.expense}),
  HelpTopic(Icons.swap_horiz_rounded, helpWords.transfersTitle, [
    helpWords.transfersOpen,
    helpWords.transfersBoth,
  ], {AccountType.expense}),
  HelpTopic(Icons.group_outlined, texts.sharing, [
    helpWords.sharingOpen,
    helpWords.sharingInvite,
    helpWords.sharingSend,
    helpWords.sharingViewers,
  ]),
  HelpTopic(Icons.handshake_outlined, texts.typeDebt, [
    helpWords.debtWhat,
    helpWords.debtKinds,
    helpWords.debtPerson,
    helpWords.debtDue,
    helpWords.debtOldest,
    helpWords.debtList,
    helpWords.debtRemind,
    helpWords.debtTold,
    helpWords.debtReports,
  ], {AccountType.debt}),
  HelpTopic(Icons.storefront_outlined, texts.typeShop, [
    helpWords.shopWhat,
    helpWords.shopSell,
    helpWords.shopScan,
    helpWords.shopUnknown,
    helpWords.shopInstant,
    helpWords.shopKeys,
    helpWords.shopPay,
    helpWords.shopProducts,
    helpWords.shopSales,
    helpWords.shopCustomers,
    helpWords.shopOverview,
    helpWords.shopLines,
    helpWords.shopReports,
  ], {AccountType.shop}),
  HelpTopic(Icons.savings_outlined, texts.typeSavings, [
    helpWords.savingsWhat,
    helpWords.savingsGoal,
    helpWords.savingsAdd,
    helpWords.savingsCard,
    helpWords.savingsTrack,
    helpWords.savingsNotice,
    helpWords.savingsFamily,
    helpWords.savingsReports,
  ], {AccountType.savings}),
  HelpTopic(Icons.groups_outlined, texts.typeCommittee, [
    helpWords.committeeWhat,
    helpWords.committeeRounds,
    helpWords.committeeMembers,
    helpWords.committeeOrder,
    helpWords.committeeWheel,
    helpWords.committeeCollect,
    helpWords.committeeScreen,
    helpWords.committeeRemind,
    helpWords.committeeFamily,
    helpWords.committeeReports,
  ], {AccountType.committee}),
  HelpTopic(Icons.receipt_long_outlined, texts.typeBills, [
    helpWords.billsWhat,
    helpWords.billsAdd,
    helpWords.billsList,
    helpWords.billsTotals,
    helpWords.billsDone,
    helpWords.billsRecord,
    helpWords.billsEarly,
    helpWords.billsLastDay,
    helpWords.billsSteps,
    helpWords.billsLater,
    helpWords.billsAfford,
    helpWords.billsMonth,
    helpWords.billsRemind,
    helpWords.billsReports,
  ], {AccountType.bills}),
  HelpTopic(Icons.diversity_3_outlined, texts.typeGroup, [
    helpWords.groupWhat,
    helpWords.groupPeople,
    helpWords.groupAdd,
    helpWords.groupSplit,
    helpWords.groupCent,
    helpWords.groupScreen,
    helpWords.groupSettle,
    helpWords.groupOpen,
    helpWords.groupFamily,
    helpWords.groupSend,
    helpWords.groupReports,
  ], {AccountType.group}),
  HelpTopic(Icons.home_work_outlined, texts.typeRent, [
    helpWords.rentWhat,
    helpWords.rentAdd,
    helpWords.rentFirst,
    helpWords.rentList,
    helpWords.rentCollect,
    helpWords.rentReceipt,
    helpWords.rentMonths,
    helpWords.rentChange,
    helpWords.rentLeave,
    helpWords.rentCost,
    helpWords.rentRecord,
    helpWords.rentRemind,
    helpWords.rentReports,
  ], {AccountType.rent}),
  HelpTopic(Icons.school_outlined, texts.typeFees, [
    helpWords.feesWhat,
    helpWords.feesGroup,
    helpWords.feesMember,
    helpWords.feesOwes,
    helpWords.feesList,
    helpWords.feesCollect,
    helpWords.feesCharge,
    helpWords.feesRecord,
    helpWords.feesChange,
    helpWords.feesMove,
    helpWords.feesRemind,
    helpWords.feesReports,
  ], {AccountType.fees}),
  HelpTopic(Icons.badge_outlined, texts.typeStaff, [
    helpWords.staffWhat,
    helpWords.staffAdd,
    helpWords.staffMonth,
    helpWords.staffAdvance,
    helpWords.staffExtra,
    helpWords.staffPay,
    helpWords.staffRecord,
    helpWords.staffSlip,
    helpWords.staffRaise,
    helpWords.staffDay,
    helpWords.staffReports,
  ], {AccountType.staff}),
  HelpTopic(Icons.receipt_long_outlined, texts.typeInvoices, [
    helpWords.invoicesWhat,
    helpWords.invoicesDetails,
    helpWords.invoicesNew,
    helpWords.invoicesTax,
    helpWords.invoicesEstimate,
    helpWords.invoicesChange,
    helpWords.invoicesPay,
    helpWords.invoicesRecord,
    helpWords.invoicesSend,
    helpWords.invoicesRemind,
    helpWords.invoicesSame,
    helpWords.invoicesReports,
  ], {AccountType.invoices}),
  HelpTopic(Icons.shopping_basket_outlined, texts.typeGrocery, [
    helpWords.groceryWhat,
    helpWords.groceryStart,
    helpWords.groceryMonth,
    helpWords.groceryAdd,
    helpWords.groceryBuy,
    helpWords.groceryParts,
    helpWords.groceryRecord,
    helpWords.groceryPrice,
    helpWords.groceryFamily,
    helpWords.grocerySend,
    helpWords.groceryReports,
  ], {AccountType.grocery}),
  HelpTopic(Icons.event_available_outlined, texts.typeBookings, [
    helpWords.bookingsWhat,
    helpWords.bookingsThings,
    helpWords.bookingsNew,
    helpWords.bookingsFree,
    helpWords.bookingsPay,
    helpWords.bookingsReturn,
    helpWords.bookingsDeposit,
    helpWords.bookingsCancel,
    helpWords.bookingsScreen,
    helpWords.bookingsPapers,
    helpWords.bookingsRemind,
    helpWords.bookingsReports,
  ], {AccountType.bookings}),
  HelpTopic(Icons.local_hospital_outlined, texts.typeClinic, [
    helpWords.clinicWhat,
    helpWords.clinicStart,
    helpWords.clinicVisit,
    helpWords.clinicTokens,
    helpWords.clinicScreen,
    helpWords.clinicPay,
    helpWords.clinicDoctors,
    helpWords.clinicCosts,
    helpWords.clinicRecord,
    helpWords.clinicRemind,
    helpWords.clinicReports,
  ], {AccountType.clinic}),
  HelpTopic(Icons.directions_bus_outlined, texts.typeBus, [
    helpWords.busWhat,
    helpWords.busStart,
    helpWords.busRoutes,
    helpWords.busSeats,
    helpWords.busIssue,
    helpWords.busReserve,
    helpWords.busTicket,
    helpWords.busChange,
    helpWords.busScan,
    helpWords.busCosts,
    helpWords.busDays,
    helpWords.busRemind,
    helpWords.busReports,
  ], {AccountType.bus}),
  HelpTopic(Icons.checkroom_rounded, texts.typeTailor, [
    helpWords.tailorWhat,
    helpWords.tailorStart,
    helpWords.tailorCustomer,
    helpWords.tailorMeasure,
    helpWords.tailorOld,
    helpWords.tailorOrder,
    helpWords.tailorKept,
    helpWords.tailorMove,
    helpWords.tailorPapers,
    helpWords.tailorPay,
    helpWords.tailorScreen,
    helpWords.tailorRemind,
    helpWords.tailorReports,
  ], {AccountType.tailor}),
  HelpTopic(Icons.calendar_view_month_rounded, texts.typeInstalments, [
    helpWords.instalmentsWhat,
    helpWords.instalmentsNew,
    helpWords.instalmentsPrice,
    helpWords.instalmentsCount,
    helpWords.instalmentsDays,
    helpWords.instalmentsPay,
    helpWords.instalmentsChange,
    helpWords.instalmentsLate,
    helpWords.instalmentsRemind,
    helpWords.instalmentsAgreement,
    helpWords.instalmentsPerson,
    helpWords.instalmentsReports,
  ], {AccountType.instalments}),
  HelpTopic(Icons.qr_code_2_rounded, texts.howToPayMe, [
    helpWords.payOpen,
    helpWords.payLines,
    helpWords.payCode,
    helpWords.payCheck,
    helpWords.payWhere,
    helpWords.payMessage,
    helpWords.payOwner,
    helpWords.payWarning,
  ], {
    AccountType.debt,
    AccountType.shop,
    AccountType.committee,
    AccountType.bills,
    AccountType.rent,
    AccountType.fees,
    AccountType.invoices,
    AccountType.bookings,
    AccountType.clinic,
    AccountType.bus,
    AccountType.tailor,
    AccountType.instalments,
  }),
  HelpTopic(Icons.public_rounded, helpWords.numbersTitle, [
    helpWords.numbersSettings,
    helpWords.numbersClock,
    helpWords.numbersYear,
    helpWords.numbersPhone,
    helpWords.numbersDevice,
    helpWords.numbersAccount,
    helpWords.numbersTotals,
    helpWords.numbersTransfer,
  ]),
  HelpTopic(Icons.today_outlined, texts.today, [
    helpWords.todayWhere,
    helpWords.todayCash,
    helpWords.todayDue,
    helpWords.todayShort,
    helpWords.todayAfford,
    helpWords.todayView,
  ]),
  HelpTopic(Icons.alarm_outlined, texts.reminders, [
    helpWords.remindersDue,
    helpWords.remindersSavings,
    helpWords.remindersCommittee,
    helpWords.remindersBills,
    helpWords.remindersRent,
    helpWords.remindersFees,
    helpWords.remindersStaff,
    helpWords.remindersClinic,
    helpWords.remindersBus,
    helpWords.remindersTailor,
    helpWords.remindersThings,
    helpWords.remindersInstalments,
    helpWords.remindersTimes,
    helpWords.remindersNight,
    helpWords.remindersTrack,
    helpWords.remindersAndroid,
    helpWords.remindersWeb,
    helpWords.remindersChange,
  ]),
  HelpTopic(Icons.lock_outline_rounded, helpWords.lockTitle, [
    helpWords.lockEye,
    helpWords.lockPin,
    helpWords.lockFinger,
    helpWords.lockAway,
    helpWords.lockForgot,
    helpWords.lockGoogle,
    helpWords.lockNames,
    helpWords.lockDevice,
  ]),
  HelpTopic(Icons.cloud_sync_outlined, helpWords.backupTitle, [
    helpWords.backupDaily,
    helpWords.backupCopy,
    helpWords.backupRestore,
    helpWords.backupBack,
    helpWords.backupPhone,
  ]),
];

/// The topics about [type], for the Help page of an open account. Null is what every type has.
List<HelpTopic> topicsFor(AccountType? type) => [
      for (final t in _topics)
        if (type == null ? t.types.isEmpty : t.types.contains(type)) t,
    ];

class HowToUsePage extends StatelessWidget {
  const HowToUsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(helpWords.howToTitle)),
      body: PageBody(
        maxWidth: 760,
        children: [
          Text(
            helpWords.howToText,
            style: t.bodyMedium,
          ),
          const SizedBox(height: 16),
          for (final topic in _topics) TopicCard(topic),
        ],
      ),
    );
  }
}

/// One topic, opened by a tap; [open] starts it opened.
class TopicCard extends StatelessWidget {
  final HelpTopic topic;
  final bool open;
  const TopicCard(this.topic, {super.key, this.open = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: ExpansionTile(
          initiallyExpanded: open,
          shape: const Border(),
          collapsedShape: const Border(),
          leading: Icon(topic.icon, color: scheme.primary),
          title: Text(topic.title, style: t.titleMedium),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (var i = 0; i < topic.steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.primary.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Text('${i + 1}', style: t.labelSmall?.copyWith(color: scheme.primary)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(topic.steps[i], style: t.bodyMedium)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
