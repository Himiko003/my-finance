import 'package:flutter/material.dart';

import '../models/pocket_model.dart';
import '../services/pocket_service.dart';
import '../services/transaction_service.dart';
import '../theme/app_tokens.dart';
import '../utils/rupiah_input_formatter.dart';
import 'add_transaction.dart';

class PocketsScreen extends StatefulWidget {
  const PocketsScreen({super.key});

  @override
  State<PocketsScreen> createState() => _PocketsScreenState();
}

class _PocketsScreenState extends State<PocketsScreen> {
  String _formatRupiah(double amount) {
    final isNegative = amount < 0;
    final value = amount.abs().toInt().toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = value.length - 1; i >= 0; i--) {
      buffer.write(value[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    final formatted = buffer.toString().split('').reversed.join('');
    return isNegative ? '-Rp $formatted' : 'Rp $formatted';
  }

  double? _parseRupiah(String value) {
    final digits = value.replaceAll('.', '').trim();
    if (digits.isEmpty) return null;
    return double.tryParse(digits);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month - 1]} ${date.year}, $hh:$mm';
  }

  Future<void> _showPocketDialog({PocketModel? existing}) async {
    final cardColor = AppTokens.cardBg(context);
    final inputBg = AppTokens.inputBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedColor = AppTokens.textMuted(context);
    final primaryBtnBg = AppTokens.primaryBtnBg(context);
    final primaryBtnFg = AppTokens.primaryBtnFg(context);
    final iconColor = AppTokens.accentOrNavy(context);

    final nameController = TextEditingController(text: existing?.name ?? '');
    String selectedIcon = existing?.iconKey ?? 'wallet';

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (modalContext, setDialogState) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: Text(
                existing == null ? 'Buat Kantong Baru' : 'Edit Kantong',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 420,
                  maxHeight: MediaQuery.of(modalContext).size.height * 0.52,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: nameController,
                        textCapitalization: TextCapitalization.words,
                        style: TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: 'Nama Kantong',
                          labelStyle: TextStyle(color: mutedColor),
                          hintText: 'Contoh: Belanja Bulanan',
                          hintStyle: TextStyle(color: mutedColor),
                          filled: true,
                          fillColor: inputBg,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusMd),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Pilih Ikon',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: PocketService.iconOptions.entries.map((entry) {
                          final selected = selectedIcon == entry.key;
                          return Semantics(
                            button: true,
                            selected: selected,
                            label: 'Ikon ${entry.key}',
                            child: Tooltip(
                              message: entry.key,
                              child: InkWell(
                                borderRadius:
                                    BorderRadius.circular(AppTokens.radiusSm),
                                onTap: () {
                                  setDialogState(() {
                                    selectedIcon = entry.key;
                                  });
                                },
                                child: Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppTokens.gold.withValues(alpha: 0.22)
                                        : inputBg,
                                    borderRadius:
                                        BorderRadius.circular(AppTokens.radiusSm),
                                    border: Border.all(
                                      color: selected
                                          ? AppTokens.gold
                                          : Colors.transparent,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Icon(
                                    entry.value,
                                    color: selected ? AppTokens.gold : iconColor,
                                    size: 20,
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
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text('Batal', style: TextStyle(color: mutedColor)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBtnBg,
                    foregroundColor: primaryBtnFg,
                  ),
                  onPressed: () async {
                    final name = nameController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama kantong belum diisi.'),
                        ),
                      );
                      return;
                    }

                    bool ok;
                    if (existing == null) {
                      final created = await PocketService.addPocket(
                        name: name,
                        iconKey: selectedIcon,
                      );
                      ok = created != null;
                    } else {
                      ok = await PocketService.updatePocket(
                        id: existing.id,
                        name: name,
                        iconKey: selectedIcon,
                      );
                    }

                    if (!ok) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Nama kantong sudah digunakan.'),
                        ),
                      );
                      return;
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();

    if (saved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _showTransferDialog({String? initialFromId}) async {
    final pockets = PocketService.pockets;
    if (pockets.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Buat minimal 2 kantong untuk melakukan pindah dana.'),
        ),
      );
      return;
    }

    final cardColor = AppTokens.cardBg(context);
    final inputBg = AppTokens.inputBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedColor = AppTokens.textMuted(context);
    final primaryBtnBg = AppTokens.primaryBtnBg(context);
    final primaryBtnFg = AppTokens.primaryBtnFg(context);

    String fromId = initialFromId ?? pockets.first.id;
    String toId = pockets.firstWhere((p) => p.id != fromId).id;

    final amountController = TextEditingController();
    final noteController = TextEditingController();

    final transferred = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (modalContext, setDialogState) {
            final available = PocketService.getPocketBalance(fromId);

            return AlertDialog(
              backgroundColor: cardColor,
              title: Text(
                'Pindah Dana',
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dari Kantong',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: fromId,
                      dropdownColor: cardColor,
                      iconEnabledColor: textColor,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: pockets.map((p) {
                        return DropdownMenuItem<String>(
                          value: p.id,
                          child: Text(
                            p.name,
                            style: TextStyle(color: textColor, fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          fromId = value;
                          if (toId == fromId) {
                            toId = pockets.firstWhere((p) => p.id != fromId).id;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Saldo tersedia: ${_formatRupiah(available)}',
                      style: TextStyle(color: mutedColor, fontSize: 11),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Ke Kantong',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: toId,
                      dropdownColor: cardColor,
                      iconEnabledColor: textColor,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      items: pockets
                          .where((p) => p.id != fromId)
                          .map((p) {
                        return DropdownMenuItem<String>(
                          value: p.id,
                          child: Text(
                            p.name,
                            style: TextStyle(color: textColor, fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setDialogState(() {
                          toId = value;
                        });
                      },
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: textColor),
                      inputFormatters: [RupiahInputFormatter()],
                      decoration: InputDecoration(
                        labelText: 'Nominal',
                        labelStyle: TextStyle(color: mutedColor),
                        prefixText: 'Rp ',
                        prefixStyle: const TextStyle(
                          color: AppTokens.gold,
                          fontWeight: FontWeight.w700,
                        ),
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: noteController,
                      style: TextStyle(color: textColor),
                      decoration: InputDecoration(
                        labelText: 'Catatan (opsional)',
                        labelStyle: TextStyle(color: mutedColor),
                        filled: true,
                        fillColor: inputBg,
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text('Batal', style: TextStyle(color: mutedColor)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBtnBg,
                    foregroundColor: primaryBtnFg,
                  ),
                  onPressed: () async {
                    final amount = _parseRupiah(amountController.text) ?? 0;
                    final error = await PocketService.transferBetweenPockets(
                      fromId: fromId,
                      toId: toId,
                      amount: amount,
                      note: noteController.text,
                    );

                    if (error != null) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                      return;
                    }

                    if (dialogContext.mounted) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Pindahkan'),
                ),
              ],
            );
          },
        );
      },
    );

    amountController.dispose();
    noteController.dispose();

    if (transferred == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dana berhasil dipindahkan.')),
      );
    }
  }

  Future<void> _confirmDeletePocket(PocketModel pocket) async {
    final cardColor = AppTokens.cardBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedColor = AppTokens.textMuted(context);
    final dangerColor = AppTokens.expenseColor(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            'Hapus kantong?',
            style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Kantong "${pocket.name}" akan dihapus. Saldo dan transaksi di dalamnya akan dikembalikan ke Kantong Utama.',
            style: TextStyle(color: mutedColor, fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Batal', style: TextStyle(color: mutedColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: dangerColor,
                foregroundColor:
                    AppTokens.isDark(context) ? AppTokens.navy : Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await PocketService.deletePocket(pocket.id);
      if (mounted) {
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kantong "${pocket.name}" dihapus.')),
        );
      }
    }
  }

  Future<void> _addTransactionInPocket(PocketModel pocket) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransaction(initialPocketId: pocket.id),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final bgColor = AppTokens.pageBg(context);
    final cardColor = AppTokens.cardBg(context);
    final textColor = AppTokens.textPrimary(context);
    final mutedColor = AppTokens.textMuted(context);
    final primaryBtnBg = AppTokens.primaryBtnBg(context);
    final primaryBtnFg = AppTokens.primaryBtnFg(context);

    final pockets = PocketService.pockets;
    final transfers = PocketService.transfers;
    final totalBalance = TransactionService.totalBalance;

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
                Icons.account_balance_wallet_rounded,
                color: AppTokens.appBarBadgeFg(context),
                size: 20,
              ),
            ),
            const SizedBox(width: 11),
            Text(
              'Kantong',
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            Text(
              'Atur Kantongmu',
              style: TextStyle(
                color: textColor,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Pisahkan saldo sesuai kebutuhan seperti di Bank Jago.',
              style: TextStyle(
                color: mutedColor,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 18),

            // HERO SUMMARY CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? AppTokens.darkCard : AppTokens.navy,
                borderRadius: BorderRadius.circular(AppTokens.radiusHero),
                border: isDark
                    ? Border.all(color: AppTokens.gold.withValues(alpha: 0.35))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'TOTAL SALDO KANTONG',
                        style: TextStyle(
                          color: AppTokens.textMutedOnNavy,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        '${pockets.length} kantong aktif',
                        style: const TextStyle(
                          color: AppTokens.textMutedOnNavy,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _formatRupiah(totalBalance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: pockets.length >= 2
                          ? () => _showTransferDialog()
                          : () => _showPocketDialog(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTokens.gold,
                        foregroundColor: AppTokens.navy,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusMd),
                        ),
                      ),
                      icon: Icon(
                        pockets.length >= 2
                            ? Icons.swap_horiz_rounded
                            : Icons.add_rounded,
                        size: 20,
                      ),
                      label: Text(
                        pockets.length >= 2
                            ? 'Pindah Dana Antar Kantong'
                            : 'Buat Kantong Kedua untuk Pindah Dana',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text(
              'Daftar Kantong',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            ...pockets.map((pocket) {
              final balance = PocketService.getPocketBalance(pocket.id);
              final isNegative = balance < 0;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                  border: pocket.isMain
                      ? Border.all(
                          color: AppTokens.gold.withValues(alpha: 0.45),
                          width: 1.2,
                        )
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: AppTokens.accentOrNavy(context)
                                .withValues(alpha: isDark ? 0.18 : 0.10),
                            borderRadius:
                                BorderRadius.circular(AppTokens.radiusSm),
                          ),
                          child: Icon(
                            PocketService.getIcon(pocket.iconKey),
                            color: AppTokens.accentOrNavy(context),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      pocket.name,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (pocket.isMain) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppTokens.gold
                                            .withValues(alpha: 0.20),
                                        borderRadius: BorderRadius.circular(
                                          AppTokens.radiusSm,
                                        ),
                                      ),
                                      child: Text(
                                        'Utama',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatRupiah(balance),
                                style: TextStyle(
                                  color: isNegative
                                      ? AppTokens.expenseColor(context)
                                      : textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!pocket.isMain)
                          PopupMenuButton<String>(
                            tooltip: 'Opsi kantong',
                            color: cardColor,
                            icon: Icon(
                              Icons.more_vert_rounded,
                              color: mutedColor,
                            ),
                            onSelected: (value) {
                              if (value == 'edit') {
                                _showPocketDialog(existing: pocket);
                              } else if (value == 'delete') {
                                _confirmDeletePocket(pocket);
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined,
                                        size: 19, color: textColor),
                                    const SizedBox(width: 10),
                                    Text('Edit',
                                        style: TextStyle(color: textColor)),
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
                                      color: AppTokens.expenseColor(context),
                                    ),
                                    const SizedBox(width: 10),
                                    Text('Hapus',
                                        style: TextStyle(color: textColor)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _addTransactionInPocket(pocket),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 44),
                              foregroundColor: textColor,
                              side: BorderSide(
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey.shade300,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppTokens.radiusMd),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded, size: 17),
                            label: const Text(
                              'Catat',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        if (pockets.length >= 2) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _showTransferDialog(initialFromId: pocket.id),
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(0, 44),
                                backgroundColor: primaryBtnBg,
                                foregroundColor: primaryBtnFg,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppTokens.radiusMd),
                                ),
                              ),
                              icon:
                                  const Icon(Icons.swap_horiz_rounded, size: 17),
                              label: const Text(
                                'Pindah',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            Text(
              'Riwayat Pindah Dana',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),

            if (transfers.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 20,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(AppTokens.radiusLg),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 36,
                      color: mutedColor,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Belum ada riwayat pindah dana',
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pindahkan saldo antar kantong untuk mengatur alokasi dana.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: mutedColor, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...transfers.take(10).map((item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTokens.accentOrNavy(context)
                              .withValues(alpha: isDark ? 0.18 : 0.10),
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusSm),
                        ),
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: AppTokens.accentOrNavy(context),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.fromPocketName} -> ${item.toPocketName}',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.note.isNotEmpty
                                  ? '${item.note} • ${_formatDate(item.date)}'
                                  : _formatDate(item.date),
                              style: TextStyle(color: mutedColor, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _formatRupiah(item.amount),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Buat Kantong Baru',
        onPressed: () => _showPocketDialog(),
        backgroundColor: primaryBtnBg,
        foregroundColor: primaryBtnFg,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Buat Kantong',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
