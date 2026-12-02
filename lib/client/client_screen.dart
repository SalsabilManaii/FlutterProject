import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/models/demande.dart';
import 'package:flutter_application_1/client/demande_declare.dart';
import 'package:flutter_application_1/technicien/technicien.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Catalogue",
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const ClientScreen(clientId: 19), // placeholder
    );
  }
}

class ClientScreen extends StatelessWidget {
  final int clientId;

  const ClientScreen({super.key, required this.clientId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.build),
            SizedBox(width: 10),
            Expanded(
              child: Text("Tunisia Smart Maintenance",style: TextStyle(fontSize: 17),),
            ),
          ],
        ),
      actions: [
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.notifications),
        ),
      ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text("Bienvenue dans votre espace client.",style: TextStyle(fontSize: 15, color: Colors.grey),),

          const SizedBox(height: 25),

          Card(
            elevation: 4,
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.home_repair_service, size: 38),
                  const SizedBox(height: 20),
                  const Text("Un problème technique ?",style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold,color: Colors.redAccent,),
                  ),
                  const SizedBox(height: 8),
                  const Text("Déclarez votre panne facilement. ",style: TextStyle(fontSize: 14,),
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Text("Accès rapide",style: TextStyle(fontSize: 21,fontWeight: FontWeight.bold,),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DemandeScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text("Déclarer une panne"),
                  ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DemandesScreen(clientId: clientId),
                ),
              );
            },
            icon: const Icon(Icons.assignment),
            label: const Text("Mes demandes"),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const Technicien(technicienId: 1),
                ),
              );
            },
            icon: const Icon(Icons.engineering),
            label: const Text("Espace technicien"),
          ),
        ],
      ),
    );
  }
}

class DemandesScreen extends StatefulWidget {
  final int clientId;

  const DemandesScreen({super.key, required this.clientId});

  @override
  State<DemandesScreen> createState() => _DemandesScreenState();
}

class _DemandesScreenState extends State<DemandesScreen> {
  late Future<List<Demande>> _futureDemandes;

  @override
  void initState() {
    super.initState();
    _futureDemandes = ApiService.getDemandes(widget.clientId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes demandes"),
      ),
      body: FutureBuilder(
        future: _futureDemandes,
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
                  const Text("Erreur lors du chargement des demandes"),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _futureDemandes =ApiService.getDemandes(widget.clientId);
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text("Réessayer"),
                  ),
                ],
              ),
            );
          }

          final demandes = snapshot.data ?? [];

          if (demandes.isEmpty) {
            return const Center(
              child: Text("Vous n'avez aucune demande pour le moment"),
            );
          }

          return GridView.builder(
            itemCount: demandes.length,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 600,
              mainAxisExtent: 190,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final demande = demandes[index];

              return Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.build, size: 35),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(demande.typeIntervention,style: const TextStyle(fontWeight: FontWeight.bold,fontSize: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text("Description : ${demande.description}"),
                      Text("Localisation : ${demande.localisation}"),
                      Text("Priorité : ${demande.priorite}"),
                      Text("Statut : ${demande.statut}"),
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
