import 'package:flutter/material.dart';
import '../models/article.dart';
import '../data.dart' as appdata;
import '../widgets/glass_container.dart';

class ArticlesScreen extends StatefulWidget {
  const ArticlesScreen({super.key});
  @override
  _ArticlesScreenState createState() => _ArticlesScreenState();
}

class _ArticlesScreenState extends State<ArticlesScreen> {
  final _nomController = TextEditingController();
  final _quantiteController = TextEditingController();
  final _prixUnitaireController = TextEditingController();

  int? _selectedArticleIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Articles")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: GlassContainer(
              child: Column(
                children: [
                  TextField(
                    controller: _nomController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                  ),
                  TextField(
                    controller: _quantiteController,
                    decoration: const InputDecoration(labelText: 'Quantité'),
                    keyboardType: TextInputType.number,
                  ),
                  TextField(
                    controller: _prixUnitaireController,
                    decoration: const InputDecoration(
                      labelText: 'Prix Unitaire',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _ajouterOuModifierArticle,
                    child: Text(
                      _selectedArticleIndex == null ? 'Ajouter' : 'Enregistrer',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: appdata.articles.length,
              itemBuilder: (_, i) {
                final a = appdata.articles[i];
                final prixTotal = a.quantite * a.prixUnitaire;
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.inventory,
                      color: Colors.deepPurple,
                    ),
                    title: Text(a.nom),
                    subtitle: Text(
                      "Quantité: ${a.quantite}, Prix Unitaire: ${a.prixUnitaire} FCFA\nPrix Total: $prixTotal FCFA",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            _nomController.text = a.nom;
                            _quantiteController.text = a.quantite.toString();
                            _prixUnitaireController.text = a.prixUnitaire
                                .toString();
                            _selectedArticleIndex = i;
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            setState(() {
                              appdata.articles.removeAt(i);
                              if (_selectedArticleIndex == i)
                                _selectedArticleIndex = null;
                            });
                            await appdata.saveDataToStorage();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _ajouterOuModifierArticle() async {
    if (_nomController.text.isEmpty ||
        _quantiteController.text.isEmpty ||
        _prixUnitaireController.text.isEmpty)
      return;

    final quantite = int.tryParse(_quantiteController.text) ?? 0;
    final prixUnitaire = double.tryParse(_prixUnitaireController.text) ?? 0.0;

    if (_selectedArticleIndex == null) {
      final newArticle = Article(
        id: appdata.articles.length + 1,
        nom: _nomController.text,
        quantite: quantite,
        prixUnitaire: prixUnitaire,
      );
      setState(() {
        appdata.articles.add(newArticle);
      });
    } else {
      final a = appdata.articles[_selectedArticleIndex!];
      setState(() {
        a.nom = _nomController.text;
        a.quantite = quantite;
        a.prixUnitaire = prixUnitaire;
      });
      _selectedArticleIndex = null;
    }

    await appdata.saveDataToStorage();
    _clearFields();
  }

  void _clearFields() {
    _nomController.clear();
    _quantiteController.clear();
    _prixUnitaireController.clear();
  }
}
