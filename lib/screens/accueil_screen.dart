import 'package:flutter/material.dart';
import '../data.dart';
import '../widgets/glass_container.dart';

class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // ------------------- Calcul des valeurs pour le dashboard -------------------
    int totalArticles = articles.length;
    int totalClients = clients.length;

    // Commandes
    int commandesPayees = commandes.where((c) => c.restant <= 0).length;
    int commandesNonPayees = commandes
        .where((c) => c.avance + c.montantPaye == 0)
        .length;
    int commandesAvance = commandes
        .where((c) => c.avance + c.montantPaye > 0 && c.restant > 0)
        .length;

    // Encaissements
    double totalEncaisse = encaissements.fold(0.0, (sum, e) => sum + e.montant);

    // ------------------- UI -------------------
    return Scaffold(
      appBar: AppBar(
        title: const Text("ROUMBA'SERVICE"),
        centerTitle: true,
        backgroundColor: Colors.deepPurpleAccent,
      ),
      body: Column(
        children: [
          // Dashboard en haut
          Expanded(
            flex: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.3,
                children: [
                  DashboardCard(
                    title: 'Articles',
                    value: totalArticles.toString(),
                    icon: Icons.inventory_2,
                    gradientColors: [Colors.purpleAccent, Colors.deepPurple],
                    onTap: () => Navigator.pushNamed(context, '/articles'),
                  ),
                  DashboardCard(
                    title: 'Clients',
                    value: totalClients.toString(),
                    icon: Icons.people,
                    gradientColors: [Colors.lightBlueAccent, Colors.blue],
                    onTap: () => Navigator.pushNamed(context, '/clients'),
                  ),
                  DashboardCard(
                    title: 'Commandes Payées',
                    value: commandesPayees.toString(),
                    icon: Icons.check_circle,
                    gradientColors: [Colors.lightGreenAccent, Colors.green],
                    onTap: () => Navigator.pushNamed(context, '/commandes'),
                  ),
                  DashboardCard(
                    title: 'Commandes Non Payées',
                    value: commandesNonPayees.toString(),
                    icon: Icons.cancel,
                    gradientColors: [Colors.redAccent, Colors.red],
                    onTap: () => Navigator.pushNamed(context, '/commandes'),
                  ),
                  DashboardCard(
                    title: 'Commandes Avance',
                    value: commandesAvance.toString(),
                    icon: Icons.pending,
                    gradientColors: [Colors.orangeAccent, Colors.deepOrange],
                    onTap: () => Navigator.pushNamed(context, '/commandes'),
                  ),
                  DashboardCard(
                    title: 'Encaissements',
                    value: "${totalEncaisse.toStringAsFixed(0)} FCFA",
                    icon: Icons.monetization_on,
                    gradientColors: [Colors.cyanAccent, Colors.teal],
                    onTap: () => Navigator.pushNamed(context, '/encaissements'),
                  ),
                ],
              ),
            ),
          ),

          // Barre d'accès rapide en bas
          Container(
            height: 80,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.purpleAccent.withOpacity(0.6),
                  Colors.deepPurple.withOpacity(0.6),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                BottomIconButton(
                  icon: Icons.home,
                  label: "Accueil",
                  color: Colors.white,
                  onTap: () {},
                ),
                BottomIconButton(
                  icon: Icons.inventory_2,
                  label: "Articles",
                  color: Colors.white,
                  onTap: () => Navigator.pushNamed(context, '/articles'),
                ),
                BottomIconButton(
                  icon: Icons.people,
                  label: "Clients",
                  color: Colors.white,
                  onTap: () => Navigator.pushNamed(context, '/clients'),
                ),
                BottomIconButton(
                  icon: Icons.assignment,
                  label: "Commandes",
                  color: Colors.white,
                  onTap: () => Navigator.pushNamed(context, '/commandes'),
                ),
                BottomIconButton(
                  icon: Icons.monetization_on,
                  label: "Encaissements",
                  color: Colors.white,
                  onTap: () => Navigator.pushNamed(context, '/encaissements'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------- Widgets -------------------
class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.gradientColors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: gradientColors),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 36, color: Colors.white),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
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

class BottomIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const BottomIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 28, color: color),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: color, fontSize: 12)),
        ],
      ),
    );
  }
}
