import 'article.dart';
import 'client.dart';

class ArticleCommande {
  Article article;
  int quantite;
  double prixUnitaire; // prix que l'on peut saisir manuellement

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
  double montantPaye; // montant payé via encaissements
  double avance; // montant payé à la création de la commande
  bool livre;

  Commande({
    required this.client,
    required this.articles,
    this.montantPaye = 0,
    this.avance = 0,
    this.livre = false,
  });

  // Total de la commande en fonction des prix saisis
  double get montantTotal => articles.fold(0, (sum, a) => sum + a.total);

  // Total restant à payer
  double get restant => montantTotal - (montantPaye + avance);
}
