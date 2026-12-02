import 'package:flutter/material.dart';

import 'dart:io'; //gerance de fichier

import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart'; //on utitulise le KisWeb pour les images network

import 'api_client.dart';
import 'chat_screen.dart';
import 'storage_service.dart';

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
  bool _isLoading = false;
  final ImagePicker _picker = ImagePicker();

  Future<void> _prendrePhoto() async {
    final XFile? photo = await _picker.pickImage(source: ImageSource.gallery);
    if (photo != null) {
      setState(() {
        _selfie = File(photo.path);
      });
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _telCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription KYC")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: "Nom complet",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Le nom est obligatoire";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _activite,
                decoration: const InputDecoration(
                  labelText: "Activité",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.work),
                ),
                items: const [
                  DropdownMenuItem(
                    value: "agriculture",
                    child: Text("Agriculture"),
                  ),
                  DropdownMenuItem(value: "commerce", child: Text("Commerce")),
                  DropdownMenuItem(value: "elevage", child: Text("Élevage")),
                ],
                onChanged: (value) {
                  setState(() {
                    _activite = value!;
                  });
                },
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _telCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Téléphone",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Le téléphone est obligatoire";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              // --- Zone Selfie ---
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: _selfie == null
                    ? const Center(child: Text("Aucun selfie sélectionné"))
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: kIsWeb
                            ? Image.network(
                                _selfie!.path,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              )
                            : Image.file(
                                _selfie!,
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                      ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _prendrePhoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(
                  _selfie == null ? "Prendre un selfie" : "Changer le selfie",
                ),
              ),
              const SizedBox(height: 24),
              // --pour la photo--

              ElevatedButton(
                onPressed: _isLoading
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          if (_selfie == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("Veuillez prendre un selfie 📸"),
                              ),
                            );
                            return;
                          }

                          setState(() => _isLoading = true);

                          try {
                            final result = await ApiClient.instance.enroll(
                              nom: _nomCtrl.text,
                              activite: _activite,
                              telephone: _telCtrl.text,
                              selfiePath: _selfie!.path,
                            );

                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Profil créé ✅ ID: ${result['halisi_id']}",
                                ),
                              ),
                            );
                            final String halisiId = result['halisi_id'];

                            await StorageService.saveUser(halisiId, _activite);
                            // l'accueil
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChatScreen(
                                  halisiId: halisiId,
                                  activite: _activite,
                                ),
                              ),
                            );
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text("Erreur : $e")),
                            );
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Continuer", style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
