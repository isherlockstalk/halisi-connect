import 'package:flutter/material.dart';

import 'main.dart';
import 'api_client.dart';

class DashboardScreen extends StatelessWidget {
  final Map<String, dynamic> resultat;

  const DashboardScreen({super.key, required this.resultat});

  @override
  Widget build(BuildContext context) {
    // On lit les données du nouveau format
    final niveau =
        resultat['final_risk_level'] ?? resultat['riskLevel'] ?? 'INCONNU';
    final score = resultat['score'] ?? 75; // L'API ne renvoie pas de score sur 100, on met 75 par défaut pour l'affichage
    final conseil =
        resultat['decision_reason'] ??
        resultat['conseil'] ??
        'Analyse terminée.';
    final montant =
        resultat['loan_amount'] ?? 100; // Valeur par défaut pour le test

    // Définition des couleurs selon le risque
    Color couleurPrincipale;
    Color couleurFond;
    IconData iconeRisque;
    String messageRisque;

    final niveauLower = niveau.toLowerCase();
    if (niveauLower.contains("low") || niveauLower.contains("faible")) {
      couleurPrincipale = const Color(0xFF2E7D32); // Vert
      couleurFond = const Color(0xFFE8F5E9);
      iconeRisque = Icons.verified_user_rounded;
      messageRisque = "Risque faible";
    } else if (niveauLower.contains("medium") ||
        niveauLower.contains("modéré")) {
      couleurPrincipale = const Color(0xFFF57C00); // Orange
      couleurFond = const Color(0xFFFFF3E0);
      iconeRisque = Icons.shield_rounded;
      messageRisque = "Risque modéré";
    } else {
      couleurPrincipale = const Color(0xFFD32F2F); // Rouge
      couleurFond = const Color(0xFFFFEBEE);
      iconeRisque = Icons.gpp_bad_rounded;
      messageRisque = "Risque élevé";
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          // --- En-tête avec dégradé ---
          SliverAppBar(
            expandedHeight: 220.0,
            floating: false,
            pinned: true,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      couleurPrincipale,
                      couleurPrincipale.withOpacity(0.7),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Icon(iconeRisque, size: 80, color: Colors.white),
                      const SizedBox(height: 12),
                      Text(
                        messageRisque,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Niveau de risque : $niveau",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // --- Contenu principal ---
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Carte du score
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Score de crédit",
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "$score",
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: couleurPrincipale,
                              ),
                            ),
                          ],
                        ),
                        // Jauge circulaire
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 70,
                              height: 70,
                              child: CircularProgressIndicator(
                                value: score / 100,
                                strokeWidth: 8,
                                backgroundColor: Colors.grey.shade200,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  couleurPrincipale,
                                ),
                              ),
                            ),
                            const Text(
                              "/100",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Carte du montant suggéré
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: couleurFond,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: couleurPrincipale.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "Montant suggéré",
                          style: TextStyle(
                            color: couleurPrincipale.withOpacity(0.8),
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              "$montant",
                              style: TextStyle(
                                fontSize: 56,
                                fontWeight: FontWeight.bold,
                                color: couleurPrincipale,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "USD",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: couleurPrincipale,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Carte du conseil
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.lightbulb, color: Colors.amber.shade600),
                            const SizedBox(width: 8),
                            const Text(
                              "Conseil de l'expert",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          conseil,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      // --- Bouton flottant en bas ---
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: ElevatedButton(
            onPressed: () async {
              // On affiche un indicateur de chargement
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) =>
                    const Center(child: CircularProgressIndicator()),
              );

              try {
                final res = await ApiClient.instance.accepterCredit(
                  resultat['halisi_id'] ?? 'HLS-DEMO-0001', // Récupérer l'ID
                  montant as int,
                );

                if (!context.mounted) return;
                Navigator.pop(context); // Fermer le chargement

                // Afficher le succès
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Crédit Approuvé !  "),
                    content: Text(res['message']),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const Accueil(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const Text("Super !"),
                      ),
                    ],
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text("Erreur : $e")));
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1B7F5C),
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              "Accepter l'offre de crédit",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
