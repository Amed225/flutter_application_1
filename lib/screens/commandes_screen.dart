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
  Map<Article, int> selectedArticles = {};
  Map<Article, TextEditingController> prixControllers = {};
  final TextEditingController avanceController = TextEditingController();
  double montantPaye = 0;

  DateTime? startDate;
  DateTime? endDate;

  Color _rowColor(int index) => index % 2 == 0
      ? Colors.blue.shade50.withOpacity(0.2)
      : Colors.white.withOpacity(0.2);

  @override
  void dispose() {
    avanceController.dispose();
    prixControllers.forEach((_, ctrl) => ctrl.dispose());
    super.dispose();
  }

  double get totalCommande {
    double total = 0;
    selectedArticles.forEach((article, qty) {
      double prix = double.tryParse(prixControllers[article]?.text ?? '') ?? 0;
      if (prix > 0 && qty > 0) total += prix * qty;
    });
    return total;
  }

  double get totalAvecMontantPaye => totalCommande - montantPaye;

  @override
  Widget build(BuildContext context) {
    List<Commande> filteredCommandes = appdata.commandes;
    if (startDate != null) {
      filteredCommandes = filteredCommandes
          .where(
            (c) => c.date.isAfter(startDate!.subtract(const Duration(days: 1))),
          )
          .toList();
    }
    if (endDate != null) {
      filteredCommandes = filteredCommandes
          .where((c) => c.date.isBefore(endDate!.add(const Duration(days: 1))))
          .toList();
    }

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
            // ------------------ Création / modification de commande ------------------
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
                              'Prix',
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
                          prixControllers[article] = TextEditingController();
                        }

                        double prix =
                            double.tryParse(
                              prixControllers[article]?.text ?? '',
                            ) ??
                            0;
                        double total = (prix > 0 && qty > 0) ? prix * qty : 0;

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
                                    selectedArticles[article] = value ?? 0;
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
                                  hintText: 'Prix',
                                  border: InputBorder.none,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Text(
                                total > 0 ? total.toStringAsFixed(0) : '',
                              ),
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
                    "Reste à payer: ${totalAvecMontantPaye.toStringAsFixed(0)} FCFA",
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

            const SizedBox(height: 24),

            // ------------------ Filtres de date ------------------
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: startDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => startDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        startDate != null
                            ? "Début: ${startDate!.toLocal().toString().split(' ')[0]}"
                            : "Sélectionner date début",
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: GestureDetector(
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: endDate ?? DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) setState(() => endDate = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        endDate != null
                            ? "Fin: ${endDate!.toLocal().toString().split(' ')[0]}"
                            : "Sélectionner date fin",
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: "Réinitialiser filtres",
                  onPressed: () {
                    setState(() {
                      startDate = null;
                      endDate = null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ------------------ Liste des commandes filtrées ------------------
            const Text(
              "Commandes",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            filteredCommandes.isEmpty
                ? const Text("Aucune commande")
                : Column(
                    children: filteredCommandes.map((c) {
                      return GlassContainer(
                        padding: const EdgeInsets.all(12),
                        borderRadius: 16,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "${c.client.nom} - ${c.client.telephone}",
                                      ),
                                      Text(
                                        "Avance: ${c.avance.toStringAsFixed(0)} FCFA",
                                      ),
                                      Text(
                                        "Total: ${c.montantTotal.toStringAsFixed(0)} FCFA",
                                      ),
                                      Text(
                                        "Reste: ${(c.montantTotal - c.avance).toStringAsFixed(0)} FCFA",
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.picture_as_pdf),
                                  onPressed: () => _generatePDF(c),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => _deleteCommande(c),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Table(
                              border: TableBorder.all(
                                color: Colors.grey.shade300,
                              ),
                              columnWidths: const {
                                0: FlexColumnWidth(3),
                                1: FlexColumnWidth(1),
                                2: FlexColumnWidth(1),
                                3: FlexColumnWidth(1),
                              },
                              children: [
                                const TableRow(
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent,
                                  ),
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Text(
                                        "Produit",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Text(
                                        "Qté",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Text(
                                        "Prix",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.all(4.0),
                                      child: Text(
                                        "Total",
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                                ...c.articles.map((ac) {
                                  return TableRow(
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
                                        child: Text(
                                          ac.total.toStringAsFixed(0),
                                        ),
                                      ),
                                    ],
                                  );
                                }).toList(),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Checkbox(
                                  value: c.livre,
                                  onChanged: (v) =>
                                      setState(() => c.livre = v ?? false),
                                ),
                                Text(
                                  c.livre ? "Livré" : "Non livré",
                                  style: TextStyle(
                                    color: c.livre ? Colors.green : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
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
      double prix = double.tryParse(prixControllers[article]?.text ?? '') ?? 0;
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
      date: DateTime.now(),
    );

    setState(() {
      appdata.commandes.add(nouvelleCommande);
      appdata.saveDataToStorage();
      selectedClient = null;
      selectedArticles = {};
      montantPaye = 0;
      avanceController.clear();
      prixControllers.clear();
    });
  }

  void _deleteCommande(Commande c) {
    setState(() {
      c.articles.forEach((ac) => ac.article.quantite += ac.quantite);
      appdata.commandes.remove(c);
      appdata.saveDataToStorage();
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
                      "${c.client.nom} - ${c.client.telephone} - ${c.date.toLocal().toString().split(' ')[0]}",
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

  Future<void> _generatePDF(Commande c) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "Commande: ${c.client.nom} - ${c.date.toLocal().toString().split(' ')[0]}",
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                ),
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
            ],
          );
        },
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
