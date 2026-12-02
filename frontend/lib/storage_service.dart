import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyHalisiId = "halisi_id";
  static const _keyActivite = "activite";

  // Sauvegarder les infos
  static Future<void> saveUser(String halisiId, String activite) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHalisiId, halisiId);
    await prefs.setString(_keyActivite, activite);
  }

  // Récupérer l'ID
  static Future<String?> getHalisiId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyHalisiId);
  }

  // Récupérer l'activité
  static Future<String?> getActivite() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyActivite);
  }

  // Déconnexion
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyHalisiId);
    await prefs.remove(_keyActivite);
  }
}
