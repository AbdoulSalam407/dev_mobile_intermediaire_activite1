import 'package:flutter/material.dart';

void main() {
  runApp(MonAppli());
}

// =====================
// Widget principal
// =====================
class MonAppli extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Magazine',
      debugShowCheckedModeBanner: false,
      home: PageAccueil(),
    );
  }
}

// =====================
// Page d'accueil
// =====================
class PageAccueil extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        centerTitle: true,
        title: const Text(
          'Magazine Infos',
          style: TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () {},
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

      // =====================
      // Corps avec image
      // =====================
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Image.asset(
            'assets/images/magazineInfo.jpg',
            fit: BoxFit.cover,
          ),
        ),
      ),

      // =====================
      // Bouton flottant
      // =====================
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tu as cliqué dessus'),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: const Text('click', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}
