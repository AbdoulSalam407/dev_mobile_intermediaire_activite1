import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'modele/redacteur.dart';
import 'database/database_manager.dart';

void main() async {
  // Initialize databaseFactory for desktop platforms only
  if (!kIsWeb) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const MonApplication());
}

class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: RedacteurInterface(),
    );
  }
}

// ======================
// INTERFACE REDACTEUR
// ======================
class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  final DatabaseManager db = DatabaseManager();

  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  List<Redacteur> redacteurs = [];

  @override
  void initState() {
    super.initState();
    chargerRedacteurs();
  }

  void chargerRedacteurs() async {
    final data = await db.getAllRedacteurs();
    setState(() => redacteurs = data);
  }

  void ajouterRedacteur() async {
    await db.insertRedacteur(
      Redacteur.sansId(
        nom: nomController.text,
        prenom: prenomController.text,
        email: emailController.text,
      ),
    );
    nomController.clear();
    prenomController.clear();
    emailController.clear();
    chargerRedacteurs();
  }

  void supprimerRedacteur(int id) async {
    await db.deleteRedacteur(id);
    chargerRedacteurs();
  }

  void modifierRedacteur(Redacteur redacteur) async {
    nomController.text = redacteur.nom;
    prenomController.text = redacteur.prenom;
    emailController.text = redacteur.email;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le rédacteur'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await db.updateRedacteur(
                Redacteur(
                  id: redacteur.id,
                  nom: nomController.text,
                  prenom: prenomController.text,
                  email: emailController.text,
                ),
              );
              nomController.clear();
              prenomController.clear();
              emailController.clear();
              chargerRedacteurs();
              Navigator.pop(context);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text('Gestion des rédacteurs'),
        centerTitle: true,
        leading: const Icon(Icons.menu),
        actions: const [Icon(Icons.search)],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: nomController,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: prenomController,
              decoration: const InputDecoration(labelText: 'Prénom'),
            ),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
              onPressed: ajouterRedacteur,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un Rédacteur'),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: redacteurs.length,
                itemBuilder: (context, index) {
                  final r = redacteurs[index];
                  return ListTile(
                    title: Text('${r.nom} ${r.prenom}'),
                    subtitle: Text(r.email),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => modifierRedacteur(r),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => supprimerRedacteur(r.id!),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
