class Demande {
  final int? id;
  final String description;
  final String clientNom;
  final String localisation;
  final String typeIntervention;
  final String priorite;
  final String statut;
  final String? photo;
  final int clientId;

  Demande({
    this.id,
    required this.description,
    required this.clientNom,
    required this.localisation,
    required this.typeIntervention,
    required this.priorite,
    required this.statut,
    this.photo,
    required this.clientId,
  });

  factory Demande.fromJson(Map<String, dynamic> json) {
    return Demande(
      id: json['id'],
      description: json['description'] ?? '',
      clientNom: json['clientNom'] ?? '',
      localisation: json['localisation'] ?? '',
      typeIntervention: json['typeIntervention'] ?? '',
      priorite: json['priorite'] ?? '',
      statut: json['statut'] ?? '',
      photo: json['photo'],
      clientId: json['clientId'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'clientNom': clientNom,
      'localisation': localisation,
      'typeIntervention': typeIntervention,
      'priorite': priorite,
      'statut': statut,
      'photo': photo,
      'clientId': clientId,
    };
  }
}
