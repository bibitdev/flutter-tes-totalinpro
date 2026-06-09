import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tes_totalinpro/features/tes3/controllers/tes3_controller.dart';
import 'package:flutter_tes_totalinpro/features/tes3/repositories/tes3_repository.dart';

void main() {
  group('Task 3 — Tree Path Unit Tests', () {
    late Tes3Repository repository;
    late Tes3Controller controller;

    setUp(() {
      repository = Tes3Repository();
      controller = Tes3Controller(repository: repository);
    });

    test('Initial paths are loaded and sorted alphabetically', () async {
      final paths = await controller.loadFullPaths();

      expect(paths, isNotEmpty);
      // Verify that it is sorted
      final sortedPaths = List<String>.from(paths)..sort();
      expect(paths, equals(sortedPaths));

      // Verify some expected paths exist
      expect(paths.contains('000'), isTrue);
      expect(paths.contains('000 / 12222'), isTrue);
      expect(paths.contains('000 / 12312 / 231'), isTrue);
    });

    test('getOrCreateParentNode resolves existing path and creates missing path recursively', () async {
      await controller.loadFullPaths();

      // Case 1: Resolve existing parent
      final existingNode = await controller.getOrCreateParentNode('000 / 12312');
      expect(existingNode, isNotNull);
      expect(existingNode!.name, equals('12312'));

      // Case 2: Create new root and path recursively
      final path = 'zalfa / sangat';
      final parentNode = await controller.getOrCreateParentNode(path);
      expect(parentNode, isNotNull);
      expect(parentNode!.name, equals('sangat'));

      final paths = await controller.loadFullPaths();
      expect(paths.contains('zalfa'), isTrue);
      expect(paths.contains('zalfa / sangat'), isTrue);
    });

    test('addNode performs middle-insertion reparenting correctly', () async {
      await controller.loadFullPaths();

      // 1. Create a root "parent_root"
      final parentRoot = await controller.getOrCreateParentNode('parent_root');
      expect(parentRoot, isNotNull);

      // 2. Add child "cute" under "parent_root" -> "parent_root / cute"
      await controller.addNode(name: 'cute', parentId: parentRoot!.id);
      
      var paths = await controller.loadFullPaths();
      expect(paths.contains('parent_root / cute'), isTrue);

      // 3. Insert "sangat" under "parent_root". Since "cute" is an existing child,
      // "sangat" should go in the middle: "parent_root / sangat / cute".
      await controller.addNode(name: 'sangat', parentId: parentRoot.id);

      paths = await controller.loadFullPaths();
      // "parent_root / cute" should be gone and replaced by "parent_root / sangat / cute"
      expect(paths.contains('parent_root / cute'), isFalse);
      expect(paths.contains('parent_root / sangat'), isTrue);
      expect(paths.contains('parent_root / sangat / cute'), isTrue);
    });
  });
}
