import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fintrack/app/utils/formatters.dart';
import 'package:fintrack/data/models/category_model.dart';
import 'package:fintrack/data/models/transaction_model.dart';

/// Exports monthly financial transactions into a CSV file and triggers share sheet.
class CsvExportService {
  Future<File> exportTransactionsToCsv({
    required List<TransactionModel> transactions,
    required Map<String, CategoryModel> categoryMap,
    required DateTime month,
  }) async {
    final rows = <List<dynamic>>[
      [
        'Tanggal',
        'Jenis',
        'Kategori',
        'Deskripsi',
        'Nominal (IDR)',
      ],
    ];

    for (final tx in transactions) {
      final categoryName = categoryMap[tx.categoryId]?.name ?? 'Lainnya';
      rows.add([
        AppFormatters.formatShortDate(tx.date),
        tx.isIncome ? 'Pemasukan' : 'Pengeluaran',
        categoryName,
        tx.description.isEmpty ? '-' : tx.description,
        tx.amount,
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);
    final dir = await getApplicationDocumentsDirectory();
    final monthTag =
        '${month.year}_${month.month.toString().padLeft(2, '0')}';
    final file = File('${dir.path}/fintrack_laporan_$monthTag.csv');
    await file.writeAsString(csvData);
    return file;
  }

  Future<void> shareCsvFile(File file, DateTime month) async {
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'Laporan Keuangan FinTrack - ${AppFormatters.formatMonthYear(month)}',
      text: 'Berikut laporan keuangan FinTrack bulan ${AppFormatters.formatMonthYear(month)}.',
    );
  }
}
