import 'package:flutter/material.dart';
import '../../../models/person_model.dart';
import '../controllers/test1_controller.dart';
import '../widgets/alphabet_section.dart';

/// Halaman Task 1 — Daftar nama dikelompokkan per alfabet.
///
/// Alur:
/// 1. Saat halaman dibuka → tampilkan daftar nama mentah (tabel) + tombol "Tampilkan Hasil"
/// 2. Saat tombol "Tampilkan Hasil" ditekan → tampilkan hasil pengelompokan A-Z
///
/// Logika grouping A-Z (controller):
/// - Generate A-Z via loop `String.fromCharCode(65..90)` — TIDAK hardcode
/// - Alfabet tanpa data TETAP DITAMPILKAN (requirement #7 eksplisit menyatakannya)
class Test1Page extends StatefulWidget {
  const Test1Page({super.key});

  @override
  State<Test1Page> createState() => _Test1PageState();
}

class _Test1PageState extends State<Test1Page> {
  final Test1Controller _controller = Test1Controller();

  /// Semua nama mentah dari repository.
  List<PersonModel> _allPersons = [];

  /// Hasil grouping A-Z. Null = belum ditekan tombol "Tampilkan Hasil".
  Map<String, List<PersonModel>>? _grouped;

  bool _isLoading = true;
  bool _isGenerating = false;

  /// Filter teks untuk daftar nama mentah.
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPersons();
  }

  Future<void> _loadPersons() async {
    setState(() => _isLoading = true);
    final persons = await _controller.getAllPersons();
    setState(() {
      _allPersons = persons;
      _isLoading = false;
    });
  }

  /// Dipanggil saat tombol "Tampilkan Hasil" ditekan.
  Future<void> _tampilkanHasil() async {
    setState(() => _isGenerating = true);
    final grouped = await _controller.loadGroupedPersons();
    setState(() {
      _grouped = grouped;
      _isGenerating = false;
    });
  }

  /// Daftar nama yang sudah difilter berdasarkan search query.
  List<PersonModel> get _filteredPersons {
    if (_searchQuery.isEmpty) return _allPersons;
    return _allPersons
        .where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 1 — Daftar Nama'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Tabel Nama ─────────────────────────────────────────
                  _buildNameTable(),

                  const SizedBox(height: 16),

                  // ── Tombol Tampilkan Hasil ──────────────────────────────
                  ElevatedButton.icon(
                    onPressed: _isGenerating ? null : _tampilkanHasil,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.visibility),
                    label: Text(
                        _isGenerating ? 'Memproses...' : 'Tampilkan Hasil'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade600,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Hasil Grouping A-Z (muncul setelah tombol ditekan) ──
                  if (_grouped != null) _buildGroupedResult(),
                ],
              ),
            ),
    );
  }

  /// Tabel nama mentah dengan search.
  Widget _buildNameTable() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header tabel
        Container(
          width: double.infinity,
          color: Colors.blue.shade700,
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: const Text(
            'Nama',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Search field
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search Nama',
              border: OutlineInputBorder(),
              isDense: true,
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            onChanged: (val) => setState(() => _searchQuery = val),
          ),
        ),

        // Daftar nama dalam tabel
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: _filteredPersons.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Tidak ada data'),
                )
              : Column(
                  children: List.generate(_filteredPersons.length, (i) {
                    final person = _filteredPersons[i];
                    return Container(
                      color: i % 2 == 0
                          ? Colors.grey.shade100
                          : Colors.white,
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      child: Text(person.name),
                    );
                  }),
                ),
        ),

        const SizedBox(height: 6),
        Text(
          'Showing ${_filteredPersons.length} of ${_allPersons.length} entries',
          style:
              TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  /// Hasil grouping A-Z — muncul setelah tombol "Tampilkan Hasil" ditekan.
  ///
  /// PENTING: Semua alfabet A-Z ditampilkan (termasuk yang kosong).
  /// Ini adalah behavior yang BENAR sesuai requirement #7:
  /// "Jika suatu alfabet tidak memiliki data, alfabet tetap ditampilkan."
  Widget _buildGroupedResult() {
    final letters = _grouped!.keys.toList(); // Sudah urut A-Z dari controller

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: letters.map((letter) {
        final names = _grouped![letter] ?? [];
        return AlphabetSection(letter: letter, names: names);
      }).toList(),
    );
  }
}
