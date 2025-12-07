import 'package:flutter/material.dart';
import '../models/commande.dart';
import '../models/client.dart';
import '../models/article.dart';
import '../data.dart' as appdata;
import '../widgets/glass_container.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CommandesScreen extends StatefulWidget {
  const CommandesScreen({super.key});

  @override
  _CommandesScreenState createState() => _CommandesScreenState();
}

class _CommandesScreenState extends State<CommandesScreen> {
  Client? selectedClient;
  double montantPaye = 0;
  Map<Article, int> selectedArticles = {};
  Map<Article, TextEditingController> prixControllers = {};
  final TextEditingController avanceController = TextEditingController();

  double get totalCommande {
    double total = 0;
    selectedArticles.forEach((article, qty) {
      double prix =
          double.tryParse(prixControllers[article]?.text ?? '') ??
          article.prixUnitaire;
      total += prix * qty;
    });
    return total;
  }

  double get totalAvecMontantPaye => totalCommande - montantPaye;

  Color _rowColor(int index) =>
      index % 2 == 0 ? Colors.blue.shade50 : Colors.white;

  @override
  void dispose() {
    avanceController.dispose();
    prixControllers.forEach((_, ctrl) => ctrl.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Commandes"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _generatePDFGlobal,
            tooltip: "Exporter PDF global",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Formulaire ajout commande
            GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<Client>(
                    isExpanded: true,
                    value: selectedClient,
                    hint: const Text("Sélectionner un client"),
                    items: appdata.clients.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(
                          "${c.nom} - ${c.telephone} - ${c.quartier}, ${c.ville}",
                        ),
                      );
                    }).toList(),
                    onChanged: (c) => setState(() => selectedClient = c),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Produits disponibles",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Table(
                    border: TableBorder.all(color: Colors.grey.shade300),
                    columnWidths: const {
                      0: FlexColumnWidth(3),
                      1: FlexColumnWidth(2),
                      2: FlexColumnWidth(2),
                      3: FlexColumnWidth(2),
                      4: FlexColumnWidth(2),
                    },
                    children: [
                      const TableRow(
                        decoration: BoxDecoration(color: Colors.blueAccent),
                        children: [
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text(
                              'Produit',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text(
                              'Quantité',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text(
                              'Prix Unitaire',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text(
                              'Total',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.all(4.0),
                            child: Text(
                              'Stock dispo',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                      ...appdata.articles.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Article article = entry.value;
                        int qty = selectedArticles[article] ?? 0;

                        if (!prixControllers.containsKey(article)) {
                          prixControllers[article] =
                              TextEditingController(); // vide par défaut
                        }

                        double prix =
                            double.tryParse(prixControllers[article]!.text) ??
                            article.prixUnitaire;
                        double total = prix * qty;

                        return TableRow(
                          decoration: BoxDecoration(color: _rowColor(idx)),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(article.nom),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: DropdownButton<int>(
                                value: qty > 0 ? qty : null,
                                hint: const Text("0"),
                                items:
                                    List.generate(
                                          article.quantite,
                                          (i) => i + 1,
                                        )
                                        .map(
                                          (q) => DropdownMenuItem(
                                            value: q,
                                            child: Text(q.toString()),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (value) {
                                  setState(() {
                                    if (value == null || value == 0)
                                      selectedArticles.remove(article);
                                    else
                                      selectedArticles[article] = value;
                                  });
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: TextField(
                                controller: prixControllers[article],
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  hintText: 'Prix', // champ vide
                                  border: InputBorder.none,
                                ),
                                onChanged: (_) =>
                                    setState(() {}), // recalcul total
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(total.toStringAsFixed(0)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(article.quantite.toString()),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Total commande: ${totalCommande.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  TextField(
                    controller: avanceController,
                    decoration: const InputDecoration(
                      labelText: "Montant payé en avance",
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => montantPaye = double.tryParse(v) ?? 0),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Total après avance: ${totalAvecMontantPaye.toStringAsFixed(0)} FCFA",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: ajouterCommande,
                    child: const Text("Ajouter la commande"),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Liste des commandes existantes
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: appdata.commandes.length,
              itemBuilder: (_, i) {
                final c = appdata.commandes[i];
                double restant = c.montantTotal - c.montantPaye - c.avance;

                return GlassContainer(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "${c.client.nom} - ${c.client.telephone}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Row(
                            children: [
                              Column(
                                children: [
                                  Checkbox(
                                    value: c.livre,
                                    onChanged: (value) {
                                      setState(() {
                                        c.livre = value ?? false;
                                        appdata.saveDataToStorage();
                                      });
                                    },
                                    fillColor:
                                        MaterialStateProperty.resolveWith<
                                          Color
                                        >((states) {
                                          if (states.contains(
                                            MaterialState.selected,
                                          )) {
                                            return Colors.green;
                                          }
                                          return Colors.red;
                                        }),
                                  ),
                                  Text(
                                    c.livre ? "Livré" : "Non livré",
                                    style: TextStyle(
                                      color: c.livre
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(Icons.picture_as_pdf),
                                onPressed: () => _generatePDFCommande(c),
                                tooltip: "PDF commande",
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  setState(() {
                                    appdata.commandes.removeAt(i);
                                    appdata.saveDataToStorage();
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      Table(
                        border: TableBorder.all(color: Colors.grey.shade300),
                        children: [
                          const TableRow(
                            decoration: BoxDecoration(color: Colors.blueAccent),
                            children: [
                              Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Text(
                                  'Produit',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Text(
                                  'Quantité',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Text(
                                  'Prix Unitaire',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Text(
                                  'Total',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          ...c.articles.map(
                            (ac) => TableRow(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(ac.article.nom),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(ac.quantite.toString()),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(
                                    ac.prixUnitaire.toStringAsFixed(0),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: Text(ac.total.toStringAsFixed(0)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Montant total: ${c.montantTotal.toStringAsFixed(0)} FCFA",
                      ),
                      Text(
                        "Montant payé en avance: ${c.avance.toStringAsFixed(0)} FCFA",
                      ),
                      Text(
                        "Montant restant: ${restant.toStringAsFixed(0)} FCFA",
                      ),
                      const SizedBox(height: 8),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void ajouterCommande() {
    if (selectedClient == null || selectedArticles.isEmpty) return;

    List<ArticleCommande> articlesList = [];
    selectedArticles.forEach((article, qty) {
      double prix =
          double.tryParse(prixControllers[article]?.text ?? '') ??
          article.prixUnitaire;
      articlesList.add(
        ArticleCommande(article: article, quantite: qty, prixUnitaire: prix),
      );
      article.quantite -= qty;
    });

    final nouvelleCommande = Commande(
      client: selectedClient!,
      articles: articlesList,
      avance: montantPaye,
      montantPaye: 0,
      livre: false,
    );

    setState(() {
      appdata.commandes.add(nouvelleCommande);
      appdata.saveDataToStorage();
      selectedClient = null;
      selectedArticles = {};
      montantPaye = 0;
      avanceController.clear();
    });
  }

  Future<void> _generatePDFGlobal() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Commandes globales",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              ...appdata.commandes.map((c) {
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "${c.client.nom} - ${c.client.telephone}",
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Table.fromTextArray(
                      headers: ["Produit", "Qté", "Prix U.", "Total"],
                      data: c.articles
                          .map(
                            (ac) => [
                              ac.article.nom,
                              ac.quantite,
                              ac.prixUnitaire.toStringAsFixed(0),
                              ac.total.toStringAsFixed(0),
                            ],
                          )
                          .toList(),
                    ),
                    pw.SizedBox(height: 10),
                  ],
                );
              }),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  Future<void> _generatePDFCommande(Commande c) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Commande de ${c.client.nom}",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Text("Téléphone: ${c.client.telephone}"),
              pw.Table.fromTextArray(
                headers: ["Produit", "Qté", "Prix U.", "Total"],
                data: c.articles
                    .map(
                      (ac) => [
                        ac.article.nom,
                        ac.quantite,
                        ac.prixUnitaire.toStringAsFixed(0),
                        ac.total.toStringAsFixed(0),
                      ],
                    )
                    .toList(),
              ),
              pw.SizedBox(height: 10),
              pw.Text(
                "Montant total: ${c.montantTotal.toStringAsFixed(0)} FCFA",
              ),
              pw.Text("Montant payé: ${c.avance.toStringAsFixed(0)} FCFA"),
              pw.Text(
                "Montant restant: ${(c.montantTotal - c.avance).toStringAsFixed(0)} FCFA",
              ),
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
