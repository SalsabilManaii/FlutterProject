import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/models/demande.dart';

class ApiService {
  static Future<List<Demande>> getDemandes(int clientId) async {
    String url = 'http://10.0.2.2:8080/api/demandes/client/$clientId';
    final response =
        await http.get(Uri.parse(url)).timeout(Duration(seconds: 10));
    final data = jsonDecode(response.body);
    final List<Demande> demandes = [];
    for (var element in data) {
      demandes.add(Demande.fromJson(element));
    }
    return demandes;
  }

  static Future<List<Demande>> getAllDemandes() async {
    String url = 'http://10.0.2.2:8080/api/demandes';
    final response =
        await http.get(Uri.parse(url)).timeout(Duration(seconds: 10));
    final data = jsonDecode(response.body);
    final List<Demande> demandes = [];
    for (var element in data) {
      demandes.add(Demande.fromJson(element));
    }
    return demandes;
  }

  static Future<void> ajouterDemande(Demande d) async {
    String url = 'http://10.0.2.2:8080/api/demandes';
    await http
        .post(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(d.toJson()),
        )
        .timeout(Duration(seconds: 10));
  }

  static Future<void> modifierDemande(Demande d) async {
    String url = 'http://10.0.2.2:8080/api/demandes/${d.id}';
    await http
        .put(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(d.toJson()),
        )
        .timeout(Duration(seconds: 10));
  }

  static Future<void> supprimerDemande(int id) async {
    String url = 'http://10.0.2.2:8080/api/demandes/$id';
    await http.delete(Uri.parse(url)).timeout(Duration(seconds: 10));
  }

  static Future<void> updateStatut(int id, String statut) async {
    String url = 'http://10.0.2.2:8080/api/demandes/$id/statut';
    await http
        .put(
          Uri.parse(url),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'statut': statut}),
        )
        .timeout(Duration(seconds: 10));
  }
}