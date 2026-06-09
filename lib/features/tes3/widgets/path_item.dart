import 'package:flutter/material.dart';

/// Widget yang menampilkan satu baris full path dalam daftar.
///
/// Contoh tampilan:
/// ```
/// 000 / 12312 / 231          [🗑]
/// ```
class PathItem extends StatelessWidget {
  /// Full path yang sudah di-compute, contoh: "000 / 12312 / 231"
  final String fullPath;

  /// Callback saat tombol hapus ditekan.
  final VoidCallback? onDelete;

  const PathItem({
    super.key,
    required this.fullPath,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 0.5),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              fullPath,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
          if (onDelete != null)
            GestureDetector(
              onTap: onDelete,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Icon(
                  Icons.delete_outline,
                  size: 18,
                  color: Colors.red.shade400,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
