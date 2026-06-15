import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week 4 Lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Week 4 Login Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final TextEditingController loginController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final EncryptedSharedPreferences encryptedPrefs =
  EncryptedSharedPreferences();

  String imageSource = "images/question-mark.png";

  @override
  void initState() {
    super.initState();
    loadSavedLogin();
  }

  void loadSavedLogin() async {
    String savedLogin = await encryptedPrefs.getString("loginName");
    String savedPassword = await encryptedPrefs.getString("password");

    if (savedLogin.isNotEmpty && savedPassword.isNotEmpty) {
      loginController.text = savedLogin;
      passwordController.text = savedPassword;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Previous login name and password have been loaded"),
          ),
        );
      });
    }
  }

  void login() {
    String password = passwordController.text;

    setState(() {
      if (password == "ASDF") {
        imageSource = "images/light-bulb.png";
      } else {
        imageSource = "images/stop-sign.png";
      }
    });

    showSaveDialog();
  }

  void showSaveDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Save login information?"),
          content: const Text(
            "Would you like to save your login name and password for next time?",
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await encryptedPrefs.setString(
                  "loginName",
                  loginController.text,
                );

                await encryptedPrefs.setString(
                  "password",
                  passwordController.text,
                );

                Navigator.pop(context);
              },
              child: const Text("Yes"),
            ),
            TextButton(
              onPressed: () async {
                await encryptedPrefs.clear();

                Navigator.pop(context);
              },
              child: const Text("No"),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    loginController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: TextField(
                controller: loginController,
                decoration: const InputDecoration(
                  labelText: "Login name",
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: ElevatedButton(
                onPressed: login,
                child: const Text("Login"),
              ),
            ),
            Semantics(
              label: "Question Mark Image",
              child: Image.asset(
                imageSource,
                width: 300,
                height: 300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}