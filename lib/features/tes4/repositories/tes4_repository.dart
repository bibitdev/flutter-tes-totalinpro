import '../../../models/tree_node_model.dart';

/// Repository Task 4 — Tree View.
///
/// Data menggunakan format yang sama dengan server (field "last" = parent id,
/// nilai "0" berarti root).
/// Yang disimpan ke database: id, name, last (parent_id) — BUKAN full path.
class Tes4Repository {
  /// Data dummy sesuai data dari test4.php (subset representatif).
  final List<Map<String, dynamic>> _data = [
    {'id': '1', 'last': '0', 'name': 'WIS'},
    {'id': '2', 'last': '1', 'name': 'TIM'},
    {'id': '3', 'last': '2', 'name': 'G10'},
    {'id': '4', 'last': '2', 'name': 'SMK'},
    {'id': '5', 'last': '2', 'name': 'SMA'},
    {'id': '6', 'last': '1', 'name': 'L25'},
    {'id': '7', 'last': '1', 'name': 'SMU'},
    {'id': '8', 'last': '0', 'name': 'AJA'},
    {'id': '9', 'last': '1', 'name': 'G10'},
    {'id': '10', 'last': '8', 'name': 'WIS'},
    {'id': '11', 'last': '8', 'name': 'HDF'},
    {'id': '12', 'last': '8', 'name': 'HDS'},
    {'id': '13', 'last': '8', 'name': 'JAA'},
    {'id': '14', 'last': '1', 'name': '1'},
    {'id': '15', 'last': '0', 'name': 'wow'},
    {'id': '16', 'last': '15', 'name': 'wiw'},
    {'id': '29', 'last': '3', 'name': 'G11'},
    {'id': '30', 'last': '29', 'name': 'G12'},
    {'id': '31', 'last': '30', 'name': 'G13'},
    {'id': '41', 'last': '0', 'name': 'new'},
    {'id': '42', 'last': '41', 'name': 'banget'},
    {'id': '43', 'last': '0', 'name': 'anak'},
    {'id': '129', 'last': '0', 'name': 'reno'},
    {'id': '130', 'last': '129', 'name': 'reno2'},
    {'id': '131', 'last': '129', 'name': 'reno3'},
    {'id': '175', 'last': '0', 'name': 'new parent'},
    {'id': '176', 'last': '175', 'name': 'new child'},
    {'id': '177', 'last': '176', 'name': 'child 2'},
    {'id': '178', 'last': '176', 'name': 'child 3'},
    {'id': '179', 'last': '177', 'name': 'child 2a'},
    {'id': '180', 'last': '176', 'name': 'child 2b'},
    {'id': '217', 'last': '0', 'name': 'ayah'},
    {'id': '218', 'last': '217', 'name': 'ibu'},
    {'id': '219', 'last': '218', 'name': 'anak'},
  ];

  int _nextId = 300;

  /// Mengambil semua node tree.
  Future<List<TreeNodeModel>> getAllNodes() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _data.map((m) => TreeNodeModel.fromMap(m)).toList();
  }

  /// Menambahkan node baru. [parentId] = 0 jika root.
  Future<TreeNodeModel> addNode({
    required String name,
    required int parentId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newId = _nextId;
    _nextId++;

    final newMap = {
      'id': newId.toString(),
      'last': parentId.toString(),
      'name': name,
    };
    _data.add(newMap);

    // Reparenting logic: any existing children of parentId should now
    // have parentId set to the newly inserted node's ID (newId).
    if (parentId != 0) {
      final newIdStr = newId.toString();
      final parentIdStr = parentId.toString();
      for (int i = 0; i < _data.length; i++) {
        if (_data[i]['id'].toString() != newIdStr &&
            _data[i]['last'].toString() == parentIdStr) {
          _data[i] = {..._data[i], 'last': newIdStr};
        }
      }
    }

    return TreeNodeModel.fromMap(newMap);
  }

  /// Cascade delete: hapus node dan semua turunannya.
  Future<void> deleteNodeAndChildren(int nodeId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final toDelete = _collectDescendants(nodeId);
    _data.removeWhere((m) => toDelete.contains(int.parse(m['id'].toString())));
  }

  Set<int> _collectDescendants(int nodeId) {
    final result = <int>{nodeId};
    final children = _data.where(
      (m) => int.parse(m['last'].toString()) == nodeId,
    );
    for (final c in children) {
      result.addAll(_collectDescendants(int.parse(c['id'].toString())));
    }
    return result;
  }
}
