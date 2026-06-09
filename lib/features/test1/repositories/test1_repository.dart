import '../../../models/person_model.dart';

/// Repository bertanggung jawab menyediakan data nama.
/// Dalam implementasi ini menggunakan data dummy (in-memory).
/// Dapat diganti dengan query SQLite di masa depan.
class Test1Repository {
  /// Data dummy yang merepresentasikan data dari database lokal.
  static const List<Map<String, dynamic>> _dummyData = [
    {'id': 1, 'name': 'Carmella Mahler'},
    {'id': 2, 'name': 'Charles Hardy'},
    {'id': 3, 'name': 'Clarence Smith'},
    {'id': 4, 'name': 'Eddy Vivian'},
    {'id': 5, 'name': 'Eunice Carroll'},
    {'id': 6, 'name': 'Faith Conyers'},
    {'id': 7, 'name': 'Gloria Mcmurray'},
    {'id': 8, 'name': 'Karen Shannon'},
    {'id': 9, 'name': 'Kimberly Lankford'},
    {'id': 10, 'name': 'Laverne Solis'},
  ];

  /// Mengambil semua data nama.
  /// Mengembalikan [List<PersonModel>] yang diurutkan berdasarkan nama (A-Z).
  Future<List<PersonModel>> getAllPersons() async {
    // Simulasi async seperti query database sungguhan.
    await Future.delayed(const Duration(milliseconds: 300));

    final List<PersonModel> persons =
        _dummyData.map((map) => PersonModel.fromMap(map)).toList();

    // Urutkan berdasarkan nama agar tampil rapi di setiap kelompok alfabet.
    persons.sort((a, b) => a.name.compareTo(b.name));

    return persons;
  }
}
