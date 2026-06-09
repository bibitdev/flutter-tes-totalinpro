import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tes_totalinpro/features/tes4/controllers/tes4_controller.dart';
import 'package:flutter_tes_totalinpro/features/tes4/repositories/tes4_repository.dart';

void main() {
  group('Task 4 — Tree View with Miller Columns Unit Tests', () {
    late Tes4Repository repository;
    late Tes4Controller controller;

    setUp(() {
      repository = Tes4Repository();
      controller = Tes4Controller(repository: repository);
    });

    test('Loads paths alphabetically and maps children correctly', () async {
      final paths = await controller.loadFullPaths();
      expect(paths, isNotEmpty);
      
      // Verify paths are sorted
      final sortedPaths = List<String>.from(paths)..sort();
      expect(paths, equals(sortedPaths));

      // Test children mapping
      final rootNodes = controller.getChildrenOf(0);
      expect(rootNodes, isNotEmpty);
      expect(rootNodes.any((n) => n.name == 'WIS'), isTrue);
      expect(rootNodes.any((n) => n.name == 'AJA'), isTrue);

      // Verify leaf status checker
      final wisNode = rootNodes.firstWhere((n) => n.name == 'WIS');
      expect(controller.hasChildren(wisNode.id), isTrue);
    });

    test('Recursively resolves or creates parent paths correctly', () async {
      await controller.loadFullPaths();

      // Case 1: Resolve existing parent
      final wisNode = await controller.getOrCreateParentNode('WIS');
      expect(wisNode, isNotNull);
      expect(wisNode!.name, equals('WIS'));

      // Case 2: Create new root and path segments
      final path = 'new_root_node / child_seg_1';
      final childNode = await controller.getOrCreateParentNode(path);
      expect(childNode, isNotNull);
      expect(childNode!.name, equals('child_seg_1'));

      final paths = await controller.loadFullPaths();
      expect(paths.contains('new_root_node'), isTrue);
      expect(paths.contains('new_root_node / child_seg_1'), isTrue);
    });

    test('Performs middle-insertion reparenting correctly for Task 4', () async {
      await controller.loadFullPaths();

      // 1. Create a root and its children
      final rootNode = await controller.getOrCreateParentNode('my_root');
      expect(rootNode, isNotNull);

      // Add child under root
      await controller.addNode(name: 'first_child', parentId: rootNode!.id);
      
      var paths = await controller.loadFullPaths();
      expect(paths.contains('my_root / first_child'), isTrue);

      // 2. Perform middle-insertion: insert "middle_node" under "my_root"
      // Since "first_child" is currently a child of "my_root", it should
      // be reparented under "middle_node" -> "my_root / middle_node / first_child".
      await controller.addNode(name: 'middle_node', parentId: rootNode.id);

      paths = await controller.loadFullPaths();
      expect(paths.contains('my_root / first_child'), isFalse);
      expect(paths.contains('my_root / middle_node'), isTrue);
      expect(paths.contains('my_root / middle_node / first_child'), isTrue);
    });
  });
}
