import 'package:flutter/material.dart';
import '../../../models/transaction_model.dart';
import '../controllers/tes2_controller.dart';
import '../widgets/transaction_row.dart';

/// Halaman utama Task 2 — Nomor Urut Transaksi per Bulan.
///
/// Fitur:
/// - Menampilkan daftar transaksi beserta nomor urut yang di-generate otomatis
/// - Nomor urut direset per bulan dengan format MSK/YYMM/XXXX
/// - Tombol "Simpan Nomor" untuk menambahkan transaksi baru
/// - Pilih tanggal lalu sistem otomatis generate nomor urut berikutnya
class Tes2Page extends StatefulWidget {
  const Tes2Page({super.key});

  @override
  State<Tes2Page> createState() => _Tes2PageState();
}

class _Tes2PageState extends State<Tes2Page> {
  final Tes2Controller _controller = Tes2Controller();

  late Future<List<TransactionModel>> _transactionsFuture;

  /// Daftar transaksi yang sudah dimuat (untuk keperluan add transaction).
  List<TransactionModel> _loadedTransactions = [];

  /// Tanggal yang dipilih user untuk transaksi baru.
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _transactionsFuture = _controller.loadTransactionsWithSequence().then((list) {
      _loadedTransactions = list;
      return list;
    });
  }

  /// Membuka date picker dan meng-generate nomor urut untuk tanggal terpilih.
  Future<void> _pickDateAndSave() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
    });

    // Format tanggal ke YYYY-MM-DD
    final String dateStr =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';

    // Generate nomor urut berikutnya untuk bulan tersebut
    final String nextSeq = await _controller.generateNextSequenceNumber(
      date: dateStr,
      existingTransactions: _loadedTransactions,
    );

    if (!mounted) return;

    // Tampilkan konfirmasi ke user
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nomor Urut Generated'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tanggal  : $dateStr'),
            const SizedBox(height: 8),
            Text(
              'Nomor Urut: $nextSeq',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
                fontSize: 16,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Tambahkan ke list lokal dan refresh UI
              setState(() {
                _loadedTransactions = [
                  ..._loadedTransactions,
                  TransactionModel(
                    id: _loadedTransactions.length + 1,
                    date: dateStr,
                    sequenceNumber: nextSeq,
                  ),
                ];
                _transactionsFuture = Future.value(_loadedTransactions);
              });
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 2 — Nomor Urut Transaksi'),
      ),
      body: Column(
        children: [
          // Header tabel
          Container(
            color: Theme.of(context).colorScheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Text(
                    'Tanggal',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Nomor Urut',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
          ),

          // Daftar transaksi
          Expanded(
            child: FutureBuilder<List<TransactionModel>>(
              future: _transactionsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final transactions = snapshot.data ?? [];

                if (transactions.isEmpty) {
                  return const Center(child: Text('Belum ada data transaksi.'));
                }

                return ListView.builder(
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    return TransactionRow(
                      transaction: transactions[index],
                      isEven: index % 2 == 0,
                    );
                  },
                );
              },
            ),
          ),

          // Tombol Simpan Nomor
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickDateAndSave,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Nomor'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
