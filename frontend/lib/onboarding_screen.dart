import 'dart:io';

import 'package:flutter/foundation.dart'; // Pour kIsWeb
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'api_client.dart';
import 'storage_service.dart';
import 'chat_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _telCtrl = TextEditingController();
  String _activite = "agriculture";

  File? _selfie;
  final ImagePicker _picker = ImagePicker();
  bool _isLoading = false;

  @override
  void dispose() {
    _nomCtrl.dispose();
    _telCtrl.dispose();
    super.dispose();
  }

  // --- LOGIQUE DU SELFIE ---
  Future<void> _prendreSelfie() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.gallery, // Utilise la galerie pour le Web
      imageQuality: 80,
    );
    if (photo != null) {
      setState(() {
        _selfie = File(photo.path);
      });
    }
  }

  // --- LOGIQUE DE SOUMISSION ---
  Future<void> _soumettre() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selfie == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez prendre un selfie  ")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final result = await ApiClient.instance.enroll(
        nom: _nomCtrl.text.trim(),
        activite: _activite,
        telephone: _telCtrl.text.trim(),
        selfiePath: _selfie!.path,
      );

      if (!mounted) return;

      // On récupère l'ID
      final halisiId = result['halisi_id'] as String;

      // On sauvegarde l'ID et l'activité
      await StorageService.saveUser(halisiId, _activite);

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Profil créé  ID: $halisiId")));

      // On navigue vers le chat
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ChatScreen(halisiId: halisiId, activite: _activite),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Erreur : $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // On récupère la couleur verte du thème (ou on met un vert par défaut)
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(title: const Text("Inscription KYC")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Nom ---
                TextFormField(
                  controller: _nomCtrl,
                  decoration: const InputDecoration(
                    labelText: "Nom complet",
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return "Le nom est obligatoire";
                    if (v.trim().length < 3) return "Nom trop court";
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // --- Activité ---
                DropdownButtonFormField<String>(
                  value: _activite,
                  decoration: const InputDecoration(
                    labelText: "Activité",
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "agriculture",
                      child: Text("Agriculture"),
                    ),
                    DropdownMenuItem(
                      value: "commerce",
                      child: Text("Commerce"),
                    ),
                    DropdownMenuItem(value: "elevage", child: Text("Élevage")),
                  ],
                  onChanged: (v) => setState(() => _activite = v!),
                ),
                const SizedBox(height: 16),

                // --- Téléphone ---
                TextFormField(
                  controller: _telCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "Téléphone",
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty)
                      return "Le téléphone est obligatoire";
                    if (v.trim().length < 9) return "Téléphone invalide";
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // --- Avatar Selfie (Design Rond) ---
                Center(
                  child: GestureDetector(
                    onTap: _prendreSelfie,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        shape: BoxShape.circle,
                        border: Border.all(color: primaryColor, width: 3),
                        image: _selfie != null
                            ? DecorationImage(
                                image: kIsWeb
                                    ? NetworkImage(_selfie!.path)
                                    : FileImage(_selfie!) as ImageProvider,
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: _selfie == null
                          ? const Icon(
                              Icons.camera_alt,
                              size: 40,
                              color: Colors.grey,
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text(
                    "Appuyez pour prendre un selfie",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 32),

                // --- Bouton Soumettre ---
                ElevatedButton(
                  onPressed: _isLoading ? null : _soumettre,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text("Continuer"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
