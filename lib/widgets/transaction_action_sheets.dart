import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/category_service.dart';
import '../services/pocket_service.dart';
import '../services/transaction_service.dart';
import '../theme/app_tokens.dart';
import '../utils/rupiah_input_formatter.dart';

String _formatInputRupiah(double amount) {
  final digits = amount.toInt().toString();
  return digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
}

double? _parseRupiah(String value) {
  final digits = value.replaceAll('.', '').trim();
  if (digits.isEmpty) return null;
  return double.tryParse(digits);
}

/// Shows quick Edit / Delete options when tapping a transaction card.
/// Returns `true` if the transaction was modified or deleted.
Future<bool> showTransactionActionSheet(
  BuildContext context,
  TransactionModel transaction,
) async {
  final cardColor = AppTokens.cardBg(context);
  final textColor = AppTokens.textPrimary(context);
  final mutedTextColor = AppTokens.textMuted(context);
  final dangerColor = AppTokens.expenseColor(context);

  final action = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: cardColor,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTokens.isDark(context)
                        ? Colors.white24
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                transaction.title,
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${transaction.category} • Rp ${_formatInputRupiah(transaction.amount)}',
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                leading: Icon(Icons.edit_outlined, color: textColor),
                title: Text(
                  'Edit Transaksi',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => Navigator.pop(sheetContext, 'edit'),
              ),
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                leading: Icon(Icons.delete_outline_rounded, color: dangerColor),
                title: Text(
                  'Hapus Transaksi',
                  style: TextStyle(
                    color: dangerColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () => Navigator.pop(sheetContext, 'delete'),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (!context.mounted) return false;
  if (action == 'edit') {
    return showEditTransactionSheet(context, transaction);
  }
  if (action == 'delete') {
    return showDeleteTransactionSheet(context, transaction);
  }
  return false;
}

/// Shows a bottom sheet to edit an existing transaction.
/// Returns `true` if saved.
Future<bool> showEditTransactionSheet(
  BuildContext context,
  TransactionModel transaction,
) async {
  final isDark = AppTokens.isDark(context);
  final cardColor = AppTokens.cardBg(context);
  final textColor = AppTokens.textPrimary(context);
  final iconColor = AppTokens.accentOrNavy(context);
  final primaryBtnColor = AppTokens.primaryBtnBg(context);
  final primaryBtnTextColor = AppTokens.primaryBtnFg(context);

  final titleController = TextEditingController(text: transaction.title);
  final amountController = TextEditingController(
    text: _formatInputRupiah(transaction.amount),
  );

  String selectedType = transaction.isIncome ? 'Pemasukan' : 'Pengeluaran';
  String selectedCategory = transaction.category;
  String selectedPocketId = PocketService.getPocketById(transaction.pocketId).id;
  final categories = CategoryService.categories;

  final updated = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cardColor,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (modalContext, setSheetState) {
          final bool isIncome = selectedType == 'Pemasukan';

          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(modalContext).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Edit Transaksi',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Jenis transaksi',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _SheetTypeButton(
                          title: 'Pemasukan',
                          icon: Icons.south_west_rounded,
                          selected: isIncome,
                          color: AppTokens.incomeColor(modalContext),
                          onTap: () {
                            setSheetState(() {
                              selectedType = 'Pemasukan';
                              selectedCategory = 'Pemasukan';
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SheetTypeButton(
                          title: 'Pengeluaran',
                          icon: Icons.north_east_rounded,
                          selected: !isIncome,
                          color: AppTokens.expenseColor(modalContext),
                          onTap: () {
                            setSheetState(() {
                              selectedType = 'Pengeluaran';
                              if (selectedCategory == 'Pemasukan') {
                                selectedCategory = 'Makanan';
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Nama transaksi',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: titleController,
                    style: TextStyle(color: textColor),
                    decoration: _sheetInputDecoration(
                      modalContext,
                      'Nama transaksi',
                      Icons.edit_note_rounded,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Nominal',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(color: textColor),
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: _sheetInputDecoration(
                      modalContext,
                      'Nominal',
                      Icons.payments_outlined,
                      prefix: 'Rp ',
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    isIncome ? 'Masuk ke kantong' : 'Sumber kantong',
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: PocketService.pockets.any(
                      (p) => p.id == selectedPocketId,
                    )
                        ? selectedPocketId
                        : PocketService.mainPocketId,
                    dropdownColor: cardColor,
                    iconEnabledColor: textColor,
                    decoration: _sheetInputDecoration(
                      modalContext,
                      'Kantong',
                      Icons.account_balance_wallet_outlined,
                    ),
                    items: PocketService.pockets.map((pocket) {
                      return DropdownMenuItem<String>(
                        value: pocket.id,
                        child: Row(
                          children: [
                            Icon(
                              PocketService.getIcon(pocket.iconKey),
                              size: 18,
                              color: iconColor,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              pocket.name,
                              style: TextStyle(color: textColor),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setSheetState(() {
                        selectedPocketId = value;
                      });
                    },
                  ),
                  if (!isIncome) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Kategori',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: categories.any(
                        (category) => category['name'] == selectedCategory,
                      )
                          ? selectedCategory
                          : categories.first['name'].toString(),
                      dropdownColor: cardColor,
                      iconEnabledColor: textColor,
                      decoration: _sheetInputDecoration(
                        modalContext,
                        'Kategori',
                        Icons.category_outlined,
                      ),
                      items: categories.map((category) {
                        return DropdownMenuItem<String>(
                          value: category['name'].toString(),
                          child: Row(
                            children: [
                              Icon(
                                category['icon'] as IconData?,
                                size: 18,
                                color: iconColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                category['name'].toString(),
                                style: TextStyle(color: textColor),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setSheetState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                  ],
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        final title = titleController.text.trim();
                        final amount = _parseRupiah(amountController.text);

                        if (title.isEmpty || amount == null || amount <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Data transaksi tidak valid'),
                            ),
                          );
                          return;
                        }

                        final edited = TransactionModel(
                          id: transaction.id,
                          title: title,
                          category: selectedCategory,
                          amount: amount,
                          isIncome: isIncome,
                          date: transaction.date,
                          pocketId: selectedPocketId,
                        );

                        await TransactionService.updateTransaction(edited);
                        if (sheetContext.mounted) {
                          Navigator.pop(sheetContext, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryBtnColor,
                        foregroundColor: primaryBtnTextColor,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                        ),
                      ),
                      child: const Text(
                        'Simpan Perubahan',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  titleController.dispose();
  amountController.dispose();

  if (updated == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi diperbarui')),
    );
    return true;
  }
  return false;
}

/// Shows a confirmation bottom sheet to delete a transaction.
/// Returns `true` if deleted.
Future<bool> showDeleteTransactionSheet(
  BuildContext context,
  TransactionModel transaction,
) async {
  final isDark = AppTokens.isDark(context);
  final cardColor = AppTokens.cardBg(context);
  final textColor = AppTokens.textPrimary(context);
  final mutedTextColor = AppTokens.textMuted(context);
  final dangerColor = AppTokens.expenseColor(context);

  final deleted = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: cardColor,
    builder: (sheetContext) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.grey.shade400,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: dangerColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: dangerColor,
                size: 27,
              ),
            ),
            const SizedBox(height: 15),
            Text(
              'Hapus transaksi?',
              style: TextStyle(
                color: textColor,
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Transaksi "${transaction.title}" akan dihapus secara permanen.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedTextColor,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(sheetContext, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: textColor,
                      side: BorderSide(
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      ),
                    ),
                    child: const Text('Batal'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await TransactionService.deleteTransaction(
                        transaction.id,
                      );
                      if (sheetContext.mounted) {
                        Navigator.pop(sheetContext, true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dangerColor,
                      foregroundColor: isDark ? AppTokens.navy : Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                      ),
                    ),
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (deleted == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi dihapus')),
    );
    return true;
  }
  return false;
}

InputDecoration _sheetInputDecoration(
  BuildContext context,
  String hint,
  IconData icon, {
  String? prefix,
}) {
  final inputBgColor = AppTokens.inputBg(context);
  final mutedTextColor = AppTokens.textMuted(context);
  final iconColor = AppTokens.accentOrNavy(context);

  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: mutedTextColor),
    prefixText: prefix,
    prefixStyle: prefix != null
        ? const TextStyle(color: AppTokens.gold, fontWeight: FontWeight.w700)
        : null,
    prefixIcon: Icon(icon, color: iconColor),
    filled: true,
    fillColor: inputBgColor,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      borderSide: BorderSide.none,
    ),
  );
}

class _SheetTypeButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _SheetTypeButton({
    required this.title,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardColor = AppTokens.cardBg(context);
    final mutedTextColor = AppTokens.textMuted(context);

    return Semantics(
      button: true,
      selected: selected,
      label: title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: selected
                  ? color.withValues(alpha: isDark ? 0.20 : 0.10)
                  : cardColor,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: isDark ? 0.50 : 0.25)
                    : (isDark ? Colors.white10 : Colors.transparent),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? color : mutedTextColor,
                ),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    color: selected ? color : mutedTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
