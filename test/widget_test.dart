import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/app/theme/app_theme.dart';
import 'package:fintrack/widgets/state_views.dart';

void main() {
  testWidgets('FinTrackEmptyView renders title, subtitle, and action button',
      (WidgetTester tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: FinTrackEmptyView(
            icon: Icons.receipt_long_outlined,
            title: 'Belum Ada Transaksi',
            subtitle: 'Mulai catat keuanganmu hari ini.',
            actionLabel: 'Tambah Transaksi',
            onAction: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.text('Belum Ada Transaksi'), findsOneWidget);
    expect(find.text('Mulai catat keuanganmu hari ini.'), findsOneWidget);

    await tester.tap(find.text('Tambah Transaksi'));
    expect(tapped, isTrue);
  });
}
