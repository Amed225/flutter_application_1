import 'package:flutter/material.dart';
import '../data.dart' as appdata;
import '../models/commande.dart';
import '../models/encaissement.dart';
import '../widgets/glass_container.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class EncaissementsScreen extends StatefulWidget {
  const EncaissementsScreen({super.key});

  @override
  State<EncaissementsScreen> createState() => _EncaissementsScreenState();
}

class _EncaissementsScreenState extends State<EncaissementsScreen> {
  final Map<Commande, TextEditingController> _controllers = {};
  String _filter = "Tous";

  bool isSameDay(DateTime d1, DateTime d2) =>
      d1.day == d2.day && d1.month == d2.month && d1.year == d2.year;

  List<Commande> get _filteredCommandes {
    if (_filter == "Payées") {
      return appdata.commandes.where((c) => c.restant <= 0).toList();
    } else if (_filter == "Non Payées") {
      return appdata.commandes.where((c) => c.restant > 0).toList();
    }
    return appdata.commandes;
  }

  double get totalEncaisseAujourdHui {
    final today = DateTime.now();
    return appdata.encaissements
        .where((e) => isSameDay(e.date, today))
        .fold(0.0, (sum, e) => sum + e.montant);
  }

  Color _rowColor(int index) => index % 2 == 0
      ? Colors.grey.shade100.withOpacity(0.2)
      : Colors.white.withOpacity(0.2);

  @override
  Widget build(BuildContext context) {
    final commandes = _filteredCommandes;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Encaissements"),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: "Exporter tout en PDF",
            onPressed: _generatePDFAll,
          ),
        ],
      ),
      body: Column(
        children: [
          // Total encaissé du jour
          Padding(
            padding: const EdgeInsets.all(12),
            child: GlassContainer(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Text(
                "Total encaissé aujourd'hui: ${totalEncaisseAujourdHui.toStringAsFixed(0)} FCFA",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          // Filtre
          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                const Text("Filtrer :  "),
                DropdownButton(
                  value: _filter,
                  items: const [
                    DropdownMenuItem(value: "Tous", child: Text("Tous")),
                    DropdownMenuItem(value: "Payées", child: Text("Payées")),
                    DropdownMenuItem(
                      value: "Non Payées",
                      child: Text("Non Payées"),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _filter = value!;
                    });
                  },
                ),
              ],
            ),
          ),

          // Tableau des commandes
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  Colors.blue.shade200,
                ),
                headingTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                dataRowHeight: 70,
                columns: const [
                  DataColumn(label: Text("Client")),
                  DataColumn(label: Text("Commande")),
                  DataColumn(label: Text("Payé")),
                  DataColumn(label: Text("Restant")),
                  DataColumn(label: Text("Status")),
                  DataColumn(label: Text("Montant reçu")),
                  DataColumn(label: Text("Actions")),
                ],
                rows: List.generate(commandes.length, (index) {
                  final c = commandes[index];
                  _controllers.putIfAbsent(c, () => TextEditingController());

                  return DataRow(
                    color: MaterialStateProperty.all(_rowColor(index)),
                    cells: [
                      DataCell(
                        Text(
                          "${c.client.nom}\n${c.client.telephone}",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      DataCell(
                        Text(
                          "CMD-${c.client.id}",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      DataCell(
                        Text(
                          "${c.montantPaye} FCFA",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      DataCell(
                        Text(
                          "${c.restant} FCFA",
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                      DataCell(
                        Icon(
                          c.restant <= 0 ? Icons.check_circle : Icons.cancel,
                          color: c.restant <= 0 ? Colors.green : Colors.red,
                          size: 28,
                        ),
                      ),
                      DataCell(
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _controllers[c],
                            decoration: const InputDecoration(
                              hintText: "FCFA",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ),
                      DataCell(
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.save,
                                color: Colors.blue,
                                size: 28,
                              ),
                              onPressed: () {
                                final montant =
                                    double.tryParse(
                                      _controllers[c]?.text ?? '0',
                                    ) ??
                                    0;
                                if (montant <= 0) return;

                                setState(() {
                                  c.montantPaye += montant;
                                  if (c.montantPaye > c.montantTotal) {
                                    c.montantPaye = c.montantTotal;
                                  }
                                  appdata.encaissements.add(
                                    Encaissement(
                                      commande: c,
                                      montant: montant,
                                      date: DateTime.now(),
                                    ),
                                  );
                                  _controllers[c]?.clear();
                                  appdata.saveDataToStorage();
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 28,
                              ),
                              onPressed: () {
                                setState(() {
                                  appdata.encaissements.removeWhere(
                                    (e) => e.commande == c,
                                  );
                                  c.montantPaye = 0;
                                  appdata.saveDataToStorage();
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.picture_as_pdf,
                                color: Colors.orange,
                                size: 28,
                              ),
                              tooltip: "PDF individuel",
                              onPressed: () async {
                                final pdf = pw.Document();
                                pdf.addPage(
                                  pw.Page(
                                    build: (context) => pw.Column(
                                      crossAxisAlignment:
                                          pw.CrossAxisAlignment.start,
                                      children: [
                                        pw.Text(
                                          "Encaissement - CMD-${c.client.id}",
                                          style: pw.TextStyle(
                                            fontSize: 22,
                                            fontWeight: pw.FontWeight.bold,
                                          ),
                                        ),
                                        pw.SizedBox(height: 10),
                                        pw.Text("Client : ${c.client.nom}"),
                                        pw.Text(
                                          "Téléphone : ${c.client.telephone}",
                                        ),
                                        pw.Text(
                                          "Montant total : ${c.montantTotal} FCFA",
                                        ),
                                        pw.Text(
                                          "Montant payé : ${c.montantPaye} FCFA",
                                        ),
                                        pw.Text(
                                          "Montant restant : ${c.restant} FCFA",
                                        ),
                                        pw.SizedBox(height: 10),
                                        pw.Text("Articles :"),
                                        pw.Column(
                                          children: c.articles
                                              .map(
                                                (ac) => pw.Text(
                                                  "${ac.article.nom} x ${ac.quantite} = ${ac.article.prixUnitaire * ac.quantite} FCFA",
                                                ),
                                              )
                                              .toList(),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                await Printing.layoutPdf(
                                  onLayout: (format) => pdf.save(),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generatePDFAll() async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "Rapport des Encaissements",
              style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              "Date : ${DateTime.now().toLocal().toString().split(' ')[0]}",
            ),
            pw.SizedBox(height: 20),
            pw.Table.fromTextArray(
              headers: [
                "Client",
                "Commande",
                "Total",
                "Payé",
                "Restant",
                "Status",
                "Date",
              ],
              data: _filteredCommandes.map((c) {
                return [
                  c.client.nom,
                  "CMD-${c.client.id}",
                  "${c.montantTotal} FCFA",
                  "${c.montantPaye} FCFA",
                  "${c.restant} FCFA",
                  c.restant <= 0 ? "Payée" : "Incomplète",
                  c.date.toLocal().toString().split(' ')[0],
                ];
              }).toList(),
            ),
          ],
        ),
      ),
    );
    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }
}
