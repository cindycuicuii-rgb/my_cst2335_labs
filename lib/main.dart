import 'package:flutter/material.dart';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

class DataRepository {
  static final EncryptedSharedPreferences encryptedPrefs =
  EncryptedSharedPreferences();

  static String firstName = "";
  static String lastName = "";
  static String phoneNumber = "";
  static String emailAddress = "";

  static Future<void> loadData() async {
    firstName = await encryptedPrefs.getString("firstName");
    lastName = await encryptedPrefs.getString("lastName");
    phoneNumber = await encryptedPrefs.getString("phoneNumber");
    emailAddress = await encryptedPrefs.getString("emailAddress");
  }

  static Future<void> saveData() async {
    await encryptedPrefs.setString("firstName", firstName);
    await encryptedPrefs.setString("lastName", lastName);
    await encryptedPrefs.setString("phoneNumber", phoneNumber);
    await encryptedPrefs.setString("emailAddress", emailAddress);
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Week 5 Lab',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Week 5 Login Page'),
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
    DataRepository.loadData();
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
                if (passwordController.text == "ASDF") {
                  goToProfilePage();
                }
              },
              child: const Text("Yes"),
            ),
            TextButton(
              onPressed: () async {
                await encryptedPrefs.clear();

                Navigator.pop(context);
                if (passwordController.text == "ASDF") {
                  goToProfilePage();
                }
              },
              child: const Text("No"),
            ),
          ],
        );
      },
    );
  }

  void goToProfilePage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Welcome Back ${loginController.text}"),
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProfilePage(loginName: loginController.text),
      ),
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

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.loginName});

  final String loginName;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  void initState() {
    super.initState();

    firstNameController.text = DataRepository.firstName;
    lastNameController.text = DataRepository.lastName;
    phoneController.text = DataRepository.phoneNumber;
    emailController.text = DataRepository.emailAddress;

    firstNameController.addListener(saveProfileData);
    lastNameController.addListener(saveProfileData);
    phoneController.addListener(saveProfileData);
    emailController.addListener(saveProfileData);
  }

  void saveProfileData() {
    DataRepository.firstName = firstNameController.text;
    DataRepository.lastName = lastNameController.text;
    DataRepository.phoneNumber = phoneController.text;
    DataRepository.emailAddress = emailController.text;

    DataRepository.saveData();
  }

  void openUrl(String urlText) async {
    Uri url = Uri.parse(urlText);

    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("URL not supported"),
            content: Text("$urlText is not supported on this device."),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile Page"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              "Welcome Back ${widget.loginName}",
              style: const TextStyle(fontSize: 22),
            ),
            TextField(
              controller: firstNameController,
              decoration: const InputDecoration(
                labelText: "First Name",
              ),
            ),
            TextField(
              controller: lastNameController,
              decoration: const InputDecoration(
                labelText: "Last Name",
              ),
            ),
            Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: "Phone Number",
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    openUrl("tel:${phoneController.text}");
                  },
                  child: const Icon(Icons.phone),
                ),
                ElevatedButton(
                  onPressed: () {
                    openUrl("sms:${phoneController.text}");
                  },
                  child: const Icon(Icons.sms),
                ),
              ],
            ),
            Row(
              children: [
                Flexible(
                  child: TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "Email Address",
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    openUrl("mailto:${emailController.text}");
                  },
                  child: const Icon(Icons.mail),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}