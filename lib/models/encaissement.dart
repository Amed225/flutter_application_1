import 'commande.dart';

class Encaissement {
  Commande commande;
  double montant;
  DateTime date; // ⚡ Pour savoir quand l'encaissement a été fait

  Encaissement({
    required this.commande,
    required this.montant,
    DateTime? date, // optionnel, par défaut maintenant
  }) : date = date ?? DateTime.now();

  // ----------------- Convert <-> Map pour Hive -----------------
  Map<String, dynamic> toMap() => {
    'commandeId': commande.client.id, // ou un id de commande si tu en as
    'montant': montant,
    'date': date.toIso8601String(),
  };

  factory Encaissement.fromMap(
    Map<String, dynamic> m,
    List<Commande> commandes,
  ) {
    final cmdId = m['commandeId'] ?? 0;
    final cmd = commandes.firstWhere(
      (c) => c.client.id == cmdId,
      orElse: () => Commande(
        client: cmdId as dynamic,
        articles: [],
        avance: 0,
        montantPaye: 0,
        livre: false,
      ),
    );

    return Encaissement(
      commande: cmd,
      montant: (m['montant'] ?? 0).toDouble(),
      date: DateTime.tryParse(m['date'] ?? '') ?? DateTime.now(),
    );
  }
}
