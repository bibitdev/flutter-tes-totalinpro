import 'package:flutter/material.dart';
import '../../../models/person_model.dart';
import 'name_item.dart';

/// Widget yang menampilkan satu seksi alfabet beserta daftar nama di bawahnya.
///
/// Contoh tampilan:
/// ```
/// C
///   Carmella Mahler
///   Charles Hardy
/// ```
class AlphabetSection extends StatelessWidget {
  /// Huruf alfabet yang ditampilkan sebagai header seksi.
  final String letter;

  /// Daftar nama yang berawalan huruf [letter].
  /// Boleh kosong — huruf tetap akan ditampilkan.
  final List<PersonModel> names;

  const AlphabetSection({
    super.key,
    required this.letter,
    required this.names,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header huruf alfabet.
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 6.0,
            ),
            child: Text(
              letter,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),

          // Daftar nama; jika kosong tidak ada widget tambahan.
          ...names.map((person) => NameItem(name: person.name)),

          // Divider tipis sebagai pemisah antar seksi.
          const Divider(height: 1, thickness: 0.5, indent: 16, endIndent: 16),
        ],
      ),
    );
  }
}
