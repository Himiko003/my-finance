import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/category_service.dart';
import '../services/pocket_service.dart';
import '../theme/app_tokens.dart';
import '../widgets/transaction_action_sheets.dart';

class TransactionHistory extends StatefulWidget {
  const TransactionHistory({super.key});

  @override
  State<TransactionHistory> createState() => _TransactionHistoryState();
}

class _TransactionHistoryState extends State<TransactionHistory> {
  String selectedFilter = 'Semua';
  String _selectedCategory = 'Semua';
  DateTime? _selectedMonth;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      selectedFilter != 'Semua' ||
      _selectedCategory != 'Semua' ||
      _selectedMonth != null ||
      _searchQuery.isNotEmpty;

  void _resetFilters() {
    setState(() {
      selectedFilter = 'Semua';
      _selectedCategory = 'Semua';
      _selectedMonth = null;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  List<String> get _availableCategories {
    final set = <String>{};
    for (final cat in CategoryService.categories) {
      set.add(cat['name'].toString());
    }
    for (final t in TransactionService.transactions) {
      set.add(t.category);
    }
    final list = set.toList()..sort();
    return ['Semua', ...list];
  }

  List<DateTime> get _availableMonths {
    final map = <String, DateTime>{};
    for (final t in TransactionService.transactions) {
      final key = '${t.date.year}-${t.date.month}';
      map.putIfAbsent(key, () => DateTime(t.date.year, t.date.month));
    }
    final list = map.values.toList()
      ..sort((a, b) => b.compareTo(a));
    return list;
  }

  String _formatMonthKey(DateTime? month) =>
      month == null ? 'ALL' : '${month.year}-${month.month}';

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

  List<TransactionModel> get filteredTransactions {
    Iterable<TransactionModel> result = TransactionService.transactions;

    if (selectedFilter == 'Pemasukan') {
      result = result.where((transaction) => transaction.isIncome);
    } else if (selectedFilter == 'Pengeluaran') {
      result = result.where((transaction) => !transaction.isIncome);
    }

    if (_selectedCategory != 'Semua') {
      result = result.where(
        (transaction) => transaction.category == _selectedCategory,
      );
    }

    if (_selectedMonth != null) {
      result = result.where(
        (transaction) =>
            transaction.date.year == _selectedMonth!.year &&
            transaction.date.month == _selectedMonth!.month,
      );
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where(
        (transaction) =>
            transaction.title.toLowerCase().contains(query) ||
            transaction.category.toLowerCase().contains(query),
      );
    }

    return result.toList();
  }

  Future<void> editTransaction(TransactionModel transaction) async {
    final changed = await showEditTransactionSheet(context, transaction);
    if (changed && mounted) {
      setState(() {});
    }
  }

  Future<void> deleteTransaction(TransactionModel transaction) async {
    final changed = await showDeleteTransactionSheet(context, transaction);
    if (changed && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppTokens.pageBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedTextColor = AppTokens.textMuted(context);

    final transactions = filteredTransactions;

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
                Icons.receipt_long_rounded,
                color: AppTokens.appBarBadgeFg(context),
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Text(
              'Riwayat',
              style: TextStyle(
                color: textColor,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
                children: [
                  Text(
                    'Aktivitas',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Semua transaksi yang sudah kamu catat.',
                    style: TextStyle(
                      color: mutedTextColor,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          title: 'Masuk',
                          amount: formatRupiah(TransactionService.totalIncome),
                          icon: Icons.south_west_rounded,
                          color: AppTokens.incomeColor(context),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryCard(
                          title: 'Keluar',
                          amount: formatRupiah(TransactionService.totalExpense),
                          icon: Icons.north_east_rounded,
                          color: AppTokens.expenseColor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim();
                      });
                    },
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari transaksi atau kategori...',
                      hintStyle: TextStyle(color: mutedTextColor, fontSize: 13),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: AppTokens.accentOrNavy(context),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              tooltip: 'Hapus pencarian',
                              onPressed: () {
                                setState(() {
                                  _searchController.clear();
                                  _searchQuery = '';
                                });
                              },
                              icon: Icon(
                                Icons.close_rounded,
                                color: mutedTextColor,
                                size: 18,
                              ),
                            )
                          : null,
                      filled: true,
                      fillColor: AppTokens.cardBg(context),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterButton('Semua'),
                        const SizedBox(width: 8),
                        _filterButton('Pemasukan'),
                        const SizedBox(width: 8),
                        _filterButton('Pengeluaran'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _buildCategoryDropdown(
                          textColor: textColor,
                          mutedTextColor: mutedTextColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildMonthDropdown(
                          textColor: textColor,
                          mutedTextColor: mutedTextColor,
                        ),
                      ),
                    ],
                  ),
                  if (_hasActiveFilters) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${transactions.length} transaksi ditemukan',
                          style: TextStyle(
                            color: mutedTextColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: _resetFilters,
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 44),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: Text(
                            'Reset Filter',
                            style: TextStyle(
                              color: AppTokens.accentOrNavy(context),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (transactions.isEmpty)
                    _emptyState()
                  else
                    ...transactions.map(
                      (transaction) {
                        return _TransactionCard(
                          transaction: transaction,
                          formatRupiah: formatRupiah,
                          onEdit: () {
                            editTransaction(transaction);
                          },
                          onDelete: () {
                            deleteTransaction(transaction);
                          },
                          monthName: monthName,
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterButton(String filter) {
    final cardColor = AppTokens.cardBg(context);
    final mutedTextColor = AppTokens.textMuted(context);
    final activeBtnColor = AppTokens.primaryBtnBg(context);
    final activeTextColor = AppTokens.primaryBtnFg(context);

    final selected = selectedFilter == filter;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Filter $filter',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          onTap: () {
            setState(() {
              selectedFilter = filter;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? activeBtnColor : cardColor,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Text(
              filter,
              style: TextStyle(
                color: selected ? activeTextColor : mutedTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown({
    required Color textColor,
    required Color mutedTextColor,
  }) {
    final categories = _availableCategories;
    final currentValue = categories.contains(_selectedCategory)
        ? _selectedCategory
        : 'Semua';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTokens.cardBg(context),
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentValue,
          isExpanded: true,
          dropdownColor: AppTokens.cardBg(context),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: mutedTextColor,
          ),
          items: categories.map((cat) {
            return DropdownMenuItem<String>(
              value: cat,
              child: Text(
                cat == 'Semua' ? 'Semua Kategori' : cat,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedCategory = value;
            });
          },
        ),
      ),
    );
  }

  Widget _buildMonthDropdown({
    required Color textColor,
    required Color mutedTextColor,
  }) {
    final months = _availableMonths;
    final currentKey = months.any(
      (m) =>
          _selectedMonth != null &&
          m.year == _selectedMonth!.year &&
          m.month == _selectedMonth!.month,
    )
        ? _formatMonthKey(_selectedMonth)
        : 'ALL';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppTokens.cardBg(context),
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentKey,
          isExpanded: true,
          dropdownColor: AppTokens.cardBg(context),
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: mutedTextColor,
          ),
          items: [
            DropdownMenuItem<String>(
              value: 'ALL',
              child: Text(
                'Semua Bulan',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ...months.map((m) {
              return DropdownMenuItem<String>(
                value: _formatMonthKey(m),
                child: Text(
                  '${monthName(m.month)} ${m.year}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              if (value == 'ALL') {
                _selectedMonth = null;
              } else {
                final parts = value.split('-');
                _selectedMonth = DateTime(
                  int.parse(parts[0]),
                  int.parse(parts[1]),
                );
              }
            });
          },
        ),
      ),
    );
  }

  Widget _emptyState() {
    final cardColor = AppTokens.cardBg(context);
    final inputBgColor = AppTokens.inputBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedTextColor = AppTokens.textMuted(context);
    final hasAnyTransactions = TransactionService.transactions.isNotEmpty;
    final isFilteredEmpty = hasAnyTransactions && _hasActiveFilters;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: BoxDecoration(
              color: inputBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFilteredEmpty
                  ? Icons.filter_list_off_rounded
                  : Icons.receipt_long_outlined,
              size: 30,
              color: mutedTextColor,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            isFilteredEmpty
                ? 'Tidak ada transaksi yang cocok'
                : 'Belum ada transaksi',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            isFilteredEmpty
                ? 'Ubah kata kunci pencarian atau filter untuk melihat transaksi lain.'
                : 'Transaksi yang kamu tambahkan akan muncul di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: mutedTextColor,
              fontSize: 12,
            ),
          ),
          if (isFilteredEmpty) ...[
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: _resetFilters,
              child: const Text('Tampilkan Semua'),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: mutedTextColor,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  amount,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String Function(int) monthName;

  const _TransactionCard({
    required this.transaction,
    required this.formatRupiah,
    required this.onEdit,
    required this.onDelete,
    required this.monthName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF172033);
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;

    final bool isIncome = transaction.isIncome;
    final Color color = isIncome ? const Color(0xFF2E8B57) : const Color(0xFFD35B5B);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              isIncome ? Icons.south_west_rounded : Icons.north_east_rounded,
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
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${transaction.category} • ${PocketService.getPocketById(transaction.pocketId).name} • ${transaction.date.day} ${monthName(transaction.date.month)} ${transaction.date.year}',
                  style: TextStyle(
                    color: mutedTextColor,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  '${isIncome ? '+' : '-'} ${formatRupiah(transaction.amount)}',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: cardColor,
            icon: Icon(
              Icons.more_vert_rounded,
              color: mutedTextColor,
            ),
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              }
              if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) {
              return [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 19,
                        color: textColor,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Edit',
                        style: TextStyle(color: textColor),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.delete_outline,
                        size: 19,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Hapus',
                        style: TextStyle(color: textColor),
                      ),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
    );
  }
}