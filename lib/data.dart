import 'package:hive_flutter/hive_flutter.dart';
import 'models/article.dart';
import 'models/client.dart';
import 'models/commande.dart';
import 'models/encaissement.dart';

late Box _box;

// -------------------- Données --------------------
List<Article> articles = [];
List<Client> clients = [];
List<Commande> commandes = [];
List<Encaissement> encaissements = [];

// ---------------- Conversion Model <-> Map ----------------
Map<String, dynamic> articleToMap(Article a) => {
  'id': a.id,
  'nom': a.nom,
  'quantite': a.quantite,
  'prixUnitaire': a.prixUnitaire,
};

Article articleFromMap(Map m) => Article(
  id: m['id'] ?? 0,
  nom: m['nom'] ?? '',
  quantite: m['quantite'] ?? 0,
  prixUnitaire: (m['prixUnitaire'] ?? 0).toDouble(),
);

Map<String, dynamic> clientToMap(Client c) => {
  'id': c.id,
  'nom': c.nom,
  'telephone': c.telephone,
  'quartier': c.quartier,
  'ville': c.ville,
};

Client clientFromMap(Map m) => Client(
  id: m['id'] ?? 0,
  nom: m['nom'] ?? '',
  telephone: m['telephone'] ?? '',
  quartier: m['quartier'] ?? '',
  ville: m['ville'] ?? '',
);

Map<String, dynamic> commandeToMap(Commande c) => {
  'clientId': c.client.id,
  'livre': c.livre,
  'avance': c.avance,
  'montantPaye': c.montantPaye,
  'articles': c.articles
      .map(
        (ac) => {
          'nom': ac.article.nom,
          'quantite': ac.quantite,
          'prixUnitaire': ac.prixUnitaire,
        },
      )
      .toList(),
};

Commande commandeFromMap(Map m) {
  final clientId = m['clientId'] ?? 0;
  final clientObj = clients.firstWhere(
    (x) => x.id == clientId,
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
            article: Article(
              id: 0,
              nom: a['nom'] ?? '',
              quantite: a['quantite'] ?? 1,
              prixUnitaire: (a['prixUnitaire'] ?? 0).toDouble(),
            ),
            quantite: a['quantite'] ?? 1,
            prixUnitaire: (a['prixUnitaire'] ?? 0).toDouble(),
          ),
        )
        .toList();
  }

  return Commande(
    client: clientObj,
    avance: (m['avance'] ?? 0).toDouble(),
    montantPaye: (m['montantPaye'] ?? 0).toDouble(),
    livre: m['livre'] ?? false,
    articles: articlesList,
  );
}

Map<String, dynamic> encaissementToMap(Encaissement e) => {
  'commandeId': e.commande.client.id,
  'montant': e.montant,
};

Encaissement encaissementFromMap(Map m) {
  final commandeId = m['commandeId'] ?? 0;
  final cmd = commandes.firstWhere(
    (c) => c.client.id == commandeId,
    orElse: () => Commande(
      client: Client(
        id: 0,
        nom: 'Inconnu',
        telephone: '',
        quartier: '',
        ville: '',
      ),
      articles: [],
      avance: 0,
      montantPaye: 0,
      livre: false,
    ),
  );
  return Encaissement(commande: cmd, montant: (m['montant'] ?? 0).toDouble());
}

// ---------------- Hive ----------------
Future<void> initHive() async {
  await Hive.initFlutter();
  _box = await Hive.openBox('appBox');
}

// Sauvegarder toutes les données
Future<void> saveDataToStorage() async {
  await _box.put('articles', articles.map((a) => articleToMap(a)).toList());
  await _box.put('clients', clients.map((c) => clientToMap(c)).toList());
  await _box.put('commandes', commandes.map((c) => commandeToMap(c)).toList());
  await _box.put(
    'encaissements',
    encaissements.map((e) => encaissementToMap(e)).toList(),
  );
}

// Charger toutes les données
Future<void> loadDataFromStorage() async {
  final rawArticles = _box.get('articles') as List<dynamic>? ?? [];
  articles = rawArticles
      .map((m) => articleFromMap(Map<String, dynamic>.from(m)))
      .toList();

  final rawClients = _box.get('clients') as List<dynamic>? ?? [];
  clients = rawClients
      .map((m) => clientFromMap(Map<String, dynamic>.from(m)))
      .toList();

  final rawCommandes = _box.get('commandes') as List<dynamic>? ?? [];
  commandes = rawCommandes
      .map((m) => commandeFromMap(Map<String, dynamic>.from(m)))
      .toList();

  final rawEnc = _box.get('encaissements') as List<dynamic>? ?? [];
  encaissements = rawEnc
      .map((m) => encaissementFromMap(Map<String, dynamic>.from(m)))
      .toList();
}

// ---------------- Données d'exemple ----------------
Future<void> addSampleDataIfEmpty() async {
  if (_box.get('clients') == null || (_box.get('clients') as List).isEmpty) {
    // Clients
    clients = List.generate(
      5,
      (i) => Client(
        id: i + 1,
        nom: "Client ${i + 1}",
        telephone: "07000000${i + 1}",
        quartier: "Quartier ${i + 1}",
        ville: "Bouaké",
      ),
    );

    // Produits
    articles = List.generate(
      5,
      (i) => Article(
        id: i + 1,
        nom: "Produit ${i + 1}",
        quantite: 50 + i,
        prixUnitaire: 500 + (i * 100),
      ),
    );

    // Commandes simples
    commandes = clients.map((c) {
      return Commande(
        client: c,
        avance: 0,
        montantPaye: 0,
        livre: false,
        articles: [
          ArticleCommande(
            article: articles[0],
            quantite: 1,
            prixUnitaire: articles[0].prixUnitaire,
          ),
        ],
      );
    }).toList();

    await saveDataToStorage();
  } else {
    await loadDataFromStorage();
  }
}
