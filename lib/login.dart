import 'package:flutter/material.dart';
import 'package:flutter_application_1/apiservice.dart';
import 'technicien/technicien.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.clientPageBuilder,
  });

  final Widget Function(int clientId) clientPageBuilder;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool loading = false;

  Future<void> seConnecter() async {
    setState(() {
      loading = true;
    });

    try {
      final data = await ApiService.login(
        emailController.text.trim(),
        passwordController.text,
      );

      final String role =data['role'].toString().toUpperCase();

      final int clientId = int.parse(data['id'].toString());

      if (role == 'CLIENT') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>widget.clientPageBuilder(clientId),
          ),
        );
      } 
      else if (role == 'TECHNICIEN') {
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (context) => Technicien(technicienId: clientId),
    ),
  );
} else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('This account is not a client: $role'),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login error: $e')),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TSM - Login'),
        backgroundColor: Colors.pink,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Smart Maintenance Tunisia',style: TextStyle(fontSize: 24,fontWeight: FontWeight.bold,),
            ),

      const SizedBox(height: 30),

            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: loading ? null : seConnecter,
              child: loading
              ? const CircularProgressIndicator()
              : const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}


