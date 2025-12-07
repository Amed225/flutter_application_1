import 'article.dart';
import 'client.dart';

class ArticleCommande {
  Article article;
  int quantite;
  double prixUnitaire;

  ArticleCommande({
    required this.article,
    required this.quantite,
    required this.prixUnitaire,
  });

  double get total => prixUnitaire * quantite;
}

class Commande {
  Client client;
  List<ArticleCommande> articles;
  double montantPaye;
  double avance;
  bool livre;
  DateTime date; // ⚡ Nouveau champ date

  Commande({
    required this.client,
    required this.articles,
    this.montantPaye = 0,
    this.avance = 0,
    this.livre = false,
    DateTime? date, // optionnel à la création
  }) : date = date ?? DateTime.now();

  double get montantTotal => articles.fold(0, (sum, a) => sum + a.total);
  double get restant => montantTotal - (montantPaye + avance);

  // ----------------- Convert <-> Map pour Hive -----------------
  Map<String, dynamic> toMap() => {
    'clientId': client.id,
    'articles': articles
        .map(
          (ac) => {
            'nom': ac.article.nom,
            'quantite': ac.quantite,
            'prixUnitaire': ac.prixUnitaire,
          },
        )
        .toList(),
    'montantPaye': montantPaye,
    'avance': avance,
    'livre': livre,
    'date': date.toIso8601String(),
  };

  factory Commande.fromMap(
    Map<String, dynamic> m,
    List<Client> clients,
    List<Article> articlesDisponibles,
  ) {
    final clientId = m['clientId'] ?? 0;
    final clientObj = clients.firstWhere(
      (c) => c.id == clientId,
      orElse: () => Client(
        id: clientId,
        nom: 'Inconnu',
        telephone: '',
        quartier: '',
        ville: '',
      ),
    );

    List<ArticleCommande> articlesList = [];
    if (m['articles'] != null) {
      articlesList = List<Map>.from(m['articles'])
          .map(
            (a) => ArticleCommande(
              article: articlesDisponibles.firstWhere(
                (art) => art.nom == a['nom'],
                orElse: () => Article(
                  id: 0,
                  nom: a['nom'] ?? 'Inconnu',
                  quantite: 0,
                  prixUnitaire: 0,
                ),
              ),
              quantite: a['quantite'] ?? 1,
              prixUnitaire: (a['prixUnitaire'] ?? 0).toDouble(),
            ),
          )
          .toList();
    }

    return Commande(
      client: clientObj,
      articles: articlesList,
      montantPaye: (m['montantPaye'] ?? 0).toDouble(),
      avance: (m['avance'] ?? 0).toDouble(),
      livre: m['livre'] ?? false,
      date: DateTime.tryParse(m['date'] ?? '') ?? DateTime.now(),
    );
  }
}
