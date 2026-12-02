import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/models/demande.dart';

class DemandeScreen extends StatefulWidget {
  const DemandeScreen({super.key});

  @override
  State<DemandeScreen> createState() => _DemandeScreenState();
}

class _DemandeScreenState extends State<DemandeScreen> {
  final List<String> _types = [
    "Électricité",
    "Plomberie",
    "Climatisation",
    "Informatique",
    "Autre",
  ];
  final List<String> _descriptions = [
    "Panne électrique",
    "Fuite d'eau",
    "Climatisation en panne",
    "Ordinateur ou réseau en panne",
    "Autre problème",
  ];
  final List<String> _localisations = [
    "Bureau 101",
    "Bureau 204",
    "Salle de réunion",
    "Accueil",
    "Entrepôt",
  ];
  final List<String> _priorites = ["Faible", "Moyenne", "Urgente"];

  int _typeIndex = 0;
  int _descriptionIndex = 0;
  int _localisationIndex = 0;
  int _prioriteIndex = 1;

  // temporary test values
  final int clientId = 19;
  final String clientNom = "Ahmed";

  Future<void> _envoyerDemande() async {
    final demande = Demande(
      description: _descriptions[_descriptionIndex],
      clientNom: clientNom,
      localisation: _localisations[_localisationIndex],
      typeIntervention: _types[_typeIndex],
      priorite: _priorites[_prioriteIndex],
      statut: "En attente",
      clientId: clientId,
    );

    await ApiService.ajouterDemande(demande);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Déclarer une panne"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text("Veuillez remplir les informations concernant votre panne.",
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 20),

          // TYPE
          const Text("Type d'intervention",style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _typeIndex > 0
                    ? () {
                        setState(() {
                          _typeIndex--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Text(_types[_typeIndex], style: const TextStyle(fontSize: 20)),
              IconButton(
                onPressed: _typeIndex < _types.length - 1
                    ? () {
                        setState(() {
                          _typeIndex++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // DESCRIPTION
          const Text("Description de la panne",style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _descriptionIndex > 0
                    ? () {
                        setState(() {
                          _descriptionIndex--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  _descriptions[_descriptionIndex],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              IconButton(
                onPressed: _descriptionIndex < _descriptions.length - 1
                    ? () {
                        setState(() {
                          _descriptionIndex++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // LOCALISATION
          const Text("Localisation",style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _localisationIndex > 0
                    ? () {
                        setState(() {
                          _localisationIndex--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  _localisations[_localisationIndex],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
              ),
              IconButton(
                onPressed: _localisationIndex < _localisations.length - 1
                    ? () {
                        setState(() {
                          _localisationIndex++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // PRIORITE
          const Text(
            "Priorité",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: _prioriteIndex > 0
                    ? () {
                        setState(() {
                          _prioriteIndex--;
                        });
                      }
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Text(
                _priorites[_prioriteIndex],
                style: const TextStyle(fontSize: 20),
              ),
              IconButton(
                onPressed: _prioriteIndex < _priorites.length - 1
                    ? () {
                        setState(() {
                          _prioriteIndex++;
                        });
                      }
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: _envoyerDemande,
            icon: const Icon(Icons.send),
            label: const Text("Envoyer la demande"),
          ),
        ],
      ),
    );
  }
}