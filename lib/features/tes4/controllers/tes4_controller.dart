import '../../../models/tree_node_model.dart';
import '../repositories/tes4_repository.dart';

/// Controller Task 4 — Tree View with Miller Columns.
class Tes4Controller {
  final Tes4Repository _repository;

  /// Flat map untuk lookup cepat.
  Map<int, TreeNodeModel> _nodeMap = {};

  Tes4Controller({Tes4Repository? repository})
      : _repository = repository ?? Tes4Repository();

  /// Memuat semua node dan mengembalikan daftar full path yang sorted.
  Future<List<String>> loadFullPaths() async {
    final List<TreeNodeModel> nodes = await _repository.getAllNodes();
    _nodeMap = {for (final n in nodes) n.id: n};
    final List<String> paths = nodes
        .map((node) => buildFullPath(node.id))
        .toList()
      ..sort();
    return paths;
  }

  /// Mendapatkan semua node (untuk autocomplete parent).
  Future<List<TreeNodeModel>> getAllNodes() async {
    final nodes = await _repository.getAllNodes();
    _nodeMap = {for (final n in nodes) n.id: n};
    return nodes;
  }

  /// Build full path sebuah node secara rekursif.
  String buildFullPath(int nodeId) {
    final node = _nodeMap[nodeId];
    if (node == null) return '';
    if (node.isRoot) return node.name;
    final parentPath = buildFullPath(node.parentId);
    return '$parentPath / ${node.name}';
  }

  /// Menambahkan node baru. [parentId] = 0 jika root.
  Future<void> addNode({
    required String name,
    required int parentId,
  }) async {
    await _repository.addNode(name: name.trim(), parentId: parentId);
    await loadFullPaths();
  }

  /// Menghapus node beserta semua turunannya.
  Future<void> deleteNode(int nodeId) async {
    await _repository.deleteNodeAndChildren(nodeId);
    await loadFullPaths();
  }

  /// Mencari node berdasarkan full path string (untuk autocomplete).
  TreeNodeModel? findNodeByFullPath(String fullPath) {
    for (final id in _nodeMap.keys) {
      if (buildFullPath(id) == fullPath) {
        return _nodeMap[id];
      }
    }
    return null;
  }

  /// Mencari atau membuat node-node yang membentuk [pathStr] secara rekursif.
  Future<TreeNodeModel?> getOrCreateParentNode(String pathStr) async {
    final cleanPath = pathStr.trim();
    if (cleanPath.isEmpty) return null;

    final segments = cleanPath
        .split('/')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (segments.isEmpty) return null;

    int currentParentId = 0; // Root is 0
    TreeNodeModel? lastNode;

    for (final segment in segments) {
      TreeNodeModel? existingNode;
      for (final node in _nodeMap.values) {
        if (node.name == segment && node.parentId == currentParentId) {
          existingNode = node;
          break;
        }
      }

      if (existingNode != null) {
        currentParentId = existingNode.id;
        lastNode = existingNode;
      } else {
        final newNode = await _repository.addNode(
          name: segment,
          parentId: currentParentId,
        );
        _nodeMap[newNode.id] = newNode;
        currentParentId = newNode.id;
        lastNode = newNode;
      }
    }

    await loadFullPaths();
    return lastNode;
  }

  /// Mendapatkan semua direct children dari [parentId] (untuk Miller Columns).
  List<TreeNodeModel> getChildrenOf(int parentId) {
    return _nodeMap.values
        .where((node) => node.parentId == parentId)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  /// Cek apakah suatu node memiliki child (untuk rendering arrow `>` di Miller Columns).
  bool hasChildren(int nodeId) {
    return _nodeMap.values.any((node) => node.parentId == nodeId);
  }
}
