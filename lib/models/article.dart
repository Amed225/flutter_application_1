class Article {
  int id;
  String nom;
  int quantite;
  double prixUnitaire;

  Article({
    required this.id,
    required this.nom,
    this.quantite = 0,
    this.prixUnitaire = 0,
  });
}
