import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/pocket_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/transaction_action_sheets.dart';
import 'add_transaction.dart';

class FinancialCalendar extends StatefulWidget {
  const FinancialCalendar({super.key});

  @override
  State<FinancialCalendar> createState() => _FinancialCalendarState();
}

class _FinancialCalendarState extends State<FinancialCalendar> {
  DateTime selectedMonth = DateTime.now();
  DateTime selectedDate = DateTime.now();

  final Color accentColor = const Color(0xFFE8B85C);

  String formatRupiah(double amount) {
    final value = amount.toInt().toString();

    String result = '';
    int count = 0;

    for (int i = value.length - 1; i >= 0; i--) {
      result = value[i] + result;
      count++;

      if (count == 3 && i != 0) {
        result = '.$result';
        count = 0;
      }
    }

    return 'Rp $result';
  }

  String monthName(int month) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    return months[month - 1];
  }

  List<TransactionModel> getTransactionsForDate(DateTime date) {
    return TransactionService.transactions
        .where(
          (transaction) =>
              transaction.date.year == date.year &&
              transaction.date.month == date.month &&
              transaction.date.day == date.day,
        )
        .toList();
  }

  bool hasTransaction(DateTime date) {
    return TransactionService.transactions.any(
      (transaction) =>
          transaction.date.year == date.year &&
          transaction.date.month == date.month &&
          transaction.date.day == date.day,
    );
  }

  double get selectedIncome {
    return getTransactionsForDate(selectedDate)
        .where((transaction) => transaction.isIncome)
        .fold(
          0,
          (sum, transaction) => sum + transaction.amount,
        );
  }

  double get selectedExpense {
    return getTransactionsForDate(selectedDate)
        .where((transaction) => !transaction.isIncome)
        .fold(
          0,
          (sum, transaction) => sum + transaction.amount,
        );
  }

  void previousMonth() {
    setState(() {
      selectedMonth = DateTime(
        selectedMonth.year,
        selectedMonth.month - 1,
        1,
      );

      selectedDate = selectedMonth;
    });
  }

  void nextMonth() {
    setState(() {
      selectedMonth = DateTime(
        selectedMonth.year,
        selectedMonth.month + 1,
        1,
      );

      selectedDate = selectedMonth;
    });
  }

  Future<void> _addTransactionForSelectedDate() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransaction(initialDate: selectedDate),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  List<DateTime?> generateCalendarDays() {
    final firstDay = DateTime(
      selectedMonth.year,
      selectedMonth.month,
      1,
    );

    final lastDay = DateTime(
      selectedMonth.year,
      selectedMonth.month + 1,
      0,
    );

    final daysInMonth = lastDay.day;
    final firstWeekday = firstDay.weekday - 1;
    final List<DateTime?> days = [];

    for (int i = 0; i < firstWeekday; i++) {
      days.add(null);
    }

    for (int day = 1; day <= daysInMonth; day++) {
      days.add(
        DateTime(
          selectedMonth.year,
          selectedMonth.month,
          day,
        ),
      );
    }

    return days;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final bgColor = AppTokens.pageBg(context);
    final cardColor = AppTokens.cardBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedTextColor = AppTokens.textMuted(context);
    final primaryBtnColor = AppTokens.primaryBtnBg(context);

    final calendarDays = generateCalendarDays();
    final selectedTransactions = getTransactionsForDate(selectedDate);
    final selectedBalance = selectedIncome - selectedExpense;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        iconTheme: IconThemeData(color: textColor),
        title: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppTokens.appBarBadgeBg(context),
                borderRadius: BorderRadius.circular(AppTokens.radiusSm),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                color: AppTokens.appBarBadgeFg(context),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Keuangan',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            8,
            20,
            100,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Text(
                'Catatan Harian',
                style: TextStyle(
                  color: textColor,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Pantau aktivitas keuangan berdasarkan tanggal.',
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 22),

              // MONTH SELECTOR
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF182131) : const Color(0xFF172033),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Bulan sebelumnya',
                      onPressed: previousMonth,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            monthName(
                              selectedMonth.month,
                            ),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${selectedMonth.year}',
                            style: const TextStyle(
                              color: AppTokens.textMutedOnNavy,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Bulan berikutnya',
                      onPressed: nextMonth,
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // CALENDAR
              Container(
                padding: const EdgeInsets.fromLTRB(
                  14,
                  18,
                  14,
                  18,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark
                        ? Colors.white10
                        : Colors.black.withValues(alpha: 0.04),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: const [
                        _DayTitle('S'),
                        _DayTitle('S'),
                        _DayTitle('R'),
                        _DayTitle('K'),
                        _DayTitle('J'),
                        _DayTitle('S'),
                        _DayTitle('M'),
                      ],
                    ),

                    const SizedBox(height: 12),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: calendarDays.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 6,
                        crossAxisSpacing: 4,
                        mainAxisExtent: 46,
                      ),
                      itemBuilder: (context, index) {
                        final date = calendarDays[index];

                        if (date == null) {
                          return const SizedBox();
                        }

                        final isSelected = date.year == selectedDate.year &&
                            date.month == selectedDate.month &&
                            date.day == selectedDate.day;

                        final hasData = hasTransaction(date);

                        final isToday = date.year == DateTime.now().year &&
                            date.month == DateTime.now().month &&
                            date.day == DateTime.now().day;

                        return Semantics(
                          button: true,
                          selected: isSelected,
                          label: '${date.day} ${monthName(date.month)} ${date.year}',
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                              onTap: () {
                                setState(() {
                                  selectedDate = date;
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 180,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? primaryBtnColor
                                      : isToday
                                          ? (isDark
                                              ? const Color(0xFF202A3A)
                                              : const Color(0xFFFFF3D6))
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    AppTokens.radiusSm,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${date.day}',
                                      style: TextStyle(
                                        fontWeight: isSelected
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? (isDark ? const Color(0xFF172033) : Colors.white)
                                            : textColor,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    if (hasData)
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? (isDark ? const Color(0xFF172033) : accentColor)
                                              : (isDark ? accentColor : const Color(0xFF172033)),
                                          shape: BoxShape.circle,
                                        ),
                                      )
                                    else
                                      const SizedBox(
                                        height: 5,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SELECTED DATE
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dipilih',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${selectedDate.day} ${monthName(selectedDate.month)} ${selectedDate.year}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                    ),
                    child: Text(
                      '${selectedTransactions.length} transaksi',
                      style: TextStyle(
                        color: mutedTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // DAILY SUMMARY
              Row(
                children: [
                  Expanded(
                    child: _SummaryBox(
                      label: 'Masuk',
                      amount: formatRupiah(selectedIncome),
                      color: AppTokens.incomeColor(context),
                      icon: Icons.south_west_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryBox(
                      label: 'Keluar',
                      amount: formatRupiah(selectedExpense),
                      color: AppTokens.expenseColor(context),
                      icon: Icons.north_east_rounded,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SummaryBox(
                      label: 'Selisih',
                      amount: formatRupiah(selectedBalance),
                      color: selectedBalance >= 0
                          ? AppTokens.incomeColor(context)
                          : AppTokens.expenseColor(context),
                      icon: Icons.swap_vert_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // TRANSACTIONS
              if (selectedTransactions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 35,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF202A3A) : const Color(0xFFF4F1EA),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.receipt_long_rounded,
                          color: mutedTextColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Belum ada catatan',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Tidak ada transaksi pada tanggal ini.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: mutedTextColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...selectedTransactions.map(
                  (transaction) {
                    return _TransactionCard(
                      transaction: transaction,
                      formatRupiah: formatRupiah,
                      onTap: () async {
                        final changed = await showTransactionActionSheet(
                          context,
                          transaction,
                        );
                        if (changed && mounted) {
                          setState(() {});
                        }
                      },
                      onEdit: () async {
                        final changed = await showEditTransactionSheet(
                          context,
                          transaction,
                        );
                        if (changed && mounted) {
                          setState(() {});
                        }
                      },
                      onDelete: () async {
                        final changed = await showDeleteTransactionSheet(
                          context,
                          transaction,
                        );
                        if (changed && mounted) {
                          setState(() {});
                        }
                      },
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Tambah Transaksi pada Tanggal Ini',
        onPressed: _addTransactionForSelectedDate,
        backgroundColor: AppTokens.primaryBtnBg(context),
        foregroundColor: AppTokens.primaryBtnFg(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _DayTitle extends StatelessWidget {
  final String title;

  const _DayTitle(this.title);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade500;

    return Expanded(
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            color: mutedTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;
  final IconData icon;

  const _SummaryBox({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 15,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            amount,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final String Function(double) formatRupiah;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TransactionCard({
    required this.transaction,
    required this.formatRupiah,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardColor = AppTokens.cardBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedTextColor = AppTokens.textMuted(context);

    final isIncome = transaction.isIncome;
    final color = isIncome
        ? AppTokens.incomeColor(context)
        : AppTokens.expenseColor(context);
    final dangerColor = AppTokens.expenseColor(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.20 : 0.10),
                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  ),
                  child: Icon(
                    isIncome
                        ? Icons.south_west_rounded
                        : Icons.north_east_rounded,
                    color: color,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${transaction.category} • ${PocketService.getPocketById(transaction.pocketId).name}',
                        style: TextStyle(
                          color: mutedTextColor,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isIncome ? '+' : '-'} ${formatRupiah(transaction.amount)}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Aksi transaksi',
                  color: cardColor,
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: mutedTextColor,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 19, color: textColor),
                          const SizedBox(width: 10),
                          Text('Edit', style: TextStyle(color: textColor)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: dangerColor,
                          ),
                          const SizedBox(width: 10),
                          Text('Hapus', style: TextStyle(color: textColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}