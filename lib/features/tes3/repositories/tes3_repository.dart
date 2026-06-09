import '../../../models/path_model.dart';

/// Repository untuk Task 3 — menyediakan data tree path.
///
/// Yang disimpan hanya: id, name (nama node saja), parent_id.
/// Full path akan di-compute oleh controller.
class Tes3Repository {
  /// Data dummy yang merepresentasikan tabel di database.
  /// Kolom: id, name (bukan full path), parent_id (nullable).
  final List<Map<String, dynamic>> _data = [
    {'id': 1, 'name': '000', 'parent_id': null},
    {'id': 2, 'name': '12222', 'parent_id': 1},
    {'id': 3, 'name': '12312', 'parent_id': 1},
    {'id': 4, 'name': '231', 'parent_id': 3},
    {'id': 5, 'name': 'Emyu nii bosss', 'parent_id': 1},
    {'id': 6, 'name': '01nada', 'parent_id': null},
    {'id': 7, 'name': '000jaki', 'parent_id': 6},
    {'id': 8, 'name': 'kucing', 'parent_id': 7},
    {'id': 9, 'name': '01', 'parent_id': 6},
    {'id': 10, 'name': 'tes', 'parent_id': 6},
    {'id': 11, 'name': 'subtes1', 'parent_id': 10},
    {'id': 12, 'name': 'subtes2', 'parent_id': 10},
    {'id': 13, 'name': 'subtes3', 'parent_id': 10},
    {'id': 14, 'name': 'deepnode', 'parent_id': 13},
    {'id': 15, 'name': 'deepernode', 'parent_id': 14},
    {'id': 16, 'name': 'hello', 'parent_id': null},
    {'id': 17, 'name': 'world', 'parent_id': 16},
    {'id': 18, 'name': 'flutter', 'parent_id': 17},
    {'id': 19, 'name': 'dart', 'parent_id': 18},
    {'id': 20, 'name': 'agent', 'parent_id': 19},
    {'id': 21, 'name': 'tree', 'parent_id': null},
    {'id': 22, 'name': 'leaf', 'parent_id': 21},
    {'id': 23, 'name': 'root', 'parent_id': 21},
    {'id': 24, 'name': 'stem', 'parent_id': 21},
    {'id': 25, 'name': 'flower', 'parent_id': 21},
  ];

  int _nextId = 26;

  /// Mengambil semua node.
  Future<List<PathModel>> getAllNodes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data.map((m) => PathModel.fromMap(m)).toList();
  }

  /// Menambahkan node baru.
  /// [parentId] = null jika root.
  Future<PathModel> addNode({
    required String name,
    required int? parentId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newNodeId = _nextId;
    _nextId++;

    final newNode = {
      'id': newNodeId,
      'name': name,
      'parent_id': parentId,
    };
    _data.add(newNode);

    // Reparenting logic: any existing children of parentId should now
    // have parentId set to the newly inserted node's ID (newNodeId).
    if (parentId != null) {
      for (int i = 0; i < _data.length; i++) {
        if (_data[i]['id'] != newNodeId && _data[i]['parent_id'] == parentId) {
          _data[i] = {..._data[i], 'parent_id': newNodeId};
        }
      }
    }

    return PathModel.fromMap(newNode);
  }

  /// Menghapus node beserta seluruh child-nya (cascade delete).
  Future<void> deleteNodeAndChildren(int nodeId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    // Kumpulkan semua id yang harus dihapus (node + semua descendant).
    final Set<int> toDelete = _collectDescendants(nodeId);

    _data.removeWhere((m) => toDelete.contains(m['id'] as int));
  }

  /// Update nama sebuah node.
  Future<void> updateNodeName(int nodeId, String newName) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _data.indexWhere((m) => m['id'] as int == nodeId);
    if (index != -1) {
      _data[index] = {..._data[index], 'name': newName};
    }
  }

  /// Recursively kumpulkan id node beserta seluruh turunannya.
  Set<int> _collectDescendants(int nodeId) {
    final Set<int> result = {nodeId};
    final children = _data.where((m) => m['parent_id'] == nodeId);
    for (final child in children) {
      result.addAll(_collectDescendants(child['id'] as int));
    }
    return result;
  }
}
