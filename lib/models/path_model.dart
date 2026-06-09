/// Model yang merepresentasikan satu node dalam tree path.
///
/// Yang disimpan ke database bukan full path, melainkan hanya:
/// - [id]: primary key
/// - [name]: nama node ini saja (bukan full path)
/// - [parentId]: referensi ke parent node (null jika root)
///
/// Full path di-generate secara rekursif oleh controller.
class PathModel {
  final int id;

  /// Nama node ini saja, contoh: "12312"
  final String name;

  /// ID parent node. Null berarti node ini adalah root.
  final int? parentId;

  const PathModel({
    required this.id,
    required this.name,
    this.parentId,
  });

  /// Factory constructor dari Map (hasil query SQLite).
  factory PathModel.fromMap(Map<String, dynamic> map) {
    return PathModel(
      id: map['id'] as int,
      name: map['name'] as String,
      parentId: map['parent_id'] as int?,
    );
  }

  /// Konversi ke Map (untuk INSERT ke SQLite).
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'parent_id': parentId,
    };
  }

  /// Apakah node ini adalah root (tidak punya parent).
  bool get isRoot => parentId == null;

  @override
  String toString() =>
      'PathModel(id: $id, name: $name, parentId: $parentId)';
}
