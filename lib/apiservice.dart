
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/demande.dart';

class ApiService {

  static const String baseUrl = 'http://10.0.2.2:8080/api';

  // 1
  static Future<List<Demande>> getDemandes(int clientId) async {

    final response = await http.get(
      Uri.parse('$baseUrl/demandes/client/$clientId'),
    );

    if (response.statusCode == 200) {

      final List<dynamic> data = jsonDecode(response.body);

      return data.map((item) => Demande.fromJson(item)).toList();

    } else {
      throw Exception('Erreur chargement des demandes');
    }
  }

  //2
  static Future<Demande> ajouterDemande(Demande demande) async {

    final response = await http.post(
      Uri.parse('$baseUrl/demandes'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(demande.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {

      return Demande.fromJson(jsonDecode(response.body));

    } else {
      throw Exception('Erreur lors de la création');
    }
  }

 //modifier
  static Future<Demande> modifierDemande(Demande demande) async {
  final response = await http.put(
    Uri.parse('$baseUrl/demandes/${demande.id}'),
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode(demande.toJson()),
  );

  if (response.statusCode == 200) {
    return Demande.fromJson(jsonDecode(response.body));
  } else {
    throw Exception('Erreur lors de la modification');
  }
}

static Future<void> supprimerDemande(int id) async {
  final response = await http.delete(
    Uri.parse('$baseUrl/demandes/$id'),
  );

  if (response.statusCode != 200 &&
      response.statusCode != 204) {
    throw Exception(
      "Erreur lors de la suppression : ${response.body}",
    );
  }
}

// GET: Retrieve all maintenance requests (Admin/Responsable)
static Future<List<Demande>> getAllDemandes() async {
  final response = await http.get(
    Uri.parse('$baseUrl/demandes'),
  );

  if (response.statusCode == 200) {
    final List<dynamic> data = jsonDecode(response.body);

    return data.map((item) => Demande.fromJson(item)).toList();
  } else {
    throw Exception('Erreur chargement de toutes les demandes');
  }
}

// PATCH: Update only the status of a request
static Future<void> modifierStatut(int id, String statut) async {
  final response = await http.put(
    Uri.parse('$baseUrl/demandes/$id/statut'),
    headers: {
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'statut': statut,
    }),
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Status: ${response.statusCode}, Body: ${response.body}',
    );
  }
}

static Future<Map<String, dynamic>> login(
    String email, String password) async {

  final response = await http.post(
    Uri.parse('$baseUrl/auth/login'),
    headers: {'Content-Type': 'application/json',
},
    body: jsonEncode({
      'email': email,
      'mdp': password,
    }),
  );

  final data = jsonDecode(response.body);

  if (response.statusCode == 200) {
    return data;
  } else {
    throw Exception(data['message'] ?? 'Login failed');
  }
}


}

