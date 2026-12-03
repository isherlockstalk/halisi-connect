import 'package:flutter/material.dart';

import 'api_client.dart';
import 'dashboard_screen.dart';

class ChatScreen extends StatefulWidget {
  final String halisiId;
  final String activite;

  const ChatScreen({super.key, required this.halisiId, required this.activite});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();

  int _etape = 0;
  final Map<String, String> _answers =
      {}; // Stocke les réponses exactes (q001 -> "Owner", etc.)

  // Liste des 10 questions exigées par l'API HALISI
  final List<Map<String, dynamic>> _questions = [
    {
      "id": "q001",
      "question": "Durée du prêt",
      "options": ["less than 12 months", "12-24 months", "Over 24 months"],
    },
    {
      "id": "q002",
      "question": "Statut résidentiel",
      "options": ["Owner", "Tenant"],
    },
    {
      "id": "q003",
      "question": "Historique de remboursement des prêts",
      "options": [
        "Always repaid on time",
        "Occasional late repayments",
        "Previous default",
      ],
    },
    {
      "id": "q004",
      "question": "Dettes existantes",
      "options": [
        "No existing debt",
        "Moderate existing debt",
        "High existing debt",
      ],
    },
    {
      "id": "q005",
      "question": "Stabilité des revenus",
      "options": [
        "Stable throughout the year",
        "Seasonal but predictable",
        "Irregular or unpredictable",
      ],
    },
    {
      "id": "q006",
      "question": "Épargne ou réserve d'urgence",
      "options": [
        "More than 6 months of expenses",
        "1-6 months of expenses",
        "No meaningful reserve",
      ],
    },
    {
      "id": "q007",
      "question": "Diversification des revenus",
      "options": [
        "Multiple independent income sources",
        "Two income sources",
        "Single income source",
      ],
    },
    {
      "id": "q008",
      "question": "Évolution du chiffre d'affaires",
      "options": ["Increasing", "Stable", "Declining"],
    },
    {
      "id": "q009",
      "question": "Flux de trésorerie d'exploitation",
      "options": [
        "Consistently positive",
        "Variable but generally positive",
        "Frequently negative",
      ],
    },
    {
      "id": "q010",
      "question": "Concentration de la clientèle",
      "options": [
        "Diversified customer base",
        "Moderately concentrated",
        "Highly dependent on one or few customers",
      ],
    },
  ];

  @override
  void initState() {
    super.initState();
    _ajouterMessageBot(
      "Bonjour ! Je suis Halisi. Pour évaluer votre crédit, je vais vous poser 10 questions. C'est parti !",
    );
    _poserQuestionSuivante();
  }

  void _ajouterMessageBot(String texte) {
    setState(() => _messages.add({"isUser": false, "text": texte}));
  }

  void _ajouterMessageUtilisateur(String texte) {
    setState(() => _messages.add({"isUser": true, "text": texte}));
  }

  void _poserQuestionSuivante() {
    if (_etape < _questions.length) {
      final q = _questions[_etape];
      // On affiche la question et les options numérotées
      String texte = "${_etape + 1}. ${q['question']}\n\n";
      for (int i = 0; i < q['options'].length; i++) {
        texte += "• ${q['options'][i]}\n";
      }
      _ajouterMessageBot(texte);
    } else {
      _ajouterMessageBot("Merci ! J'analyse votre profil avec l'API Halisi...");
      _demanderScore();
    }
  }

  Future<void> _envoyerMessage() async {
    final texte = _controller.text.trim();
    if (texte.isEmpty) return;

    _controller.clear();
    _ajouterMessageUtilisateur(texte);

    if (_etape < _questions.length) {
      final q = _questions[_etape];

      // On vérifie si la réponse de l'utilisateur correspond à une option
      String? reponseValide;
      for (String option in q['options']) {
        if (option.toLowerCase().contains(texte.toLowerCase()) ||
            texte.toLowerCase().contains(option.toLowerCase())) {
          reponseValide = option;
          break;
        }
      }

      if (reponseValide == null) {
        _ajouterMessageBot(
          "Désolé, je n'ai pas compris. Veuillez choisir une des options proposées.",
        );
        return;
      }

      // On sauvegarde la réponse avec l'ID exact (ex: "q001": "Owner")
      _answers[q['id']] = reponseValide;
      _etape++;
      _poserQuestionSuivante();
    }
  }

  Future<void> _demanderScore() async {
    try {
      // Envoi des données au backend Python
      final result = await ApiClient.instance.scoreCredit({
        "halisi_id": widget.halisiId,
        "loan_amount": 100.0, // Montant fixe pour le test (vous pouvez ajouter une question plus tard)
        "annual_income": 1000.0, // Revenu fixe pour le test
        "answers": _answers, // Les 10 réponses exactes
      });

      if (!mounted) return;

      // Petite pause pour l'effet "réflexion"
      Future.delayed(const Duration(milliseconds: 1500), () {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => DashboardScreen(resultat: result),
          ),
        );
      });
    } catch (e) {
      _ajouterMessageBot("Erreur de connexion au serveur : $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Demande de crédit")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["isUser"];
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    decoration: BoxDecoration(
                      color: isUser
                          ? Colors.green.shade100
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg["text"],
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Votre réponse...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                    onSubmitted: (_) => _envoyerMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.green,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: _envoyerMessage,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
