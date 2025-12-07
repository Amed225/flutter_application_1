import 'package:flutter/material.dart';
import '../data.dart';
import '../models/commande.dart';
import '../models/article.dart';
import '../models/client.dart';
import '../models/encaissement.dart';
import '../widgets/glass_container.dart';
import 'commandes_screen.dart';
import 'encaissements_screen.dart';
import 'clients_screen.dart';
import 'articles_screen.dart';

class AccueilScreen extends StatefulWidget {
  const AccueilScreen({super.key});

  @override
  State<AccueilScreen> createState() => _AccueilScreenState();
}

class _AccueilScreenState extends State<AccueilScreen> {
  String filtre = "Aujourd’hui";
  int _selectedIndex = 0; // Pour le BottomNavigationBar

  List<Widget> _screens() => [
    _buildDashboard(),
    const CommandesScreen(),
    const EncaissementsScreen(),
    const ClientsScreen(),
    const ArticlesScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void refreshDashboard() => setState(() {});

  Widget _buildDashboard() {
    // Filtrage commandes selon filtre
    List<Commande> filteredCommandes() {
      DateTime now = DateTime.now();
      if (filtre == "Aujourd’hui") {
        return commandes
            .where(
              (c) =>
                  c.date.day == now.day &&
                  c.date.month == now.month &&
                  c.date.year == now.year,
            )
            .toList();
      } else if (filtre == "Semaine") {
        final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
        return commandes
            .where(
              (c) =>
                  c.date.isAfter(
                    startOfWeek.subtract(const Duration(seconds: 1)),
                  ) &&
                  c.date.isBefore(now.add(const Duration(days: 1))),
            )
            .toList();
      } else if (filtre == "Mois") {
        return commandes
            .where((c) => c.date.month == now.month && c.date.year == now.year)
            .toList();
      }
      return commandes;
    }

    // Calculs
    double caJournalier = filteredCommandes().fold(
      0.0,
      (sum, c) => sum + c.montantTotal,
    );

    double beneficeJournalier = 0;
    for (var c in filteredCommandes()) {
      for (var ac in c.articles) {
        beneficeJournalier +=
            (ac.prixUnitaire - ac.article.prixUnitaire) * ac.quantite;
      }
    }

    double encaisseJournalier = encaissements
        .where(
          (e) =>
              e.date.day == DateTime.now().day &&
              e.date.month == DateTime.now().month &&
              e.date.year == DateTime.now().year,
        )
        .fold(0.0, (sum, e) => sum + e.montant);

    int stockTotal = articles.fold(0, (sum, a) => sum + a.quantite);
    double stockMontantTotal = articles.fold(
      0.0,
      (sum, a) => sum + a.quantite * a.prixUnitaire,
    );
    List<Article> stockFaible = articles.where((a) => a.quantite <= 5).toList();

    // Top 5 articles vendus
    Map<Article, int> ventes = {};
    for (var c in commandes) {
      for (var ac in c.articles) {
        ventes[ac.article] = (ventes[ac.article] ?? 0) + ac.quantite;
      }
    }
    var top5Articles = ventes.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    String top5Display = top5Articles.isEmpty
        ? "0"
        : top5Articles.take(5).map((e) => e.key.nom).join(", ");

    // Encaissements > 7 jours non soldés
    final encaisseRetard = encaissements.where((e) {
      final diff = DateTime.now().difference(e.date).inDays;
      return e.montant < e.commande.montantTotal && diff > 7;
    }).toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Filtre rapide
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ["Aujourd’hui", "Semaine", "Mois"]
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: ElevatedButton(
                        onPressed: () => setState(() => filtre = f),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: filtre == f
                              ? Colors.deepPurpleAccent
                              : Colors.grey[400],
                        ),
                        child: Text(f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          // Bouton Actualiser
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: refreshDashboard,
              icon: const Icon(Icons.refresh),
              label: const Text("Actualiser"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
              ),
            ),
          ),
          // Dashboard Cards
          Padding(
            padding: const EdgeInsets.all(12),
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                DashboardCard(
                  title: "Chiffre d'affaires",
                  value: "${caJournalier.toStringAsFixed(0)} FCFA",
                  icon: Icons.show_chart,
                  gradientColors: [Colors.blue[300]!, Colors.blueAccent],
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => _buildCommandeDetailDialog(
                      filteredCommandes(),
                      "Chiffre d'affaires",
                    ),
                  ),
                ),
                DashboardCard(
                  title: "Bénéfice journalier",
                  value: "${beneficeJournalier.toStringAsFixed(0)} FCFA",
                  icon: Icons.attach_money,
                  gradientColors: [Colors.green[300]!, Colors.green],
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => _buildCommandeDetailDialog(
                      filteredCommandes(),
                      "Bénéfice",
                    ),
                  ),
                ),
                DashboardCard(
                  title: "Encaissements du jour",
                  value: "${encaisseJournalier.toStringAsFixed(0)} FCFA",
                  icon: Icons.monetization_on,
                  gradientColors: [Colors.orange[300]!, Colors.deepOrange],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EncaissementsScreen(),
                    ),
                  ),
                ),
                DashboardCard(
                  title: "Stock disponible",
                  value: "$stockTotal articles",
                  icon: Icons.inventory_2,
                  gradientColors: [Colors.teal[300]!, Colors.tealAccent],
                  onTap: () =>
                      _showStockDetail(stockFaible, "Stock disponible"),
                ),
                DashboardCard(
                  title: "Valeur stock",
                  value: "${stockMontantTotal.toStringAsFixed(0)} FCFA",
                  icon: Icons.pie_chart,
                  gradientColors: [
                    Colors.purple[300]!,
                    Colors.deepPurpleAccent,
                  ],
                ),
                DashboardCard(
                  title: "Articles en stock faible",
                  value: stockFaible.length.toString(),
                  icon: Icons.warning,
                  gradientColors: [Colors.red[300]!, Colors.redAccent],
                  onTap: () =>
                      _showStockDetail(stockFaible, "Articles en stock faible"),
                ),
                DashboardCard(
                  title: "Top 5 articles vendus",
                  value: top5Display,
                  icon: Icons.star,
                  gradientColors: [Colors.amber[300]!, Colors.amber[500]!],
                  onTap: () => _showTop5Dialog(top5Articles),
                ),
                DashboardCard(
                  title: "Clients",
                  value: clients.length.toString(),
                  icon: Icons.person,
                  gradientColors: [
                    Colors.purple[300]!,
                    Colors.deepPurpleAccent,
                  ],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ClientsScreen()),
                  ),
                ),
                DashboardCard(
                  title: "Articles",
                  value: articles.length.toString(),
                  icon: Icons.shopping_bag,
                  gradientColors: [Colors.teal[300]!, Colors.tealAccent],
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ArticlesScreen()),
                  ),
                ),
                DashboardCard(
                  title: "Encaissements > 7 jours",
                  value: encaisseRetard.length.toString(),
                  icon: Icons.access_time,
                  gradientColors: [Colors.red[300]!, Colors.redAccent],
                  onTap: () => _showEncaisseRetard(encaisseRetard),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------- Méthodes auxiliaires pour popup --------------------
  Widget _buildCommandeDetailDialog(List<Commande> commandes, String title) {
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: commandes.length,
          itemBuilder: (context, index) {
            final c = commandes[index];
            return ListTile(
              title: Text(c.client.nom),
              subtitle: Text(
                "Total: ${c.montantTotal.toStringAsFixed(0)} FCFA\nAvance: ${c.avance.toStringAsFixed(0)} FCFA",
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Fermer"),
        ),
      ],
    );
  }

  void _showTop5Dialog(List<MapEntry<Article, int>> top5Articles) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Top 5 Articles"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: top5Articles.length > 5 ? 5 : top5Articles.length,
            itemBuilder: (context, index) {
              final entry = top5Articles[index];
              return ListTile(
                leading: Icon(Icons.star, color: Colors.amber),
                title: Text(entry.key.nom),
                trailing: Text("${entry.value} vendus"),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _showStockDetail(List<Article> stockFaible, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: stockFaible.length,
            itemBuilder: (context, index) {
              final a = stockFaible[index];
              return ListTile(
                title: Text(a.nom),
                trailing: Text("${a.quantite} en stock"),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  void _showEncaisseRetard(List<Encaissement> encaisseRetard) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Encaissements > 7 jours"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: encaisseRetard.length,
            itemBuilder: (context, index) {
              final e = encaisseRetard[index];
              final diff = DateTime.now().difference(e.date).inDays;
              return ListTile(
                title: Text("${e.commande.client.nom}"),
                subtitle: Text(
                  "Montant total: ${e.commande.montantTotal.toStringAsFixed(0)} FCFA\nPayé: ${e.montant.toStringAsFixed(0)} FCFA\nRetard: $diff jours",
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Fermer"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final isDarkMode = hour >= 18 || hour < 6;

    return Scaffold(
      appBar: AppBar(
        title: const Text("ROUMBA'SERVICE"),
        centerTitle: true,
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: _screens()[_selectedIndex],
      backgroundColor: isDarkMode ? Colors.black : Colors.grey[200],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDarkMode
            ? const Color.fromARGB(255, 30, 48, 48)
            : Colors.white,
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: "Commandes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.payments),
            label: "Encaissements",
          ),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Clients"),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: "Articles",
          ),
        ],
      ),
    );
  }
}

// -------------------- WIDGET DASHBOARD CARD --------------------
class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.gradientColors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(12),
        borderRadius: 16,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradientColors),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
