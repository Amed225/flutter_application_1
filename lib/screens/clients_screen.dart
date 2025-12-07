import 'package:flutter/material.dart';
import '../models/client.dart';
import '../data.dart' as appdata;
import '../widgets/glass_container.dart'; // ton widget pour effet vitre

class ClientsScreen extends StatefulWidget {
  const ClientsScreen({super.key});
  @override
  _ClientsScreenState createState() => _ClientsScreenState();
}

class _ClientsScreenState extends State<ClientsScreen> {
  final _nomController = TextEditingController();
  final _telController = TextEditingController();
  final _quartierController = TextEditingController();
  final _villeController = TextEditingController();
  int? _selectedClientIndex; // index du client sélectionné pour modification

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Clients")),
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
                    controller: _telController,
                    decoration: const InputDecoration(labelText: 'Téléphone'),
                    keyboardType: TextInputType.phone,
                  ),
                  TextField(
                    controller: _quartierController,
                    decoration: const InputDecoration(labelText: 'Quartier'),
                  ),
                  TextField(
                    controller: _villeController,
                    decoration: const InputDecoration(labelText: 'Ville'),
                  ),
                  const SizedBox(height: 8),
                  // Bouton unique pour Ajouter ou Enregistrer modification
                  ElevatedButton(
                    onPressed: _ajouterOuModifierClient,
                    child: Text(
                      _selectedClientIndex == null ? 'Ajouter' : 'Enregistrer',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: appdata.clients.length,
              itemBuilder: (_, i) {
                final c = appdata.clients[i];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.person, color: Colors.deepPurple),
                    title: Text("${c.nom} - ${c.telephone}"),
                    subtitle: Text("${c.quartier}, ${c.ville}"),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Icone pour modifier
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () {
                            _nomController.text = c.nom;
                            _telController.text = c.telephone;
                            _quartierController.text = c.quartier;
                            _villeController.text = c.ville;
                            _selectedClientIndex = i; // on mémorise l'index
                          },
                        ),
                        // Icone pour supprimer
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            setState(() {
                              appdata.clients.removeAt(i);
                              if (_selectedClientIndex == i)
                                _selectedClientIndex = null;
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

  Future<void> _ajouterOuModifierClient() async {
    if (_nomController.text.isEmpty || _telController.text.isEmpty) return;

    if (_selectedClientIndex == null) {
      // Ajouter
      final newClient = Client(
        id: appdata.clients.length + 1,
        nom: _nomController.text,
        telephone: _telController.text,
        quartier: _quartierController.text,
        ville: _villeController.text,
      );
      setState(() {
        appdata.clients.add(newClient);
      });
    } else {
      // Modifier le client sélectionné
      final c = appdata.clients[_selectedClientIndex!];
      setState(() {
        c.nom = _nomController.text;
        c.telephone = _telController.text;
        c.quartier = _quartierController.text;
        c.ville = _villeController.text;
      });
      _selectedClientIndex = null; // réinitialiser la sélection
    }

    await appdata.saveDataToStorage();
    _clearFields();
  }

  void _clearFields() {
    _nomController.clear();
    _telController.clear();
    _quartierController.clear();
    _villeController.clear();
  }
}
