import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/login.dart';
import 'package:flutter_application_1/models/demande.dart';
import 'package:flutter_application_1/client/demande_declare.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginPage(
        clientPageBuilder: (clientId) {
          return ClientScreen(clientId: clientId);
        },
      ),
    );
  }
}

class ClientScreen extends StatefulWidget {
  final int clientId;

  const ClientScreen({super.key,required this.clientId,});

  @override
  State<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends State<ClientScreen> {
  int _selectedIndex = 0;


  late Future<List<Demande>> _futureDemandes;

  // Used when modifying an existing demande
  Demande? _demandeEnModification;

  @override
  void initState() {
    super.initState();
    _chargerDemandes();
  }

  // Reload demandes from Spring Boot
  void _chargerDemandes() {
    _futureDemandes = ApiService.getDemandes(widget.clientId);
  }

  // Called after creating or modifying a demande
  void _apresEnregistrement() {
    setState(() {
      _demandeEnModification = null;
      _chargerDemandes();
      _selectedIndex = 1;
    });
  }

  // Open the modification form
  void _modifierDemande(Demande demande) {
    setState(() {
      _demandeEnModification = demande;
      _selectedIndex = 2;
    });
  }

  // Delete confirmation
  Future<void> _confirmerSuppression(Demande demande) async {
    if (demande.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible de supprimer : ID introuvable"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmation = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text("Supprimer la demande ?"),
          content: const Text("Voulez-vous vraiment supprimer cette demande ? ",),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text("Annuler"),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(Icons.delete),
              label: const Text("Supprimer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );

    if (confirmation != true) return;

    try {
      await ApiService.supprimerDemande(demande.id!);

      if (!mounted) return;

      setState(() {
        _chargerDemandes();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Demande supprimée avec succès !"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur lors de la suppression : $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Bottom navigation
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;

      // A normal click on Déclarer opens a new form
      if (index == 2) {
        _demandeEnModification = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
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
            icon: const Icon(Icons.notifications),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
          ),
        ],
      ),

      body: afficherPage(),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Accueil",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: "Mes demandes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle),
            label: "Déclarer",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }

  // Display selected page
  Widget afficherPage() {
    if (_selectedIndex == 0) {
  return _buildAccueilPage();
}

    if (_selectedIndex == 1) {
      return _buildDemandesPage();
    }

    if (_selectedIndex == 2) {
      return DeclarerDemandeScreen(
        demande: _demandeEnModification,
        onDemandeAjoutee: _apresEnregistrement,
      );
    }

    return const Center(
      child: Text("Mon profil"),
    );
  }
  
Widget _buildAccueilPage() {
  return SingleChildScrollView(
    padding: const EdgeInsets.all(20),

    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // WELCOME SECTION
        const SizedBox(height: 10),

        const SizedBox(height: 5),

        const Text(
          "Bienvenue dans votre espace client.",
          style: TextStyle(
            fontSize: 15,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 25),

        // MAIN BLUE BANNER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),

          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF1565C0),
                Color(0xFF42A5F5),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),

            borderRadius: BorderRadius.circular(22),

            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.25),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Row(
                children: [
                  Icon(
                    Icons.home_repair_service,
                    color: Colors.white,
                    size: 38,
                  ),
                  Spacer(),
                  Icon(
                    Icons.settings,
                    color: Colors.white70,
                    size: 30,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Text("Un problème technique ?",style: TextStyle(color: Colors.white,fontSize: 22,fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text("Déclarez votre panne facilement. ""Notre équipe est là pour vous accompagner.",style: TextStyle(color: Colors.white,fontSize: 14,height: 1.5,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _demandeEnModification = null;
                    _selectedIndex = 2;
                  });
                },

                icon: const Icon(Icons.add),

                label: const Text(
                  "Déclarer une panne",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        // QUICK ACCESS TITLE
        const Text(
          "Accès rapide",
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF172B4D),
          ),
        ),

        const SizedBox(height: 15),

        // MY REQUESTS
        _buildAccueilCard(
          icon: Icons.assignment_outlined,
          title: "Mes demandes",
          description: "Consultez et gérez vos demandes",
          color: Colors.blue,
          onTap: () {
            setState(() {
              _selectedIndex = 1;
              _chargerDemandes();
            });
          },
        ),

        const SizedBox(height: 12),

        // PROFILE
        _buildAccueilCard(
          icon: Icons.person_outline,
          title: "Mon profil",
          description: "Consultez vos informations personnelles",
          color: Colors.deepPurple,
          onTap: () {
            setState(() {
              _selectedIndex = 3;
            });
          },
        ),

        const SizedBox(height: 20),
      ],
    ),
  );
}


// REUSABLE QUICK ACCESS CARD
Widget _buildAccueilCard({
  required IconData icon,
  required String title,
  required String description,
  required Color color,
  required VoidCallback onTap,
}) {
  return Card(
    elevation: 2,
    shadowColor: Colors.black12,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),

    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),

      leading: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),

        child: Icon(
          icon,
          color: color,
          size: 28,
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),

      subtitle: Text(description),

      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: Colors.grey,
      ),

      onTap: onTap,
    ),
  );
}


  // Display demandes from the database
  Widget _buildDemandesPage() {
    return FutureBuilder<List<Demande>>(
      future: _futureDemandes,
      builder: (context, snapshot) {
        // Loading
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        // Error
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Erreur lors du chargement des demandes",
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _chargerDemandes();
                    });
                  },
                  child: const Text("Réessayer"),
                ),
              ],
            ),
          );
        }

        // Empty list
        final demandes = snapshot.data ?? [];

        if (demandes.isEmpty) {
          return const Center(
            child: Text(
              "Vous n'avez aucune demande pour le moment",
            ),
          );
        }

        // Display cards
        return ListView.builder(
          itemCount: demandes.length,
          itemBuilder: (context, index) {
            final demande = demandes[index];

            
return Card(
  margin: const EdgeInsets.all(10),
  elevation: 3,

  child: Column(
    children: [
      ListTile(
        leading: const Icon(
          Icons.build,
          color: Colors.blue,
          size: 35,
        ),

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

        isThreeLine: true,
      ),

      // Modify and Delete buttons
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton.icon(
            onPressed: () {
              _modifierDemande(demande);
            },
            icon: const Icon(Icons.edit),
            label: const Text("Modifier"),
          ),

          TextButton.icon(
            onPressed: () {
              _confirmerSuppression(demande);
            },
            icon: const Icon(
              Icons.delete,
              color: Colors.red,
            ),
            label: const Text(
              "Supprimer",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    ],
  ),
);

          },
        );
      },
    );
  }

}

// Notification screen
class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text("Aucune notification pour le moment"),
      ),
    );
  }
}
