import '../../../models/person_model.dart';
import '../repositories/test1_repository.dart';

/// Controller yang mengelola logika bisnis untuk fitur Test 1.
///
/// Tanggung jawab:
/// - Memuat data dari [Test1Repository]
/// - Menghasilkan alfabet A-Z menggunakan loop (tanpa hardcode)
/// - Mengelompokkan data berdasarkan huruf pertama nama
class Test1Controller {
  final Test1Repository _repository;

  Test1Controller({Test1Repository? repository})
      : _repository = repository ?? Test1Repository();

  /// Mengambil daftar nama mentah (tanpa grouping).
  /// Digunakan untuk menampilkan tabel nama di halaman.
  Future<List<PersonModel>> getAllPersons() async {
    return await _repository.getAllPersons();
  }

  /// Memuat data dan mengembalikan Map alfabet → daftar nama.
  ///
  /// Setiap kunci adalah satu huruf (A-Z).
  /// Jika tidak ada nama untuk huruf tertentu, nilainya adalah list kosong [].
  ///
  /// CATATAN: Alfabet tanpa data TETAP DIMASUKKAN ke Map (requirement #7 eksplisit).
  /// Alfabet di-generate via loop String.fromCharCode(65..90) — BUKAN hardcode.
  Future<Map<String, List<PersonModel>>> loadGroupedPersons() async {
    // 1. Ambil data dari repository.
    final List<PersonModel> persons = await _repository.getAllPersons();

    // 2. Generate alfabet A-Z menggunakan loop (tidak hardcode).
    final Map<String, List<PersonModel>> grouped = {};
    for (int i = 65; i <= 90; i++) {
      final String letter = String.fromCharCode(i);
      grouped[letter] = []; // Inisialisasi dengan list kosong.
    }

    // 3. Kelompokkan setiap nama ke bucket alfabet yang sesuai.
    for (final PersonModel person in persons) {
      final String initial = person.initialLetter;
      // Hanya masukkan jika huruf awal valid (A-Z).
      if (grouped.containsKey(initial)) {
        grouped[initial]!.add(person);
      }
    }

    return grouped;
  }
}
