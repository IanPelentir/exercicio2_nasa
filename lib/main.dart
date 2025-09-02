import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_application_1/controllers/feed_controller.dart';
import 'package:flutter_application_1/controllers/lookup_controller.dart';
import 'package:flutter_application_1/controllers/browse_controller.dart';
import 'package:flutter_application_1/views/browse_tab.dart';
import 'package:flutter_application_1/views/feed_tab.dart';
import 'package:flutter_application_1/views/lookup_tab.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NASA NeoWs Demo (MVC)',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

enum TabKind { feed, lookup, browse }

class _HomePageState extends State<HomePage> {
  TabKind current = TabKind.feed;

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (current) {
      case TabKind.feed:
        body = ChangeNotifierProvider(
          create: (_) => FeedController(),
          child: const FeedTab(),
        );
        break;
      case TabKind.lookup:
        body = ChangeNotifierProvider(
          create: (_) => LookupController(),
          child: const LookupTab(),
        );
        break;
      case TabKind.browse:
        body = ChangeNotifierProvider(
          create: (_) => BrowseController(),
          child: const BrowseTab(),
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asteroides próximos da Terra — NASA NeoWs'),
      ),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: TabKind.values.indexOf(current),
        onDestinationSelected: (i) => setState(() => current = TabKind.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_today), label: 'Feed'),
          NavigationDestination(icon: Icon(Icons.search), label: 'Lookup'),
          NavigationDestination(icon: Icon(Icons.public), label: 'Browse'),
        ],
      ),
    );
  }
}