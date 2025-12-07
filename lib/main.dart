import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data.dart';
import 'screens/accueil_screen.dart';
import 'screens/commandes_screen.dart';
import 'screens/encaissements_screen.dart';
import 'models/article.dart';
import 'models/client.dart';
import 'models/commande.dart';
import 'models/encaissement.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initHive();
  await addSampleDataIfEmpty();
  runApp(const MyApp());
}

// Provider pour gérer les données globales
class DataProvider with ChangeNotifier {
  List<Article> get allArticles => articles;
  List<Client> get allClients => clients;
  List<Commande> get allCommandes => commandes;
  List<Encaissement> get allEncaissements => encaissements;

  void addCommande(Commande c) {
    commandes.add(c);
    saveDataToStorage();
    notifyListeners();
  }

  void addEncaissement(Encaissement e) {
    encaissements.add(e);
    saveDataToStorage();
    notifyListeners();
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final isDark = hour >= 18 || hour < 6;

    return ChangeNotifierProvider(
      create: (_) => DataProvider(),
      child: MaterialApp(
        title: 'ROUMBA SERVICE',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.light(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: Colors.blue.shade50.withOpacity(0.1),
        ),
        darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
          scaffoldBackgroundColor: Colors.blueGrey.shade900.withOpacity(0.3),
        ),
        themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
        home: const AccueilScreen(),
      ),
    );
  }
}
