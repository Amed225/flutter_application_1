import 'package:flutter/material.dart';
import 'accueil_screen.dart'; // Pour la navigation après connexion

const Color _amazonPrimaryColor = Color(0xFFFF9900);

class LoginSignupScreen extends StatelessWidget {
  const LoginSignupScreen({super.key});

  void _goToSignup(BuildContext context) {
    // PAS de const devant ScaffoldMessenger/SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navigation vers l\'écran de Création de Compte...'),
      ),
    );
  }

  void _goToLogin(BuildContext context) {
    // Naviguer vers l'écran d'accueil pour l'exemple
    Navigator.pushReplacement(
      context,
      // PAS de const devant MaterialPageRoute
      MaterialPageRoute(builder: (context) => const AccueilScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Center(
                child: Icon(
                  Icons.shopping_bag,
                  size: 80,
                  color: _amazonPrimaryColor,
                ),
              ),
              const SizedBox(height: 50),

              const Center(
                child: Text(
                  "Bienvenue dans votre gestion commerciale !",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 80),

              // Bouton Se connecter
              ElevatedButton(
                onPressed: () => _goToLogin(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _amazonPrimaryColor,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  elevation: 0,
                  side: const BorderSide(color: Color(0xFFE5A400), width: 1),
                ),
                child: const Text(
                  'Se connecter',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 15),

              // Bouton Créer un compte
              OutlinedButton(
                onPressed: () => _goToSignup(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.0),
                  ),
                  side: const BorderSide(color: Colors.black54, width: 1),
                ),
                child: const Text(
                  'Créer un nouveau compte',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ),

              const Spacer(),

              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text(
                    'Besoin d\'aide pour vous connecter ?',
                    style: TextStyle(color: Colors.lightBlue, fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
