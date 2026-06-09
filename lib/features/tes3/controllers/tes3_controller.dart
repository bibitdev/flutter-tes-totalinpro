import '../../../models/path_model.dart';
import '../repositories/tes3_repository.dart';

/// Controller untuk Task 3 — Tree Path.
///
/// Tanggung jawab:
/// - Memuat semua node dari repository
/// - Mem-build full path untuk setiap node secara rekursif
///   (full path TIDAK disimpan ke DB, hanya di-compute saat query)
/// - Menyediakan operasi CRUD: tambah, hapus, update
/// - Saat parent berubah → full path child otomatis berubah karena rekursif
class Tes3Controller {
  final Tes3Repository _repository;

  /// Cache semua node (Map id → PathModel) untuk lookup O(1).
  Map<int, PathModel> _nodeMap = {};

  Tes3Controller({Tes3Repository? repository})
      : _repository = repository ?? Tes3Repository();

  /// Memuat semua node dan mengembalikan daftar full path yang sudah di-sort.
  Future<List<String>> loadFullPaths() async {
    final List<PathModel> nodes = await _repository.getAllNodes();

    // Build lookup map untuk efisiensi.
    _nodeMap = {for (final n in nodes) n.id: n};

    // Compute full path untuk setiap node.
    final List<String> paths = nodes
        .map((node) => _buildFullPath(node.id))
        .toList()
      ..sort(); // Tampilkan dalam urutan alfabetis.

    return paths;
  }

  /// Mendapatkan semua node (untuk keperluan autocomplete parent).
  Future<List<PathModel>> getAllNodes() async {
    final nodes = await _repository.getAllNodes();
    _nodeMap = {for (final n in nodes) n.id: n};
    return nodes;
  }

  /// Mendapatkan full path suatu node berdasarkan id-nya.
  String getFullPath(int nodeId) {
    return _buildFullPath(nodeId);
  }

  /// Menambahkan node baru.
  /// [parentId] = null jika tidak ada parent (node root).
  Future<void> addNode({
    required String name,
    required int? parentId,
  }) async {
    await _repository.addNode(
      name: name.trim(),
      parentId: parentId,
    );
    // Reload all nodes to sync cache and compute paths correctly.
    await loadFullPaths();
  }

  /// Menghapus node dan seluruh child-nya (cascade delete).
  Future<void> deleteNode(int nodeId) async {
    await _repository.deleteNodeAndChildren(nodeId);
    // Reload all nodes to sync cache.
    await loadFullPaths();
  }

  /// Mencari atau membuat node-node yang membentuk [pathStr] secara rekursif.
  ///
  /// Contoh: [pathStr] = "zalfa / sangat"
  /// Jika "zalfa" belum ada, buat "zalfa" (root).
  /// Jika "sangat" belum ada di bawah "zalfa", buat "sangat" di bawah "zalfa".
  /// Mengembalikan [PathModel] dari segmen terakhir ("sangat").
  Future<PathModel?> getOrCreateParentNode(String pathStr) async {
    final cleanPath = pathStr.trim();
    if (cleanPath.isEmpty) return null;

    final segments = cleanPath
        .split('/')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (segments.isEmpty) return null;

    int? currentParentId;
    PathModel? lastNode;

    for (final segment in segments) {
      PathModel? existingNode;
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

    // Refresh seluruh cache untuk memastikan integrasi path utuh
    await loadFullPaths();
    return lastNode;
  }

  /// Mencari node berdasarkan full path string (untuk autocomplete).
  PathModel? findNodeByFullPath(String fullPath) {
    for (final id in _nodeMap.keys) {
      if (_buildFullPath(id) == fullPath) {
        return _nodeMap[id];
      }
    }
    return null;
  }

  // ─── Private helpers ──────────────────────────────────────────────────────

  /// Membangun full path secara rekursif dari parent ke child.
  ///
  /// Contoh: node id=4 (name="231", parentId=3)
  ///   → parent id=3 (name="12312", parentId=1)
  ///     → parent id=1 (name="000", parentId=null)
  ///   → result: "000 / 12312 / 231"
  String _buildFullPath(int nodeId) {
    final node = _nodeMap[nodeId];
    if (node == null) return '';

    if (node.parentId == null) {
      // Node root: kembalikan hanya namanya.
      return node.name;
    }

    // Rekursif ke parent, lalu append nama node ini.
    final parentPath = _buildFullPath(node.parentId!);
    return '$parentPath / ${node.name}';
  }

}
