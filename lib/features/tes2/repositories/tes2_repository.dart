import '../../../models/transaction_model.dart';

/// Repository untuk Task 2 — menyediakan data transaksi.
///
/// Data disimpan tanpa nomor urut (hanya tanggal & id).
/// Nomor urut akan di-generate oleh controller sesuai aturan bisnis.
/// Urutan data = urutan input (bukan urutan tanggal).
class Tes2Repository {
  /// Data dummy: urutan list = urutan transaksi diinput ke sistem.
  /// ID mencerminkan urutan insert (ID kecil = transaksi lebih awal diinput).
  static const List<Map<String, dynamic>> _rawData = [
    {'id': 1, 'date': '2026-05-06'},
    {'id': 2, 'date': '2026-02-10'},
    {'id': 3, 'date': '2026-02-14'},
    {'id': 4, 'date': '2026-02-12'},
    {'id': 5, 'date': '2026-02-28'},
    {'id': 6, 'date': '2026-02-01'},
    {'id': 7, 'date': '2026-02-13'},
    {'id': 8, 'date': '2025-04-01'},
    {'id': 9, 'date': '2025-04-09'},
    {'id': 10, 'date': '2025-04-09'},
    {'id': 11, 'date': '2025-04-01'},
    {'id': 12, 'date': '2025-04-10'},
    {'id': 13, 'date': '2025-04-10'},
    {'id': 14, 'date': '2025-04-08'},
    {'id': 15, 'date': '2025-04-14'},
    {'id': 16, 'date': '2025-04-16'},
    {'id': 17, 'date': '2025-04-16'},
    {'id': 18, 'date': '2025-04-08'},
    {'id': 19, 'date': '2025-04-29'},
    {'id': 20, 'date': '2025-04-27'},
    {'id': 21, 'date': '2025-04-26'},
    {'id': 22, 'date': '2025-04-14'},
    {'id': 23, 'date': '2025-04-28'},
    {'id': 24, 'date': '2025-03-11'},
    {'id': 25, 'date': '2025-03-12'},
    {'id': 26, 'date': '2025-03-12'},
    {'id': 27, 'date': '2025-03-01'},
    {'id': 28, 'date': '2025-03-08'},
    {'id': 29, 'date': '2025-03-14'},
    {'id': 30, 'date': '2025-03-29'},
    {'id': 31, 'date': '2025-03-17'},
    {'id': 32, 'date': '2025-03-26'},
    {'id': 33, 'date': '2025-03-27'},
    {'id': 34, 'date': '2025-03-06'},
    {'id': 35, 'date': '2025-03-15'},
    {'id': 36, 'date': '2025-03-15'},
    {'id': 37, 'date': '2025-03-06'},
    {'id': 38, 'date': '2025-03-16'},
    {'id': 39, 'date': '2025-03-16'},
    {'id': 40, 'date': '2025-03-18'},
    {'id': 41, 'date': '2025-03-05'},
    {'id': 42, 'date': '2025-03-07'},
    {'id': 43, 'date': '2025-03-07'},
  ];

  /// Mengambil semua data transaksi mentah (tanpa nomor urut).
  /// Urutan kembalian = urutan input (berdasarkan id ascending).
  Future<List<Map<String, dynamic>>> getRawTransactions() async {
    // Simulasi async seperti query database sungguhan.
    await Future.delayed(const Duration(milliseconds: 300));

    // Urutkan berdasarkan id (urutan input), bukan tanggal.
    final sorted = List<Map<String, dynamic>>.from(_rawData)
      ..sort((a, b) => (a['id'] as int).compareTo(b['id'] as int));

    return sorted;
  }

  /// Menyimpan transaksi baru (hanya simulasi — mengembalikan data dummy baru).
  Future<TransactionModel> addTransaction({
    required String date,
    required String sequenceNumber,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Di implementasi nyata, ini INSERT ke SQLite lalu return row baru.
    return TransactionModel(
      id: _rawData.length + 1,
      date: date,
      sequenceNumber: sequenceNumber,
    );
  }
}
