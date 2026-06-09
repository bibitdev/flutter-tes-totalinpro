import '../../../models/transaction_model.dart';
import '../repositories/tes2_repository.dart';

/// Controller untuk Task 2.
///
/// Tanggung jawab:
/// - Memuat data dari [Tes2Repository]
/// - Generate nomor urut transaksi dengan format: MSK/YYMM/XXXX
/// - Nomor urut direset per bulan (per kombinasi YY+MM)
/// - Nomor urut mengikuti urutan input (id ascending), BUKAN urutan tanggal
/// - Menyimpan daftar transaksi yang sudah memiliki nomor urut
class Tes2Controller {
  final Tes2Repository _repository;

  Tes2Controller({Tes2Repository? repository})
      : _repository = repository ?? Tes2Repository();

  /// Memuat data dan meng-assign nomor urut ke setiap transaksi.
  ///
  /// Logika:
  /// 1. Ambil data dari repository (sudah urut berdasarkan id/input order).
  /// 2. Track counter per kunci bulan (format "YYMM").
  /// 3. Setiap transaksi di-assign nomor urut sesuai counter bulannya.
  Future<List<TransactionModel>> loadTransactionsWithSequence() async {
    // 1. Ambil data mentah urut berdasarkan input order (id asc).
    final rawList = await _repository.getRawTransactions();

    // 2. Map untuk menyimpan counter per bulan, kunci = "YYMM".
    final Map<String, int> monthCounter = {};

    // 3. Generate nomor urut untuk setiap transaksi.
    final List<TransactionModel> result = [];

    for (final raw in rawList) {
      final String date = raw['date'] as String;
      final int id = raw['id'] as int;

      // Parse tanggal: YYYY-MM-DD
      final parts = date.split('-');
      final String year = parts[0]; // "2026"
      final String month = parts[1]; // "02"

      // Ambil 2 digit tahun terakhir: "2026" → "26"
      final String yy = year.substring(2);

      // Kunci bulan untuk tracking counter: "2602" (Feb 2026)
      final String monthKey = '$yy$month';

      // Increment counter untuk bulan ini (mulai dari 1 jika belum ada).
      monthCounter[monthKey] = (monthCounter[monthKey] ?? 0) + 1;
      final int sequence = monthCounter[monthKey]!;

      // Format nomor urut 4 digit dengan leading zeros: 0001, 0002, dst.
      final String sequenceStr = sequence.toString().padLeft(4, '0');

      // Susun nomor urut final: MSK/YYMM/XXXX
      final String sequenceNumber = 'MSK/$monthKey/$sequenceStr';

      result.add(TransactionModel(
        id: id,
        date: date,
        sequenceNumber: sequenceNumber,
      ));
    }

    return result;
  }

  /// Generate nomor urut berikutnya untuk tanggal yang dipilih.
  /// Digunakan saat user ingin menambahkan transaksi baru.
  Future<String> generateNextSequenceNumber({
    required String date,
    required List<TransactionModel> existingTransactions,
  }) async {
    // Parse tanggal baru
    final parts = date.split('-');
    final String yy = parts[0].substring(2);
    final String mm = parts[1];
    final String monthKey = '$yy$mm';

    // Hitung berapa transaksi yang sudah ada di bulan yang sama
    final int existingCount = existingTransactions
        .where((t) {
          final tParts = t.date.split('-');
          final tYy = tParts[0].substring(2);
          final tMm = tParts[1];
          return '$tYy$tMm' == monthKey;
        })
        .length;

    final int nextSequence = existingCount + 1;
    final String sequenceStr = nextSequence.toString().padLeft(4, '0');
    return 'MSK/$monthKey/$sequenceStr';
  }
}
