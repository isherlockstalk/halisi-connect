import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'; 

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  // L'URL de votre serveur Render est directement ici
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://halisi-connect.onrender.com",
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 30),
  ));

  // ... (vos autres méthodes)

  Future<Map<String, dynamic>> accepterCredit(String halisiId, int montant) async {
    final response = await _dio.post("/credit/accept", data: {
      "halisi_id": halisiId,
      "montant_demande": montant,
    });
    return response.data;
  }
}

