import 'package:flutter/material.dart';

import 'features/test1/pages/test1_page.dart';
import 'features/tes2/pages/tes2_page.dart';
import 'features/tes3/pages/tes3_page.dart';
import 'features/tes4/pages/tes4_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT Test App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('IT Test App')),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Menu')),
            ListTile(
              title: const Text('Test 1'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Test1Page()),
                );
              },
            ),
            ListTile(
              title: const Text('Test 2'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Tes2Page()),
                );
              },
            ),
            ListTile(
              title: const Text('Test 3'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Tes3Page()),
                );
              },
            ),
            ListTile(
              title: const Text('Test 4'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Tes4Page()),
                );
              },
            ),
          ],
        ),
      ),
      body: const Center(child: Text('Pilih Test dari menu di kiri atas')),
    );
  }
}
