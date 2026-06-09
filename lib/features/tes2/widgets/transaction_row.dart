import 'package:flutter/material.dart';
import '../../../models/transaction_model.dart';

/// Widget untuk menampilkan satu baris transaksi di tabel.
///
/// Contoh tampilan:
/// | 2026-02-10 | MSK/2602/0001 |
class TransactionRow extends StatelessWidget {
  final TransactionModel transaction;

  /// Warna baris bergantian (zebra striping) untuk keterbacaan.
  final bool isEven;

  const TransactionRow({
    super.key,
    required this.transaction,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: isEven
          ? Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
        child: Row(
          children: [
            // Kolom Tanggal
            Expanded(
              flex: 2,
              child: Text(
                transaction.date,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            // Kolom Nomor Urut
            Expanded(
              flex: 3,
              child: Text(
                transaction.sequenceNumber,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.w500,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
