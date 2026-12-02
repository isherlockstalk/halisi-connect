import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/config.dart';

class ApiClient {
  static final ApiClient instance = ApiClient._();
  ApiClient._();

  // L'adresse du serveur Python. 
  // Et si c'est Chrome, c'est localhost.
  final Dio _dio = Dio(BaseOptions(
    baseUrl: "https://halisi-connect.onrender.com",
    connectTimeout: const Duration(seconds: 10),
  ));

  Future<Map<String, dynamic>> enroll({
    required String nom,
    required String activite,
    required String telephone,
    required String selfiePath,
  }) async {

    MultipartFile fichierImage;

    if (kIsWeb) {
        //pour la logique du web, on telecharge l'image depuis l'URL pour ensuite
        //le transporte en octect
        final tempDio = Dio();
        final response = await tempDio.get(selfiePath, options: Options(responseType: ResponseType.bytes));
        final bytes = response.data;

        fichierImage = MultipartFile.fromBytes(
            bytes,
            filename: "selfie.jpg",
        );
    } else{
        //la logique pour le mobile
        fichierImage = await MultipartFile.fromFile(selfiePath);
    }

    FormData formData = FormData.fromMap({
      "nom": nom,
      "activite": activite,
      "telephone": telephone,
      "selfie": fichierImage,
    });

    final response = await _dio.post("/enroll", data: formData);
    return response.data;
  }
  Future<Map<String, dynamic>> scoreCredit(Map<String, dynamic> payload) async{
        final response = await _dio.post("/credit/score", data: payload);
        return response.data;
  }
  Future<Map<String, dynamic>> accepterCredit(String halisiId, int montant) async {
    final response = await _dio.post("/credit/accept", data: {
      "halisi_id": halisiId,
      "montant_demande": montant,
    });
    return response.data;
  }
}
