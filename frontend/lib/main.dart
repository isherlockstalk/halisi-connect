import 'package:flutter/material.dart';

import 'onboarding_screen.dart';
import 'chat_screen.dart';
import 'storage_service.dart';
import 'core/theme.dart'; //  Import du thème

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
      theme: AppTheme.lightTheme, //  Utilisation du thème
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

  //  LA FONCTION QUI MANQUAIT
  Future<void> _checkSavedUser() async {
    final id = await StorageService.getHalisiId();
    final act = await StorageService.getActivite();
    setState(() {
      _savedId = id;
      _savedActivite = act;
      _isLoading = false;
    });
  }

  //  LA FONCTION QUI MANQUAIT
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
      body: Stack(
        children: [
          // 1. Fond dégradé vert
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F7B4F), Color(0xFF064D30)],
              ),
            ),
          ),

          // 2. Contenu
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  const Icon(
                    Icons.account_balance_wallet,
                    size: 90,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'HalisiConnect',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ton identité, ton crédit, ton avenir.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),

                  const Spacer(),

                  // 3. Carte blanche
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_savedId != null) ...[
                          const Text(
                            "Bon retour !",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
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
                            child: const Text('Reprendre ma demande'),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: _logout,
                            child: const Text(
                              "Créer un nouveau profil",
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ] else ...[
                          ElevatedButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const OnboardingScreen(),
                                ),
                              );
                              _checkSavedUser(); //  Maintenant la fonction existe
                            },
                            child: const Text('Créer mon profil'),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "En créant un profil, vous acceptez les conditions d'utilisation de Halisi.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
