import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/models/demande.dart';

class Technicien extends StatefulWidget {
  final int technicienId;

  const Technicien({super.key, required this.technicienId});

  @override
  State<Technicien> createState() => _TechnicienState();
}

class _TechnicienState extends State<Technicien> {
  bool _acceptee = false;
  late Future<List<Demande>> demandes;

  @override
  void initState() {
    super.initState();
    demandes = ApiService.getAllDemandes();
  }

  List<Demande> _afficher(List<Demande> liste) => _acceptee
      ? liste.where((d) => d.statut.toLowerCase() == "accepted").toList()
      : liste;

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text("Technicien Dashboard"),
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text("les demandes acceptées"),
            value: _acceptee,
            onChanged: (valeur) {
              setState(() {
              _acceptee = valeur;
              });
            },
          ),
          Expanded(
            child: FutureBuilder<List<Demande>>(
              future: demandes,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 64),
                        const SizedBox(height: 12),
                        const Text("Erreur de chargement"),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            setState(() {
                              demandes = ApiService.getAllDemandes();
                            });
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text("Réessayer"),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: _afficher(snapshot.data ?? []).length,
                  itemBuilder: (context, index) {
                    final demande = _afficher(snapshot.data ?? [])[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Type: ${demande.typeIntervention}"),
                            Text("Description: ${demande.description}"),
                            Text("Localisation: ${demande.localisation}"),
                            Text("Statut: ${demande.statut}"),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    await ApiService.updateStatut(
                                        demande.id!, "accepted");
                                    setState(() {
                                      demandes = ApiService.getAllDemandes();
                                    });
                                  },
                                  child: const Text("Accepter"),
                                ),
                                const SizedBox(width: 10),
                                ElevatedButton(
                                  onPressed: () {
                                    print("Demande refusée");
                                  },
                                  child: const Text("Refuser"),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}