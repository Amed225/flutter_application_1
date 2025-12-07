import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/accueil_screen.dart';
import 'screens/clients_screen.dart';
import 'screens/articles_screen.dart';
import 'screens/commandes_screen.dart';
import 'screens/encaissements_screen.dart';
import 'data.dart' as appdata;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser Hive
  await appdata.initHive();

  // Ajouter les données d’exemple si Hive est vide
  await appdata.addSampleDataIfEmpty();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "ROUMBA'SERVICE",
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: "Montserrat",
        brightness: Brightness.light,
      ),
      home: const AccueilScreen(),
      routes: {
        '/clients': (_) => ClientsScreen(),
        '/articles': (_) => ArticlesScreen(),
        '/commandes': (_) => CommandesScreen(),
        '/encaissements': (_) => EncaissementsScreen(),
      },
    );
  }
}
