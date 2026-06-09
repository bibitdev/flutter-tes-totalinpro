/// Model yang merepresentasikan satu data transaksi untuk Task 2.
class TransactionModel {
  final int id;
  final String date; // Format: YYYY-MM-DD
  final String sequenceNumber; // Format: MSK/YYMM/XXXX

  const TransactionModel({
    required this.id,
    required this.date,
    required this.sequenceNumber,
  });

  /// Factory constructor dari Map (hasil query SQLite).
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as int,
      date: map['date'] as String,
      sequenceNumber: map['sequence_number'] as String,
    );
  }

  /// Konversi ke Map (untuk INSERT ke SQLite).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'sequence_number': sequenceNumber,
    };
  }

  @override
  String toString() =>
      'TransactionModel(id: $id, date: $date, sequenceNumber: $sequenceNumber)';
}
