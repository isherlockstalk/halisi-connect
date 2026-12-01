import 'package:flutter/material.dart';
import 'api_client.dart';
import 'dashboard_screen.dart';

class ChatScreen extends StatefulWidget {
  final String halisiId; // On a besoin de l'ID reçu lors de l'inscription

  const ChatScreen({super.key, required this.halisiId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // La liste des messages (qui contient le texte et si c'est l'utilisateur ou le bot)
  final List<Map<String, dynamic>> _messages = [];
  final TextEditingController _controller = TextEditingController();
  
  // L'étape actuelle de la conversation (Machine à états)
  int _etape = 0;
  
  // Les données qu'on va collecter
  String _activite = "";
  double _surface = 0;
  double _revenu = 0;
  bool _historique = false;

  @override
  void initState() {
    super.initState();
    // Message de bienvenue du bot
    _ajouterMessageBot("Bonjour ! Je suis Halisi. Parlons de votre projet de crédit. Quelle est votre activité principale ? (agriculture / commerce)");
  }

  void _ajouterMessageBot(String texte) {
    setState(() {
      _messages.add({"isUser": false, "text": texte});
    });
  }

  void _ajouterMessageUtilisateur(String texte) {
    setState(() {
      _messages.add({"isUser": true, "text": texte});
    });
  }

  Future<void> _envoyerMessage() async {
    final texte = _controller.text.trim();
    if (texte.isEmpty) return;

    _controller.clear();
    _ajouterMessageUtilisateur(texte);

    // Logique de la conversation selon l'étape
    switch (_etape) {
      case 0: // On attend l'activité
        _activite = texte.toLowerCase();
        _etape = 1;
        _ajouterMessageBot("Très bien. Quelle surface cultivez-vous (en hectares) ?");
        break;
      case 1: // On attend la surface
        _surface = double.tryParse(texte) ?? 0;
        _etape = 2;
        _ajouterMessageBot("Quel est votre revenu mensuel estimé (en USD) ?");
        break;
      case 2: // On attend le revenu
        _revenu = double.tryParse(texte) ?? 0;
        _etape = 3;
        _ajouterMessageBot("Avez-vous déjà remboursé un crédit par le passé ? (oui / non)");
        break;
      case 3: // On attend l'historique
        _historique = texte.toLowerCase() == "oui";
        _etape = 4;
        _ajouterMessageBot("Merci ! J'analyse votre profil...");
        _demanderScore();
        break;
    }
  }

  Future<void> _demanderScore() async {
    try {
      final result = await ApiClient.instance.scoreCredit({
        "halisi_id": widget.halisiId,
        "activite": _activite,
        "surface": _surface,
        "revenu_mensuel": _revenu,
        "historique": _historique,
      });

      if (!mounted) return;

      Future.delayed(const Duration(milliseconds: 1500), (){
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
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser ? Colors.green.shade100 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(msg["text"]),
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
                    decoration: const InputDecoration(
                      hintText: "Votre réponse...",
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _envoyerMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.green),
                  onPressed: _envoyerMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
