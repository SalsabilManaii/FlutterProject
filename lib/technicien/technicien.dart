import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/models/demande.dart';

class Technicien extends StatefulWidget {
  final int technicienId;

  const Technicien({
    super.key,
    required this.technicienId,
  });

  @override
  State<Technicien> createState() => _TechnicienState();
}

class _TechnicienState extends State<Technicien> {
  late Future<List<Demande>> demandes;

  @override
  void initState() {
    super.initState();
    demandes = ApiService.getAllDemandes();
  }

  // Refresh the list
  void actualiserDemandes() {
    setState(() {
      demandes = ApiService.getAllDemandes();
    });
  }

  // Change request status
  Future<void> changerStatut(int id, String statut) async {
    try {
      await ApiService.modifierStatut(id, statut);

      setState(() {
        demandes = ApiService.getAllDemandes();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Statut modifié : $statut")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Technicien Dashboard"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: actualiserDemandes,
          ),
        ],
      ),

      body: FutureBuilder<List<Demande>>(
        future: demandes,
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text("Erreur : ${snapshot.error}"),
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Aucune demande disponible"),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {

              Demande demande = snapshot.data![index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: Padding(
                  padding: const EdgeInsets.all(10),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      ListTile(
                        title: Text(
                          demande.typeIntervention,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Description : ${demande.description}"),
                            Text("Localisation : ${demande.localisation}"),
                            Text("Priorité : ${demande.priorite}"),
                            Text("Statut : ${demande.statut}"),
                          ],
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [

                          ElevatedButton(
                            onPressed: demande.id == null
                                ? null
                                : () => changerStatut(
                                    demande.id!,
                                    "EN_COURS",
                                  ),
                            child: const Text("Prendre en charge"),
                          ),

                          const SizedBox(width: 10),

                          ElevatedButton(
                            onPressed: demande.id == null
                                ? null
                                : () => changerStatut(
                                    demande.id!,
                                    "TERMINEE",
                                  ),
                            child: const Text("Terminer"),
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
    );
  }
}
