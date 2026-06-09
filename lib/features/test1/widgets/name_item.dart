import 'package:flutter/material.dart';

/// Widget yang menampilkan satu baris nama.
///
/// Contoh tampilan:
/// ```
///   Charles Hardy
/// ```
class NameItem extends StatelessWidget {
  /// Nama lengkap yang akan ditampilkan.
  final String name;

  const NameItem({
    super.key,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 3.0),
      child: Text(
        name,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
