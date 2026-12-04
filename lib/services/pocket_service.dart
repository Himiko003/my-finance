import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pocket_model.dart';
import 'transaction_service.dart';

class PocketService {
  static const String mainPocketId = 'main';
  static const String _pocketsStorageKey = 'pockets_v1';
  static const String _transfersStorageKey = 'pocket_transfers_v1';

  static final List<PocketModel> pockets = [];
  static final List<PocketTransferRecord> transfers = [];

  static const Map<String, IconData> iconOptions = {
    'wallet': Icons.account_balance_wallet_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'food': Icons.restaurant_rounded,
    'receipt': Icons.receipt_long_rounded,
    'savings': Icons.savings_rounded,
    'travel': Icons.flight_rounded,
    'health': Icons.medical_services_rounded,
    'home': Icons.home_rounded,
  };

  static IconData getIcon(String key) {
    return iconOptions[key] ?? Icons.account_balance_wallet_rounded;
  }

  static void _ensureMainPocket() {
    final hasMain = pockets.any((p) => p.id == mainPocketId);
    if (!hasMain) {
      pockets.insert(
        0,
        const PocketModel(
          id: mainPocketId,
          name: 'Kantong Utama',
          iconKey: 'wallet',
          isMain: true,
        ),
      );
    }
  }

  static Future<void> loadPockets() async {
    final prefs = await SharedPreferences.getInstance();

    pockets.clear();
    final pocketsJson = prefs.getString(_pocketsStorageKey);
    if (pocketsJson != null && pocketsJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(pocketsJson);
        pockets.addAll(
          decoded.map(
            (e) => PocketModel.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      } catch (_) {
        pockets.clear();
      }
    }
    _ensureMainPocket();

    transfers.clear();
    final transfersJson = prefs.getString(_transfersStorageKey);
    if (transfersJson != null && transfersJson.isNotEmpty) {
      try {
        final List<dynamic> decoded = jsonDecode(transfersJson);
        transfers.addAll(
          decoded.map(
            (e) => PocketTransferRecord.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
      } catch (_) {
        transfers.clear();
      }
    }
  }

  static Future<void> _savePockets() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _pocketsStorageKey,
      jsonEncode(pockets.map((p) => p.toJson()).toList()),
    );
  }

  static Future<void> _saveTransfers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _transfersStorageKey,
      jsonEncode(transfers.map((t) => t.toJson()).toList()),
    );
  }

  static PocketModel getPocketById(String pocketId) {
    _ensureMainPocket();
    for (final pocket in pockets) {
      if (pocket.id == pocketId) return pocket;
    }
    return pockets.firstWhere((p) => p.id == mainPocketId);
  }

  /// Calculates current balance for [pocketId] from its transferDelta and
  /// all transactions assigned to it.
  static double getPocketBalance(String pocketId) {
    final pocket = getPocketById(pocketId);
    double balance = pocket.transferDelta;

    for (final tx in TransactionService.transactions) {
      final effectivePocketId = pockets.any((p) => p.id == tx.pocketId)
          ? tx.pocketId
          : mainPocketId;
      if (effectivePocketId == pocket.id) {
        balance += tx.isIncome ? tx.amount : -tx.amount;
      }
    }

    return balance;
  }

  static Future<PocketModel?> addPocket({
    required String name,
    String iconKey = 'wallet',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;

    final exists = pockets.any(
      (p) => p.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (exists) return null;

    final pocket = PocketModel(
      id: 'pocket_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      iconKey: iconKey,
      isMain: false,
    );
    pockets.add(pocket);
    await _savePockets();
    return pocket;
  }

  static Future<bool> updatePocket({
    required String id,
    required String name,
    required String iconKey,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;

    final index = pockets.indexWhere((p) => p.id == id);
    if (index == -1) return false;

    final duplicate = pockets.any(
      (p) => p.id != id && p.name.toLowerCase() == trimmed.toLowerCase(),
    );
    if (duplicate) return false;

    pockets[index] = pockets[index].copyWith(
      name: trimmed,
      iconKey: iconKey,
    );
    await _savePockets();
    return true;
  }

  /// Deletes a custom pocket and moves any net transferDelta & transactions
  /// back to Kantong Utama so total balance stays consistent.
  static Future<bool> deletePocket(String id) async {
    if (id == mainPocketId) return false;

    final index = pockets.indexWhere((p) => p.id == id);
    if (index == -1) return false;

    final removed = pockets.removeAt(index);

    if (removed.transferDelta != 0) {
      final mainIndex = pockets.indexWhere((p) => p.id == mainPocketId);
      if (mainIndex != -1) {
        pockets[mainIndex] = pockets[mainIndex].copyWith(
          transferDelta: pockets[mainIndex].transferDelta + removed.transferDelta,
        );
      }
    }

    final toReassign = TransactionService.transactions
        .where((tx) => tx.pocketId == id)
        .toList();
    for (final tx in toReassign) {
      await TransactionService.updateTransaction(
        tx.copyWith(pocketId: mainPocketId),
      );
    }

    await _savePockets();
    return true;
  }

  /// Transfers [amount] from [fromId] to [toId]. Returns null on success,
  /// or an Indonesian error message if invalid.
  static Future<String?> transferBetweenPockets({
    required String fromId,
    required String toId,
    required double amount,
    String note = '',
  }) async {
    if (fromId == toId) {
      return 'Kantong asal dan tujuan harus berbeda.';
    }
    if (amount <= 0) {
      return 'Nominal pindah dana harus lebih dari 0.';
    }

    final fromIndex = pockets.indexWhere((p) => p.id == fromId);
    final toIndex = pockets.indexWhere((p) => p.id == toId);
    if (fromIndex == -1 || toIndex == -1) {
      return 'Kantong tidak ditemukan.';
    }

    final available = getPocketBalance(fromId);
    if (amount > available) {
      return 'Saldo kantong asal tidak mencukupi.';
    }

    pockets[fromIndex] = pockets[fromIndex].copyWith(
      transferDelta: pockets[fromIndex].transferDelta - amount,
    );
    pockets[toIndex] = pockets[toIndex].copyWith(
      transferDelta: pockets[toIndex].transferDelta + amount,
    );

    transfers.insert(
      0,
      PocketTransferRecord(
        id: 'trf_${DateTime.now().millisecondsSinceEpoch}',
        fromPocketId: fromId,
        toPocketId: toId,
        fromPocketName: pockets[fromIndex].name,
        toPocketName: pockets[toIndex].name,
        amount: amount,
        note: note.trim(),
        date: DateTime.now(),
      ),
    );

    await _savePockets();
    await _saveTransfers();
    return null;
  }
}
