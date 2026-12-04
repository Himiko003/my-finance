import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';
import '../services/category_service.dart';
import '../services/pocket_service.dart';
import '../theme/app_tokens.dart';

class AddTransaction extends StatefulWidget {
  final DateTime? initialDate;
  final String? initialPocketId;

  const AddTransaction({
    super.key,
    this.initialDate,
    this.initialPocketId,
  });

  @override
  State<AddTransaction> createState() => _AddTransactionState();
}

class _AddTransactionState extends State<AddTransaction> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  bool isIncome = false;
  String selectedCategory = 'Makanan';
  late String selectedPocketId;

  // ============================================================
  // TANGGAL TRANSAKSI
  // ============================================================

  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();
    selectedDate = widget.initialDate ?? DateTime.now();
    selectedPocketId = PocketService.getPocketById(
      widget.initialPocketId ?? PocketService.mainPocketId,
    ).id;
  }

  List<Map<String, dynamic>> get categories => CategoryService.categories;

  @override
  void dispose() {
    titleController.dispose();
    amountController.dispose();
    super.dispose();
  }

  // ============================================================
  // FORMAT NOMINAL
  // ============================================================

  String formatInputRupiah(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      return '';
    }

    final number = int.tryParse(digits);

    if (number == null) {
      return '';
    }

    return number.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );
  }

  double? parseRupiah(String value) {
    final digits = value.replaceAll('.', '').trim();

    if (digits.isEmpty) {
      return null;
    }

    return double.tryParse(digits);
  }

  // ============================================================
  // PILIH TANGGAL
  // ============================================================

  Future<void> selectTransactionDate() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF172033);
    final accentColor = const Color(0xFFE8B85C);

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: accentColor,
                    onPrimary: const Color(0xFF172033),
                    surface: cardColor,
                    onSurface: textColor,
                  )
                : const ColorScheme.light(
                    primary: Color(0xFF172033),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF172033),
                  ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      selectedDate = pickedDate;
    });
  }

  String formatDate(DateTime date) {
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

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // ============================================================
  // TAMBAH KATEGORI
  // ============================================================

  Future<void> showAddCategoryDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => const _AddCategoryDialog(),
    );

    if (result == true && mounted) {
      setState(() {
        final customCategories = CategoryService.customCategories;
        if (customCategories.isNotEmpty) {
          selectedCategory = customCategories.last['name'].toString();
        }
      });
    }
  }

  // ============================================================
  // HAPUS KATEGORI CUSTOM
  // ============================================================

  Future<void> deleteCustomCategory(String categoryName) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF172033);
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            'Hapus kategori?',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Kategori "$categoryName" akan dihapus.',
            style: TextStyle(color: textColor),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: Text(
                'Batal',
                style: TextStyle(color: mutedTextColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    await CategoryService.deleteCategory(categoryName);

    if (!mounted) return;

    setState(() {
      if (selectedCategory == categoryName) {
        selectedCategory = 'Makanan';
      }
    });
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration inputDecoration(
    String hint,
    IconData icon, {
    String? prefix,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inputBgColor = isDark ? const Color(0xFF202A3A) : Colors.white;
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;
    final iconColor = isDark ? const Color(0xFFE8B85C) : const Color(0xFF172033);
    final accentColor = const Color(0xFFE8B85C);

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: mutedTextColor),
      prefixText: prefix,
      prefixStyle: prefix != null
          ? TextStyle(color: accentColor, fontWeight: FontWeight.w700)
          : null,
      prefixIcon: Icon(
        icon,
        color: iconColor,
      ),
      filled: true,
      fillColor: inputBgColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: accentColor,
          width: 1.5,
        ),
      ),
    );
  }

  // ============================================================
  // SIMPAN TRANSAKSI
  // ============================================================

  Future<void> saveTransaction() async {
    final title = titleController.text.trim();
    final amount = parseRupiah(amountController.text);

    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data transaksi belum valid.'),
        ),
      );
      return;
    }

    final transaction = TransactionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: isIncome ? 'Pemasukan' : selectedCategory,
      amount: amount,
      isIncome: isIncome,
      date: selectedDate,
      pocketId: selectedPocketId,
    );

    await TransactionService.addTransaction(transaction);

    if (!mounted) return;

    Navigator.pop(context, transaction);
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F1522) : const Color(0xFFF4F1EA);
    final cardColor = isDark ? const Color(0xFF182131) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF172033);
    final mutedTextColor = isDark ? const Color(0xFFADB5C4) : Colors.grey.shade600;
    final iconColor = isDark ? const Color(0xFFE8B85C) : const Color(0xFF172033);
    final accentColor = const Color(0xFFE8B85C);
    final primaryBtnColor = isDark ? accentColor : const Color(0xFF172033);
    final primaryBtnTextColor = isDark ? const Color(0xFF172033) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        iconTheme: IconThemeData(
          color: textColor,
        ),
        title: Text(
          'Tambah Transaksi',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            20,
            10,
            20,
            30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================================================
              // HEADER
              // ==================================================

              Text(
                'Catat Transaksi',
                style: TextStyle(
                  color: textColor,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Masukkan detail transaksi kamu.',
                style: TextStyle(
                  color: mutedTextColor,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 25),

              // ==================================================
              // JENIS TRANSAKSI
              // ==================================================

              Text(
                'Jenis transaksi',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 9),

              Row(
                children: [
                  Expanded(
                    child: _typeButton(
                      title: 'Pemasukan',
                      icon: Icons.south_west_rounded,
                      selected: isIncome,
                      color: AppTokens.incomeColor(context),
                      onTap: () {
                        setState(() {
                          isIncome = true;
                        });
                      },
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: _typeButton(
                      title: 'Pengeluaran',
                      icon: Icons.north_east_rounded,
                      selected: !isIncome,
                      color: AppTokens.expenseColor(context),
                      onTap: () {
                        setState(() {
                          isIncome = false;

                          if (selectedCategory == 'Pemasukan') {
                            selectedCategory = 'Makanan';
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // ==================================================
              // NAMA TRANSAKSI
              // ==================================================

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
                textCapitalization: TextCapitalization.sentences,
                style: TextStyle(color: textColor),
                decoration: inputDecoration(
                  'Contoh: Makan siang',
                  Icons.edit_note_rounded,
                ),
              ),

              const SizedBox(height: 18),

              // ==================================================
              // NOMINAL
              // ==================================================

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
                inputFormatters: [
                  _RupiahInputFormatter(),
                ],
                decoration: inputDecoration(
                  'Contoh: 50.000',
                  Icons.payments_outlined,
                  prefix: 'Rp ',
                ),
              ),

              const SizedBox(height: 18),

              // ==================================================
              // TANGGAL
              // ==================================================

              Text(
                'Tanggal transaksi',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              InkWell(
                onTap: selectTransactionDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month_rounded,
                        color: iconColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          formatDate(selectedDate),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: mutedTextColor,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ==================================================
              // KANTONG SUMBER / TUJUAN
              // ==================================================

              Text(
                isIncome ? 'Masuk ke kantong' : 'Sumber kantong',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                ),
                child: DropdownButtonFormField<String>(
                  initialValue: PocketService.pockets.any(
                    (p) => p.id == selectedPocketId,
                  )
                      ? selectedPocketId
                      : PocketService.mainPocketId,
                  dropdownColor: cardColor,
                  iconEnabledColor: textColor,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.account_balance_wallet_outlined,
                      color: iconColor,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 15,
                    ),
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
                          const SizedBox(width: 10),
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
                    setState(() {
                      selectedPocketId = value;
                    });
                  },
                ),
              ),

              const SizedBox(height: 18),

              // ==================================================
              // KATEGORI
              // ==================================================

              if (!isIncome) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Kategori',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: showAddCategoryDialog,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      icon: Icon(
                        Icons.add_rounded,
                        size: 16,
                        color: iconColor,
                      ),
                      label: Text(
                        'Tambah Kategori',
                        style: TextStyle(
                          color: iconColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: categories.any((c) => c['name'] == selectedCategory)
                          ? selectedCategory
                          : categories.first['name'].toString(),
                      isExpanded: true,
                      dropdownColor: cardColor,
                      iconEnabledColor: textColor,
                      items: categories.map(
                        (category) {
                          return DropdownMenuItem<String>(
                            value: category['name'].toString(),
                            child: Row(
                              children: [
                                Icon(
                                  category['icon'],
                                  size: 19,
                                  color: iconColor,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  category['name'].toString(),
                                  style: TextStyle(color: textColor),
                                ),
                              ],
                            ),
                          );
                        },
                      ).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() {
                          selectedCategory = value;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                if (CategoryService.customCategories.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Kategori custom (tekan ikon silang untuk menghapus):',
                    style: TextStyle(
                      color: AppTokens.textMuted(context),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CategoryService.customCategories.map((cat) {
                      final name = cat['name'].toString();
                      final isSelected = selectedCategory == name;
                      return InputChip(
                        label: Text(
                          name,
                          style: TextStyle(
                            color: isSelected
                                ? AppTokens.primaryBtnFg(context)
                                : textColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppTokens.primaryBtnBg(context),
                        backgroundColor: cardColor,
                        deleteIcon: Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: isSelected
                              ? AppTokens.primaryBtnFg(context)
                              : AppTokens.textMuted(context),
                        ),
                        deleteButtonTooltipMessage: 'Hapus kategori $name',
                        onPressed: () {
                          setState(() {
                            selectedCategory = name;
                          });
                        },
                        onDeleted: () => deleteCustomCategory(name),
                      );
                    }).toList(),
                  ),
                ],
              ],

              const SizedBox(height: 30),

              // ==================================================
              // BUTTON
              // ==================================================

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: saveTransaction,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBtnColor,
                    foregroundColor: primaryBtnTextColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(
                    Icons.check_rounded,
                  ),
                  label: const Text(
                    'Simpan Transaksi',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TYPE BUTTON
  // ============================================================

  Widget _typeButton({
    required String title,
    required IconData icon,
    required bool selected,
    required Color color,
    required VoidCallback onTap,
  }) {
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
            padding: const EdgeInsets.symmetric(vertical: 14),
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
                  size: 18,
                  color: selected ? color : mutedTextColor,
                ),
                const SizedBox(width: 7),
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

// ================================================================
// RUPIAH INPUT FORMATTER
// ================================================================

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );

    if (digits.isEmpty) {
      return const TextEditingValue();
    }

    final number = int.tryParse(digits);

    if (number == null) {
      return oldValue;
    }

    final formatted = number.toString().replaceAllMapped(
          RegExp(
            r'\B(?=(\d{3})+(?!\d))',
          ),
          (match) => '.',
        );

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  const _AddCategoryDialog();

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final TextEditingController _categoryController = TextEditingController();
  String _selectedIconKey = 'category';

  @override
  void dispose() {
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = AppTokens.cardBg(context);
    final inputBgColor = isDark ? AppTokens.darkInput : Colors.grey.shade100;
    final textColor = AppTokens.textPrimary(context);
    final mutedTextColor = AppTokens.textMuted(context);
    final iconColor = AppTokens.accentOrNavy(context);
    final primaryBtnColor = AppTokens.primaryBtnBg(context);
    final primaryBtnTextColor = AppTokens.primaryBtnFg(context);
    final iconOptions = CategoryService.iconOptions;

    return AlertDialog(
      backgroundColor: cardColor,
      title: Text(
        'Tambah Kategori',
        style: TextStyle(
          color: textColor,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.of(context).size.height * 0.55,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _categoryController,
                textCapitalization: TextCapitalization.words,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  labelText: 'Nama Kategori',
                  labelStyle: TextStyle(color: mutedTextColor),
                  hintText: 'Contoh: Investasi',
                  hintStyle: TextStyle(color: mutedTextColor),
                  prefixIcon: Icon(
                    Icons.category_outlined,
                    color: iconColor,
                  ),
                  filled: true,
                  fillColor: inputBgColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pilih Icon',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: iconOptions.entries.map((entry) {
                  final key = entry.key;
                  final icon = entry.value;
                  final selected = _selectedIconKey == key;

                  return Semantics(
                    button: true,
                    selected: selected,
                    label: 'Ikon $key',
                    child: Tooltip(
                      message: key,
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppTokens.radiusMd),
                        onTap: () {
                          setState(() {
                            _selectedIconKey = key;
                          });
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: selected
                                ? AppTokens.gold.withValues(alpha: 0.20)
                                : inputBgColor,
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusMd),
                            border: Border.all(
                              color: selected
                                  ? AppTokens.gold
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            icon,
                            color: selected ? AppTokens.gold : mutedTextColor,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(
            'Batal',
            style: TextStyle(color: mutedTextColor),
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryBtnColor,
            foregroundColor: primaryBtnTextColor,
          ),
          onPressed: () async {
            final name = _categoryController.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Nama kategori belum diisi.')),
              );
              return;
            }

            final success = await CategoryService.addCategory(
              name,
              iconKey: _selectedIconKey,
            );
            if (!success) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Kategori sudah ada.')),
              );
              return;
            }

            if (!context.mounted) return;
            Navigator.pop(context, true);
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}