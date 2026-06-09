import 'dart:math';
import 'package:flutter/material.dart';
import '../../../models/tree_node_model.dart';
import '../controllers/tes4_controller.dart';
import '../../tes3/widgets/path_item.dart';

/// Halaman Task 4 — Tree View with Miller Columns.
///
/// Tampilan sesuai referensi:
/// - Judul instruksi lengkap di bagian atas
/// - Input Search
/// - Tabel path (alternating row background)
/// - Menampilkan info range & total entries (Showing X to Y of Z entries)
/// - Pagination controls (<< 1 2 3 ... >>)
/// - Input Form (Parent name & Child name) dengan cell layout
/// - Overlay Autocomplete untuk Parent name
/// - Miller Columns (cascading columns) di bagian paling bawah
class Tes4Page extends StatefulWidget {
  const Tes4Page({super.key});

  @override
  State<Tes4Page> createState() => _Tes4PageState();
}

class _Tes4PageState extends State<Tes4Page> {
  final Tes4Controller _controller = Tes4Controller();

  final TextEditingController _parentController = TextEditingController();
  final TextEditingController _childController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _parentFocus = FocusNode();
  final LayerLink _parentLayerLink = LayerLink();

  OverlayEntry? _overlayEntry;

  /// Semua full path yang tersedia (hasil compute dari tree).
  List<String> _fullPaths = [];

  /// Node yang terpilih sebagai parent saat ini.
  TreeNodeModel? _selectedParent;

  /// Filter kata kunci untuk daftar path.
  String _searchQuery = '';

  /// State untuk pagination.
  int _currentPage = 1;

  /// Pilihan node terpilih per kolom di Miller Columns.
  /// Contoh: [1, 2] berarti Column 1 memilih ID 1, Column 2 memilih ID 2.
  List<int> _columnSelections = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();

    // Listener untuk autocomplete saat user mengetik di parent field.
    _parentController.addListener(_onParentTextChanged);
    _parentFocus.addListener(() {
      if (!_parentFocus.hasFocus) {
        _hideOverlay();
      }
    });
  }

  @override
  void dispose() {
    _hideOverlay();
    _parentController.removeListener(_onParentTextChanged);
    _parentController.dispose();
    _childController.dispose();
    _searchController.dispose();
    _parentFocus.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final paths = await _controller.loadFullPaths();
    final nodes = await _controller.getAllNodes();
    setState(() {
      _fullPaths = paths;

      // Bersihkan seleksi kolom jika ada node yang telah dihapus
      _columnSelections.removeWhere(
        (id) => id != 0 && !nodes.any((n) => n.id == id),
      );

      _isLoading = false;
    });
  }

  // ─── Autocomplete Overlay ────────────────────────────────────────────────

  void _onParentTextChanged() {
    final query = _parentController.text.trim();

    // Reset selectedParent jika teks berubah (user mengedit manual).
    if (_selectedParent != null &&
        _controller.buildFullPath(_selectedParent!.id) != query) {
      _selectedParent = null;
    }

    if (query.isEmpty) {
      _hideOverlay();
      return;
    }

    // Filter path yang cocok dengan query.
    final suggestions = _fullPaths
        .where((p) => p.toLowerCase().contains(query.toLowerCase()))
        .take(10)
        .toList();

    if (suggestions.isEmpty) {
      _hideOverlay();
      return;
    }

    _showOverlay(suggestions);
  }

  void _showOverlay(List<String> suggestions) {
    _hideOverlay(); // Hapus overlay lama dulu.

    final overlay = Overlay.of(context);
    _overlayEntry = OverlayEntry(
      builder: (ctx) => Positioned(
        width: 320,
        child: CompositedTransformFollower(
          link: _parentLayerLink,
          showWhenUnlinked: false,
          offset: const Offset(120, 42), // Align under the input area
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: suggestions.length,
                itemBuilder: (_, i) {
                  final suggestion = suggestions[i];
                  return InkWell(
                    onTap: () => _selectSuggestion(suggestion),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(suggestion),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    overlay.insert(_overlayEntry!);
  }

  void _hideOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  /// Dipanggil saat user memilih salah satu suggestion.
  void _selectSuggestion(String fullPath) {
    _hideOverlay();
    // Temukan node dari full path yang dipilih.
    final node = _controller.findNodeByFullPath(fullPath);
    setState(() {
      _selectedParent = node;
    });
    _parentController.text = fullPath;
    // Pindah fokus ke child name setelah memilih parent.
    FocusScope.of(context).nextFocus();
  }

  // ─── CRUD ────────────────────────────────────────────────────────────────

  Future<void> _addNode() async {
    final childName = _childController.text.trim();
    final parentText = _parentController.text.trim();

    // Validasi child name tidak boleh kosong.
    if (childName.isEmpty) {
      _showSnackBar('Child name tidak boleh kosong', isError: true);
      return;
    }

    // Validasi karakter child name.
    if (!RegExp(r'^[a-zA-Z0-9 ]+$').hasMatch(childName)) {
      _showSnackBar('Child name hanya huruf, angka, dan spasi', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    // Resolusi parent node: cari jika ada, atau buat secara rekursif jika belum ada.
    TreeNodeModel? parentNode;
    if (parentText.isNotEmpty) {
      parentNode = await _controller.getOrCreateParentNode(parentText);
    }

    // Simpan child baru di bawah parent node (parentId = 0 jika root)
    await _controller.addNode(name: childName, parentId: parentNode?.id ?? 0);

    // Reset form.
    _parentController.clear();
    _childController.clear();
    setState(() {
      _selectedParent = null;
      _currentPage = 1; // Kembali ke halaman pertama saat data baru masuk
    });

    _showSnackBar('Path berhasil disimpan ✓');
    await _loadData();
  }

  Future<void> _deletePath(String fullPath) async {
    final node = _controller.findNodeByFullPath(fullPath);
    if (node == null) {
      _showSnackBar('Node tidak ditemukan', isError: true);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Path'),
        content: Text(
          'Hapus "$fullPath" beserta semua child-nya?\n\nTidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    await _controller.deleteNode(node.id);
    _showSnackBar('Dihapus beserta child-nya');
    setState(() {
      _currentPage = 1; // Reset page
    });
    await _loadData();
  }

  void _showSnackBar(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade600 : Colors.green.shade600,
      ),
    );
  }

  void _onSearchChanged(String v) {
    setState(() {
      _searchQuery = v;
      _currentPage = 1; // Reset ke halaman pertama saat melakukan search
    });
  }

  // ─── Pagination helpers ──────────────────────────────────────────────────

  List<dynamic> _getPageNumbers(int totalPages, int currentPage) {
    if (totalPages <= 7) {
      return List<int>.generate(totalPages, (i) => i + 1);
    }

    List<dynamic> pages = [];
    if (currentPage <= 4) {
      pages.addAll([1, 2, 3, 4, 5, '...', totalPages]);
    } else if (currentPage >= totalPages - 3) {
      pages.addAll([
        1,
        '...',
        totalPages - 4,
        totalPages - 3,
        totalPages - 2,
        totalPages - 1,
        totalPages,
      ]);
    } else {
      pages.addAll([
        1,
        '...',
        currentPage - 1,
        currentPage,
        currentPage + 1,
        '...',
        totalPages,
      ]);
    }
    return pages;
  }

  Widget _buildPaginationBtn(
    String text, {
    required VoidCallback? onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? Colors.grey.shade300 : Colors.transparent,
          border: isActive ? Border.all(color: Colors.grey.shade400) : null,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: onTap == null
                ? Colors.grey
                : (isActive ? Colors.black : Colors.blue.shade700),
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // ─── Miller Columns Widget ───────────────────────────────────────────────

  Widget _buildColumnBox({
    required int level,
    required List<_MillerItem> items,
  }) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        border: Border(right: BorderSide(color: Colors.grey.shade300)),
      ),
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                if (level == 0) return; // ALL column is static selection

                if (level == 1) {
                  _columnSelections = [item.id];
                } else {
                  _columnSelections = _columnSelections.sublist(0, level - 1)
                    ..add(item.id);
                }
              });
            },
            child: Container(
              color: item.isSelected
                  ? Colors.blue.shade600
                  : Colors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: TextStyle(
                        color: item.isSelected ? Colors.white : Colors.black87,
                        fontSize: 13,
                        fontWeight: item.isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ),
                  if (item.hasArrow)
                    Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: item.isSelected
                          ? Colors.white
                          : Colors.grey.shade600,
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMillerColumns() {
    List<Widget> columns = [];

    // Column 0: "ALL" Column
    columns.add(
      _buildColumnBox(
        level: 0,
        items: [
          _MillerItem(id: 0, name: 'ALL', isSelected: true, hasArrow: true),
        ],
      ),
    );

    // Column 1: Root nodes
    final rootNodes = _controller.getChildrenOf(0);
    final selectedRootId = _columnSelections.isNotEmpty
        ? _columnSelections[0]
        : null;
    columns.add(
      _buildColumnBox(
        level: 1,
        items: rootNodes.map((node) {
          return _MillerItem(
            id: node.id,
            name: node.name,
            isSelected: selectedRootId == node.id,
            hasArrow: _controller.hasChildren(node.id),
          );
        }).toList(),
      ),
    );

    // Columns 2+: Descendant selections
    for (int i = 0; i < _columnSelections.length; i++) {
      final parentId = _columnSelections[i];
      final children = _controller.getChildrenOf(parentId);

      if (children.isEmpty) break;

      final level = i + 2;
      final selectedChildId = _columnSelections.length > i + 1
          ? _columnSelections[i + 1]
          : null;

      columns.add(
        _buildColumnBox(
          level: level,
          items: children.map((node) {
            return _MillerItem(
              id: node.id,
              name: node.name,
              isSelected: selectedChildId == node.id,
              hasArrow: _controller.hasChildren(node.id),
            );
          }).toList(),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(height: 20),
          const Text(
            'Miller Columns Browser:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 10),
          Container(
            height: 220,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: columns,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Sub-widgets ─────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Search: ',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 180,
              height: 32,
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Path',
            style: TextStyle(
              color: Colors.blue.shade900,
              fontWeight: FontWeight.bold,
            ),
          ),
          Icon(
            Icons.crop_square_outlined,
            size: 16,
            color: Colors.blue.shade900,
          ),
        ],
      ),
    );
  }

  Widget _buildTableBody(List<String> pagePaths) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: Colors.grey.shade300),
          right: BorderSide(color: Colors.grey.shade300),
          bottom: BorderSide(color: Colors.grey.shade300),
        ),
      ),
      child: pagePaths.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('Tidak ada data.')),
            )
          : Column(
              children: List.generate(pagePaths.length, (i) {
                final path = pagePaths[i];
                final isEven = i % 2 == 0;
                return Container(
                  color: isEven ? Colors.white : Colors.grey.shade100,
                  child: PathItem(
                    fullPath: path,
                    onDelete: () => _deletePath(path),
                  ),
                );
              }),
            ),
    );
  }

  Widget _buildCountAndPagination(int totalEntries) {
    final startEntry = _filteredPaths.isEmpty ? 0 : (_currentPage - 1) * 10 + 1;
    final endEntry = (_currentPage * 10).clamp(0, totalEntries);

    final totalPages = (totalEntries / 10).ceil();
    final pageNumbers = _getPageNumbers(totalPages, _currentPage);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        children: [
          Align(
            alignment: Alignment.center,
            child: Text(
              'Showing $startEntry to $endEntry of $totalEntries entries',
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPaginationBtn(
                '<<',
                onTap: _currentPage > 1
                    ? () => setState(() => _currentPage = 1)
                    : null,
              ),
              const SizedBox(width: 4),
              ...pageNumbers.map((p) {
                if (p == '...') {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Text('...', style: TextStyle(color: Colors.grey)),
                  );
                }
                final pageNum = p as int;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: _buildPaginationBtn(
                    '$pageNum',
                    isActive: pageNum == _currentPage,
                    onTap: () => setState(() => _currentPage = pageNum),
                  ),
                );
              }),
              const SizedBox(width: 4),
              _buildPaginationBtn(
                '>>',
                onTap: _currentPage < totalPages
                    ? () => setState(() => _currentPage = totalPages)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({required String label, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Container(
            width: 120,
            height: 42,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(right: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(child: SizedBox(height: 42, child: child)),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CompositedTransformTarget(
            link: _parentLayerLink,
            child: _buildFormField(
              label: 'Parent name',
              child: TextField(
                controller: _parentController,
                focusNode: _parentFocus,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  suffixIcon: Icon(
                    Icons.keyboard_alt_outlined,
                    size: 18,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildFormField(
            label: 'Child name',
            child: TextField(
              controller: _childController,
              decoration: const InputDecoration(
                hintText: 'Letter, number and space allowed',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _addNode,
            icon: const Icon(Icons.save, size: 16, color: Colors.white),
            label: const Text(
              'Simpan',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF76B076),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  List<String> get _filteredPaths {
    if (_searchQuery.isEmpty) return _fullPaths;
    return _fullPaths
        .where((p) => p.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPaths;
    final totalEntries = filtered.length;
    final totalPages = (totalEntries / 10).ceil();

    if (_currentPage > totalPages && totalPages > 0) {
      _currentPage = totalPages;
    }

    final startIndex = (_currentPage - 1) * 10;
    final endIndex = min(startIndex + 10, totalEntries);
    final pagePaths = filtered.isEmpty
        ? <String>[]
        : filtered.sublist(startIndex, endIndex);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task 4 — Tree View with Miller Columns'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: GestureDetector(
        onTap: _hideOverlay,
        behavior: HitTestBehavior.translucent,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchBar(),
                    _buildTableHeader(),
                    _buildTableBody(pagePaths),
                    _buildCountAndPagination(totalEntries),
                    _buildForm(),
                    _buildMillerColumns(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _MillerItem {
  final int id;
  final String name;
  final bool isSelected;
  final bool hasArrow;

  _MillerItem({
    required this.id,
    required this.name,
    required this.isSelected,
    required this.hasArrow,
  });
}
