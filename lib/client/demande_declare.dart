import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'package:flutter_application_1/models/demande.dart';


class DeclarerDemandeScreen extends StatefulWidget {
  final VoidCallback onDemandeAjoutee;
  final Demande? demande;

  const DeclarerDemandeScreen({
    super.key,
    required this.onDemandeAjoutee,
    this.demande,
  });

  @override
  State<DeclarerDemandeScreen> createState() =>
      _DeclarerDemandeScreenState();
}

class _DeclarerDemandeScreenState
    extends State<DeclarerDemandeScreen> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _descriptionController =
      TextEditingController();

  final TextEditingController _localisationController =
      TextEditingController();

  String? _typeIntervention;
  String _priorite = "Moyenne";

  bool _chargement = false;

  @override
void initState() {
  super.initState();

  if (widget.demande != null) {
    _descriptionController.text = widget.demande!.description;
    _localisationController.text = widget.demande!.localisation;
    _typeIntervention = widget.demande!.typeIntervention;
    _priorite = widget.demande!.priorite;
  }
}

  // Temporary test values
  final int clientId = 19;
  final String clientNom = "Ahmed";

 Future<void> _envoyerDemande() async {
  if (!_formKey.currentState!.validate()) {
    return;
  }

  setState(() {
    _chargement = true;
  });

  try {
    final demande = Demande(
      id: widget.demande?.id,
      description: _descriptionController.text,
      clientNom: clientNom,
      localisation: _localisationController.text,
      typeIntervention: _typeIntervention!,
      priorite: _priorite,
      statut: widget.demande?.statut ?? "En attente",
      clientId: clientId,
    );

    if (widget.demande == null) {
      await ApiService.ajouterDemande(demande);
    } else {
      await ApiService.modifierDemande(demande);
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.demande == null
              ? "Demande envoyée avec succès !"
              : "Demande modifiée avec succès !",
        ),
        backgroundColor: Colors.green,
      ),
    );
widget.onDemandeAjoutee();


  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Erreur : $e"),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted) {
      setState(() {
        _chargement = false;
      });
    }
  }
}

  @override
  void dispose() {
    _descriptionController.dispose();
    _localisationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),

      child: Form(
        key: _formKey,

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(widget.demande == null
            ? "Déclarer une panne"
            : "Modifier une demande",style: const TextStyle(fontSize: 24,fontWeight: FontWeight.bold,color: Colors.redAccent,
  ),
),

            const SizedBox(height: 8),

            const Text("Veuillez remplir les informations concernant votre panne.",style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            // TYPE OF INTERVENTION
            const Text("Type d'intervention",style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              initialValue: _typeIntervention,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Choisir un type",
                prefixIcon: Icon(Icons.build),
              ),

              items: ["Électricité","Plomberie","Climatisation","Informatique","Autre",
              ].map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),

              onChanged: (value) {
                setState(() {
                  _typeIntervention = value;
                });
              },

              validator: (value) {
                if (value == null) {
                  return "Veuillez choisir un type";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            // DESCRIPTION
            const Text("Description de la panne",style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextFormField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Décrivez le problème rencontré...",
                prefixIcon: Icon(Icons.description),
              ),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Veuillez décrire la panne";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            const Text("Localisation",style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            TextFormField(
              controller: _localisationController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: "Ex. : Bureau 204",
                prefixIcon: Icon(Icons.location_on),
              ),

              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "Veuillez indiquer la localisation";
                }
                return null;
              },
            ),

            const SizedBox(height: 20),

            const Text("Priorité",style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            DropdownButton<String>(
  value: _priorite,
  hint: const Text("Choisir la priorité"),
  isExpanded: true,

  items: ["Faible", "Moyenne", "Urgente"]
      .map((priorite) {
    return DropdownMenuItem(
      value: priorite,
      child: Text(priorite),
    );
  }).toList(),

  onChanged: (value) {
    setState(() {
      _priorite = value!;
    });
  },
),

            const SizedBox(height: 30),

            // SUBMIT BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton.icon(
                onPressed: _chargement ? null : _envoyerDemande,

                icon: _chargement
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.send),

                label: Text(
                  _chargement
                      ? "Envoi en cours..."
                      : "Envoyer la demande",
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
