import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'homepage.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  bool isLoading = false;
  bool isLoginMode = true; // true = Login, false = Sign Up

  void showMessage(BuildContext context, String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  Future<void> handleLogin() async {
    String email = emailController.text.trim();
    String password = passController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage(context, "Please enter email and password");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null && context.mounted) {
        showMessage(context, "Login Successful!", isError: false);

        await saveUserToDatabase(response.user!.id, email, password);

        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomePage()),
          );
        }
      }
    } on AuthException catch (e) {
      if (context.mounted) {
        showMessage(context, "Login Failed: ${e.message}");
      }
    } catch (e) {
      if (context.mounted) {
        showMessage(context, "Error: ${e.toString()}");
      }
    } finally {
      if (context.mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> handleSignUp() async {
    String email = emailController.text.trim();
    String password = passController.text;

    if (email.isEmpty || password.isEmpty) {
      showMessage(context, "Please enter email and password");
      return;
    }
    if (password.length < 6) {
      showMessage(context, "Password must be at least 6 characters");
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      final response = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null && context.mounted) {
        await saveUserToDatabase(response.user!.id, email, password);

        showMessage(context, "Account Created Successfully!", isError: false);

        Future.delayed(const Duration(seconds: 2), () {
          if (context.mounted) {
            setState(() {
              isLoginMode = true;
              emailController.clear();
              passController.clear();
            });
            showMessage(
              context,
              "Please login with your new account",
              isError: false,
            );
          }
        });
      }
    } on AuthException catch (e) {
      if (context.mounted) {
        if (e.message.contains("User already registered")) {
          showMessage(context, "Email already exists! Please login.");
        } else if (e.message.contains("rate limit")) {
          showMessage(context, "Too many attempts. Please wait 5 minutes.");
        } else {
          showMessage(context, "Signup Failed: ${e.message}");
        }
      }
    } catch (e) {
      if (context.mounted) {
        showMessage(context, "Error: ${e.toString()}");
      }
    } finally {
      if (context.mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> saveUserToDatabase(
    String userId,
    String email,
    String password,
  ) async {
    try {
      final existingUser = await Supabase.instance.client
          .from('users')
          .select()
          .eq('email', email);

      if (existingUser.isEmpty) {
        await Supabase.instance.client.from('users').insert({
          'id': userId,
          'email': email,
          'password': password,
          'created_at': DateTime.now().toIso8601String(),
        });
        print("User saved to database: $email");
      } else {
        print("User already exists in database: $email");
      }
    } catch (e) {
      print("Error saving user: $e");
    }
  }

  Future<void> showAllUsers() async {
    try {
      final users = await Supabase.instance.client
          .from('users')
          .select()
          .order('created_at', ascending: false);

      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('All Users'),
            content: SizedBox(
              width: double.maxFinite,
              height: 300,
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(users[index]['email']),
                    subtitle: Text('ID: ${users[index]['id']}'),
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      print("Error fetching users: $e");
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isLoginMode ? "Login Page" : "Create Account"),
        centerTitle: true,
        backgroundColor: Colors.blueGrey,
        actions: [
          IconButton(
            icon: const Icon(Icons.people),
            onPressed: showAllUsers,
            tooltip: 'Show All Users',
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.person, size: 100, color: Colors.blueGrey),
            const SizedBox(height: 20),
            Text(
              isLoginMode ? "Welcome Back" : "Create New Account",
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: 280,
              child: TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Email",
                  hintText: "Enter your email",
                  prefixIcon: Icon(Icons.email),
                ),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: 280,
              child: TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: "Password",
                  hintText: "Enter your password",
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 280,
              height: 45,
              child: ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () {
                        if (isLoginMode) {
                          handleLogin();
                        } else {
                          handleSignUp();
                        }
                      },
                child: isLoading
                    ? const CircularProgressIndicator()
                    : Text(isLoginMode ? "Login" : "Sign Up"),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        isLoginMode = !isLoginMode;
                        emailController.clear();
                        passController.clear();
                      });
                    },
              child: Text(
                isLoginMode
                    ? "Don't have an account? Sign Up"
                    : "Already have an account? Login",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
