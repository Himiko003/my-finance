import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:test_flutter/main.dart';
import 'package:test_flutter/models/transaction_model.dart';
import 'package:test_flutter/screens/add_transaction.dart';
import 'package:test_flutter/screens/financial_calendar.dart';
import 'package:test_flutter/screens/pockets_screen.dart';
import 'package:test_flutter/screens/statistics.dart';
import 'package:test_flutter/screens/transaction_history.dart';
import 'package:test_flutter/services/transaction_service.dart';
import 'package:test_flutter/services/budget_service.dart';
import 'package:test_flutter/services/category_service.dart';
import 'package:test_flutter/services/notification_service.dart';
import 'package:test_flutter/services/pocket_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TransactionService.loadTransactions();
    await BudgetService.loadBudgets();
    await CategoryService.loadCategories();
    await PocketService.loadPockets();
    NotificationService.resetForTesting();
  });

  testWidgets('MyFinanceApp smoke test & dashboard renders properly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyFinanceApp());
    expect(find.text('Menyiapkan ringkasan keuangan...'), findsOneWidget);

    await tester.pumpAndSettle();

    // Verify app title and time-based greeting render after splash transition
    expect(find.text('MyFinance'), findsOneWidget);
    final hasGreeting = find.text('Selamat Pagi').evaluate().isNotEmpty ||
        find.text('Selamat Siang').evaluate().isNotEmpty ||
        find.text('Selamat Sore').evaluate().isNotEmpty ||
        find.text('Selamat Malam').evaluate().isNotEmpty;
    expect(hasGreeting, isTrue);
    expect(find.text('TOTAL SALDO'), findsOneWidget);
    expect(find.text('Akses Cepat'), findsOneWidget);

    // Verify notification icon is present in AppBar
    expect(find.byTooltip('Auto Detect Transaksi'), findsOneWidget);

    // Verify theme toggle icon exists
    expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
  });

  testWidgets('TransactionHistory supports search and filter reset', (WidgetTester tester) async {
    final now = DateTime.now();
    await TransactionService.addTransaction(
      TransactionModel(
        id: 't1',
        title: 'Kopi Susu',
        category: 'Makanan',
        amount: 25000,
        isIncome: false,
        date: now,
      ),
    );
    await TransactionService.addTransaction(
      TransactionModel(
        id: 't2',
        title: 'Gaji Bulanan',
        category: 'Pemasukan',
        amount: 5000000,
        isIncome: true,
        date: now,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: TransactionHistory()));
    await tester.pumpAndSettle();

    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Gaji Bulanan'), findsOneWidget);

    // Search for "Kopi"
    await tester.enterText(find.byType(TextField), 'Kopi');
    await tester.pumpAndSettle();
    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Gaji Bulanan'), findsNothing);

    // Search for non-existent item -> shows filtered empty state & reset button
    await tester.enterText(find.byType(TextField), 'TidakAda');
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada transaksi yang cocok'), findsOneWidget);

    await tester.ensureVisible(find.text('Tampilkan Semua'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tampilkan Semua'));
    await tester.pumpAndSettle();
    expect(find.text('Kopi Susu'), findsOneWidget);
    expect(find.text('Gaji Bulanan'), findsOneWidget);
  });

  testWidgets('Statistics month selector switches between months', (WidgetTester tester) async {
    final now = DateTime.now();
    final prevMonth = DateTime(now.year, now.month - 1, 15);

    await TransactionService.addTransaction(
      TransactionModel(
        id: 'cur',
        title: 'Nonton Bioskop',
        category: 'Hiburan',
        amount: 200000,
        isIncome: false,
        date: now,
      ),
    );
    await TransactionService.addTransaction(
      TransactionModel(
        id: 'prev',
        title: 'Vitamin',
        category: 'Kesehatan',
        amount: 75000,
        isIncome: false,
        date: prevMonth,
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: Statistics()));
    await tester.pumpAndSettle();

    expect(find.text('Hiburan'), findsWidgets);
    expect(find.text('Kesehatan'), findsNothing);

    // Navigate to previous month
    await tester.tap(find.byTooltip('Bulan sebelumnya'));
    await tester.pumpAndSettle();

    expect(find.text('Kesehatan'), findsWidgets);
    expect(find.text('Hiburan'), findsNothing);
  });

  testWidgets('Dashboard recent transaction tap opens action sheet', (WidgetTester tester) async {
    await TransactionService.addTransaction(
      TransactionModel(
        id: 'dash-1',
        title: 'Sarapan Pagi',
        category: 'Makanan',
        amount: 20000,
        isIncome: false,
        date: DateTime.now(),
      ),
    );

    await tester.pumpWidget(const MyFinanceApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Sarapan Pagi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sarapan Pagi'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Transaksi'), findsOneWidget);
    expect(find.text('Hapus Transaksi'), findsOneWidget);
  });

  testWidgets('FinancialCalendar supports adding and acting on transactions', (WidgetTester tester) async {
    await TransactionService.addTransaction(
      TransactionModel(
        id: 'cal-1',
        title: 'Parkir Motor',
        category: 'Transportasi',
        amount: 5000,
        isIncome: false,
        date: DateTime.now(),
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: FinancialCalendar()));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Tambah Transaksi pada Tanggal Ini'), findsOneWidget);
    expect(find.text('Parkir Motor'), findsOneWidget);

    await tester.ensureVisible(find.text('Parkir Motor'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Parkir Motor'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Transaksi'), findsOneWidget);
    expect(find.text('Hapus Transaksi'), findsOneWidget);
  });

  testWidgets('PocketService & PocketsScreen support pockets and transfers', (WidgetTester tester) async {
    await TransactionService.addTransaction(
      TransactionModel(
        id: 'inc-1',
        title: 'Gaji',
        category: 'Pemasukan',
        amount: 1000000,
        isIncome: true,
        date: DateTime.now(),
        pocketId: PocketService.mainPocketId,
      ),
    );

    final belanja = await PocketService.addPocket(
      name: 'Belanja',
      iconKey: 'shopping',
    );
    expect(belanja, isNotNull);

    final err = await PocketService.transferBetweenPockets(
      fromId: PocketService.mainPocketId,
      toId: belanja!.id,
      amount: 300000,
      note: 'Alokasi bulanan',
    );
    expect(err, isNull);
    expect(PocketService.getPocketBalance(belanja.id), 300000);

    await TransactionService.addTransaction(
      TransactionModel(
        id: 'exp-1',
        title: 'Beli Sayur',
        category: 'Belanja',
        amount: 50000,
        isIncome: false,
        date: DateTime.now(),
        pocketId: belanja.id,
      ),
    );
    expect(PocketService.getPocketBalance(belanja.id), 250000);

    await tester.pumpWidget(const MaterialApp(home: PocketsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Kantong Utama'), findsOneWidget);
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Pindah Dana Antar Kantong'), findsOneWidget);
    expect(find.byTooltip('Buat Kantong Baru'), findsOneWidget);
  });

  testWidgets('AddTransaction Tambah Kategori dialog renders and adds category', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AddTransaction()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Tambah Kategori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Kategori'));
    await tester.pumpAndSettle();

    expect(find.text('Nama Kategori'), findsOneWidget);
    expect(find.text('Pilih Icon'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Nama Kategori'),
      'Investasi',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Investasi'), findsWidgets);
  });
}
