import 'package:flutter/material.dart';
import 'register_page.dart';
import 'notes_interface.dart';
import 'db/database_manager.dart';
import 'models/user.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final DatabaseManager _dbManager = DatabaseManager.instance;

  bool _obscurePassword = true; 

  void _login() async {
    final email = _emailController.text;
    final password = _passwordController.text;

    final user = await _dbManager.getUserByEmail(email);
    if (user != null && user.password == password) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NotesInterface()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email ou mot de passe incorrect')),
      );
    }
  }

  void _goToRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RegisterPage(onRegister: (email, password) async {
          final existingUser = await _dbManager.getUserByEmail(email);
          if (existingUser != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Cet email existe déjà')),
            );
            return;
          }
          await _dbManager.insertUser(User.sansId(email: email, password: password));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Compte créé, connectez-vous')),
          );
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
        backgroundColor: const Color(0xFF00897B),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 40),

            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                image: const DecorationImage(
                  image: AssetImage('assets/images/note1.jpg'),
                  fit: BoxFit.cover,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
            ),

            const SizedBox(height: 40),

            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00897B),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Se connecter',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 8),

            TextButton(
              onPressed: _goToRegister,
              child: const Text("Pas de compte ? Inscription"),
            ),
          ],
        ),
      ),
    );
  }
}
