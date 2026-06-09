/// Model node untuk Task 4 — Tree View visual.
///
/// Catatan: field [parentId] menggunakan nilai "0" untuk menandakan root
/// (sesuai format data dari server yang menggunakan field "last").
class TreeNodeModel {
  final int id;

  /// Nama node ini saja (bukan full path).
  final String name;

  /// ID parent. Nilai 0 berarti root (tidak punya parent).
  final int parentId;

  const TreeNodeModel({
    required this.id,
    required this.name,
    required this.parentId,
  });

  /// Apakah node ini adalah root (parentId == 0).
  bool get isRoot => parentId == 0;

  factory TreeNodeModel.fromMap(Map<String, dynamic> map) {
    return TreeNodeModel(
      id: int.parse(map['id'].toString()),
      name: map['name'] as String,
      parentId: int.parse(map['last'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id.toString(),
      'name': name,
      'last': parentId.toString(),
    };
  }

  @override
  String toString() =>
      'TreeNodeModel(id: $id, name: $name, parentId: $parentId)';
}
