import 'package:flutter/material.dart';

import 'onboarding_screen.dart';
import 'chat_screen.dart';
import 'storage_service.dart';

void main() {
  runApp(const HalisiApp());
}

class HalisiApp extends StatelessWidget {
  const HalisiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HalisiConnect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green, // Le vert de l'inclusion financière
      ),
      home: const Accueil(),
    );
  }
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  String? _savedId;
  String? _savedActivite;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkSavedUser();
  }

  Future<void> _checkSavedUser() async {
    final id = await StorageService.getHalisiId();
    final act = await StorageService.getActivite();
    setState(() {
      _savedId = id;
      _savedActivite = act;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    await StorageService.logout();
    setState(() {
      _savedId = null;
      _savedActivite = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.green,
              ),
              const SizedBox(height: 24),
              const Text(
                'HalisiConnect',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 48),

              // Si un utilisateur est sauvegardé
              if (_savedId != null) ...[
                Text(
                  "Bon retour !",
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChatScreen(
                          halisiId: _savedId!,
                          activite: _savedActivite ?? "agriculture",
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.green.shade800,
                  ),
                  child: const Text(
                    'Reprendre ma demande',
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _logout,
                  child: const Text(
                    "Créer un nouveau profil (Déconnexion)",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ] else ...[
                // Sinon, bouton d'inscription normal
                ElevatedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OnboardingScreen(),
                      ),
                    );
                    // Au retour, on vérifie à nouveau s'il y a un nouvel utilisateur
                    _checkSavedUser();
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text(
                    'Créer mon profil',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
